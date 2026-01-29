"""
Run the full dSTORM statistical analysis pipeline:
  1. Load data & run DBSCAN
  2. Compute Hopkins statistic per cluster
  3. Run Plans A, B, C for Hopkins
  4. Run ANCOVA
  5. Generate figures and README
"""
import sys, os, re, glob, warnings, time, random, colorsys, datetime
sys.stdout.reconfigure(encoding='utf-8')
warnings.filterwarnings('ignore')

import numpy as np
import pandas as pd
from scipy import stats
from scipy.spatial import ConvexHull, cKDTree
from sklearn.cluster import DBSCAN
from sklearn.neighbors import NearestNeighbors
import statsmodels.formula.api as smf
from statsmodels.regression.mixed_linear_model import MixedLM
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
from matplotlib.patches import Patch

# ============================================================
# CONFIG
# ============================================================
RANDOM_SEED = 42
np.random.seed(RANDOM_SEED)
random.seed(RANDOM_SEED)

INPUT_DIR  = r"C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup"
OUTPUT_DIR = r"C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca\analysis_outputs"
FIGURES_DIR = r"C:\Users\venturasubirav2\claude\TEST\HOPKINS TEST\statistical_figures"
os.makedirs(OUTPUT_DIR, exist_ok=True)
os.makedirs(FIGURES_DIR, exist_ok=True)

NM_PER_PX = 1.0
MIN_CLUSTER_SIZE = 1
DBSCAN_MIN_SAMPLES = 3
TAG = f"mcs_{MIN_CLUSTER_SIZE:02d}_ms_{DBSCAN_MIN_SAMPLES:02d}"

BLACKLIST = {
    ("iso", 20, 5), ("control", 5, 20), ("control", 20, 16),
    ("control", 20, 20), ("control", 20, 224), ("iso", 20, 1),
    ("control", 5, 23), ("control", 20, 18), ("iso", 5, 1),
}

FILE_PAT = re.compile(r'^(iso|control)_(\d+min)_c(\d+)_retained_pca\.txt$', re.IGNORECASE)

def key_for(cond, time_str, cell):
    cid = f"c{int(str(cell).lower().replace('c',''))}"
    return (str(cond).lower(), str(time_str).lower(), cid)

def minutes_from_time_str(t):
    m = re.search(r'(\d+)', str(t))
    return int(m.group(1)) if m else None

def is_blacklisted(cond, minutes, cell):
    return (str(cond).lower(), int(minutes), int(cell)) in BLACKLIST

def read_area_from_report(fpath):
    """Read final_area and final_points from the corresponding _filter_report.txt file."""
    report_path = fpath.replace('_retained_pca.txt', '_filter_report.txt')
    final_area = np.nan
    final_points = np.nan
    if os.path.exists(report_path):
        content = None
        for enc in ('utf-8', 'latin-1', 'cp1252'):
            try:
                with open(report_path, 'r', encoding=enc) as f:
                    content = f.read()
                break
            except:
                pass
        if content:
            for pat in (r'Final area\s*\([^)]*\):\s*([0-9.]+)',
                        r'Final area[^:]*:\s*([0-9.]+)'):
                mm = re.search(pat, content, flags=re.IGNORECASE)
                if mm:
                    try:
                        final_area = float(mm.group(1))
                        break
                    except:
                        pass
            mpts = re.search(r'Final points[:\s]+([0-9]+)', content, flags=re.IGNORECASE)
            if mpts:
                try:
                    final_points = float(mpts.group(1))
                except:
                    pass
    sd = (final_points / final_area) if (final_area > 0 and not np.isnan(final_points)) else np.nan
    return sd, final_area, final_points

# ============================================================
# STEP 1: LOAD DATA
# ============================================================
print("="*80)
print("STEP 1: Loading data...")
print("="*80)

# Find *_retained_pca.txt files in backup directory
all_files = [f for f in os.listdir(INPUT_DIR) if os.path.isfile(os.path.join(INPUT_DIR, f))]
files_pca = sorted([os.path.join(INPUT_DIR, f) for f in all_files if '_retained_pca.txt' in f])

print(f"Found {len(files_pca)} retained_pca files")

pca_data = {}
meta = []

eligible = []
for file_path in files_pca:
    base = os.path.basename(file_path)
    m = FILE_PAT.match(base)
    if not m:
        print(f"  Skipping (no match): {base}")
        continue
    cond = m.group(1).lower()
    time_str = m.group(2).lower()
    cell = int(m.group(3))
    minutes = minutes_from_time_str(time_str)
    if is_blacklisted(cond, minutes, cell):
        print(f"  Skipping (blacklisted): {base}")
        continue
    eligible.append((file_path, cond, time_str, minutes, cell))

print(f"Eligible files: {len(eligible)}")

for file_path, cond, time_str, minutes, cell in eligible:
    try:
        df = pd.read_csv(file_path, sep='\t')
        if not {'x', 'y'}.issubset(df.columns):
            print(f"  Skipping (no x,y): {os.path.basename(file_path)}")
            continue
        k = key_for(cond, time_str, cell)
        pca_data[k] = df[['x', 'y']].astype(float).copy()
        sd, fa, fp = read_area_from_report(file_path)
        meta.append({
            'group': cond, 'time': time_str, 'cell_id': f'c{cell}',
            'file_path': file_path, 'n_points': int(len(df)),
            'surface_density': sd, 'final_area': fa, 'final_points': fp
        })
    except Exception as e:
        print(f"  Failed: {os.path.basename(file_path)}: {e}")

print(f"Loaded {len(pca_data)} cells")
for k in sorted(pca_data.keys()):
    print(f"  {k[0]:>10} {k[1]:>6} {k[2]:<6} -> {len(pca_data[k]):>6} points")

# ============================================================
# STEP 2: DBSCAN CLUSTERING
# ============================================================
print("\n" + "="*80)
print("STEP 2: DBSCAN clustering...")
print("="*80)

def dbscan_labels_ms_rule(coords, ms):
    nn = NearestNeighbors(n_neighbors=ms + 1)
    nn.fit(coords)
    dists, _ = nn.kneighbors(coords)
    eps = 4.0 * np.percentile(dists[:, -1], 5)
    db = DBSCAN(eps=eps, min_samples=ms).fit(coords)
    return db.labels_, eps

v1_data = {}
for k, df in pca_data.items():
    coords = df[['x','y']].to_numpy(float)
    labels, eps_used = dbscan_labels_ms_rule(coords, DBSCAN_MIN_SAMPLES)
    out_df = df.copy()
    out_df['cluster_label'] = labels.astype(int)
    v1_data[k] = out_df
    n_clusters = len(np.unique(labels[labels >= 0]))
    print(f"  {k[0]:>10} {k[2]:<6} -> {n_clusters:>5} clusters (eps={eps_used:.1f})")

# ============================================================
# STEP 3: HULL/NND PRECOMPUTE
# ============================================================
print("\n" + "="*80)
print("STEP 3: Computing hulls and NND...")
print("="*80)

def _safe_hull(pts_xy):
    pts_xy = np.asarray(pts_xy, dtype=float)
    if pts_xy.shape[0] < 3:
        return pts_xy
    try:
        hull = ConvexHull(pts_xy)
        return pts_xy[hull.vertices]
    except:
        return pts_xy

nnd_lines = {}
for cell_key, df in v1_data.items():
    dfc = df.loc[df['cluster_label'] >= 0, ['cluster_label', 'x', 'y']]
    if dfc.empty or dfc['cluster_label'].nunique() < 2:
        nnd_lines[cell_key] = []
        continue

    hulls_local = {}
    P_list, owner_list = [], []
    for cid, g in dfc.groupby('cluster_label', sort=False):
        pts = g[['x','y']].to_numpy(dtype=float)
        H = _safe_hull(pts)
        hulls_local[int(cid)] = H
        if H.size:
            P_list.append(H)
            owner_list.append(np.full(H.shape[0], int(cid), dtype=np.int64))

    if len(P_list) < 2:
        nnd_lines[cell_key] = []
        continue

    P = np.vstack(P_list)
    owners = np.concatenate(owner_list).astype(np.int64)
    if np.unique(owners).size < 2:
        nnd_lines[cell_key] = []
        continue

    tree = cKDTree(P)
    N = P.shape[0]
    k = min(max(8, 2), max(2, min(64, N)))
    resolved = np.zeros(N, dtype=bool)
    chosen_dist = np.full(N, np.inf)
    chosen_idx = np.full(N, -1, dtype=np.int64)

    while True:
        k_eff = min(k, N)
        dists, idxs = tree.query(P, k=k_eff, workers=-1)
        if k_eff == 1:
            dists = dists[:, None]; idxs = idxs[:, None]
        diff_mask = owners[idxs] != owners[:, None]
        has_diff = diff_mask.any(axis=1)
        newly = (~resolved) & has_diff
        if np.any(newly):
            fp = np.argmax(diff_mask[newly], axis=1)
            ri = np.flatnonzero(newly)
            chosen_idx[ri] = idxs[ri, fp]
            chosen_dist[ri] = dists[ri, fp]
            resolved[ri] = True
        if resolved.all() or k_eff == N:
            break
        k = min(k * 2, N)

    nn = []
    used = set()
    for a in np.unique(owners):
        ma = (owners == a) & resolved
        if not np.any(ma): continue
        best = np.argmin(np.where(ma, chosen_dist, np.inf))
        if not np.isfinite(chosen_dist[best]): continue
        j = int(chosen_idx[best])
        b = int(owners[j])
        if a == b: continue
        edge = (min(a,b), max(a,b))
        if edge in used: continue
        used.add(edge)
        nn.append(((float(P[best][0]), float(P[best][1])),
                    (float(P[j][0]), float(P[j][1])),
                    float(chosen_dist[best])))
    nnd_lines[cell_key] = nn
    print(f"  {cell_key[0]:>10} {cell_key[2]:<6} -> {len(nn)} NND lines")

# ============================================================
# STEP 4: PER-CELL SUMMARY
# ============================================================
print("\n" + "="*80)
print("STEP 4: Per-cell summary...")
print("="*80)

PCTL_INT = 95
summary_rows = []
for key, df in v1_data.items():
    clustered = df[df['cluster_label'] >= 0]
    sizes = clustered['cluster_label'].value_counts().to_numpy(dtype=int)
    mean_size = float(sizes.mean()) if sizes.size else np.nan
    pctl_size = float(np.percentile(sizes.astype(float), PCTL_INT)) if sizes.size else np.nan

    d_px = np.array([float(d) for _,_,d in nnd_lines.get(key,[])], dtype=float)
    mean_nnd = float(d_px.mean() * NM_PER_PX) if d_px.size else np.nan

    m_meta = next((m for m in meta if m['group']==key[0] and m['time']==key[1] and m['cell_id']==key[2]), {})
    fa = float(m_meta.get('final_area', np.nan)) if m_meta.get('final_area') is not None else np.nan
    sd = float(m_meta.get('surface_density', np.nan)) if m_meta.get('surface_density') is not None else np.nan
    density_post = float((df['cluster_label'] >= 0).sum()) / fa if np.isfinite(fa) and fa > 0 else np.nan

    summary_rows.append({
        'group': key[0], 'time': key[1], 'cell_id': key[2],
        'n_clusters': int(len(sizes)),
        'mean_cluster_size': mean_size,
        'cluster_size_percentile': pctl_size,
        'mean_NND_nm': mean_nnd,
        'density_post_pts_per_um2': density_post,
        'final_area': fa,
    })

summary_df = pd.DataFrame(summary_rows)
summary_csv = os.path.join(OUTPUT_DIR, f"cell_summary_cluster_nnd_density_{TAG}.csv")
summary_df.to_csv(summary_csv, index=False)
print(summary_df[['group','time','cell_id','n_clusters','mean_cluster_size']].to_string(index=False))

# ============================================================
# STEP 5: HOPKINS STATISTIC
# ============================================================
print("\n" + "="*80)
print("STEP 5: Hopkins statistic (100 iterations per cluster)...")
print("="*80)

def hopkins_statistic(points, n_samples=None, n_iterations=100, seed=None):
    n = len(points)
    if n < 10:
        return np.nan
    rng = np.random.RandomState(seed)
    if n_samples is None:
        n_samples = min(max(10, n // 10), 30)
    if n_samples >= n:
        n_samples = n - 1
    vals = []
    for _ in range(n_iterations):
        sidx = rng.choice(n, n_samples, replace=False)
        mins = points.min(axis=0)
        maxs = points.max(axis=0)
        rpts = rng.uniform(mins, maxs, (n_samples, 2))
        tree = cKDTree(points)
        w = tree.query(rpts)[0]
        u = []
        for idx in sidx:
            other = np.delete(points, idx, axis=0)
            if len(other) == 0: continue
            t2 = cKDTree(other)
            u.append(t2.query(points[idx].reshape(1,-1))[0][0])
        if not u: continue
        u = np.array(u)
        vals.append(np.sum(u) / (np.sum(u) + np.sum(w)))
    return np.mean(vals) if vals else np.nan

hopkins_data = []
cluster_counter = 0
category_order = ['Small', 'Medium-Small', 'Medium-Large', 'Large', 'Supercluster']

for key in sorted(v1_data.keys()):
    if key[1] != '5min':
        continue
    group, tstr, cell_id = key
    df = v1_data[key]
    clustered = df[df['cluster_label'] >= 0]
    n_cl = clustered['cluster_label'].nunique()
    done = 0

    for cid_val in clustered['cluster_label'].unique():
        cluster = clustered[clustered['cluster_label'] == cid_val]
        sz = len(cluster)
        if sz <= 6: cat = 'Small'
        elif sz <= 10: cat = 'Medium-Small'
        elif sz <= 21: cat = 'Medium-Large'
        elif sz <= 76: cat = 'Large'
        else: cat = 'Supercluster'

        pts = cluster[['x','y']].values
        h = hopkins_statistic(pts, n_iterations=100, seed=RANDOM_SEED + cluster_counter)
        cluster_counter += 1
        done += 1

        hopkins_data.append({
            'group': group, 'cell_id': cell_id,
            'cluster_id': cid_val, 'size': sz,
            'category': cat, 'hopkins': h
        })

    print(f"  {group:>10} {cell_id:<6} -> {done} clusters processed")

hopkins_df = pd.DataFrame(hopkins_data)
print(f"\nTotal clusters analyzed: {len(hopkins_df)}")
print(f"  With valid Hopkins: {hopkins_df['hopkins'].notna().sum()}")

# ============================================================
# STEP 6: PLAN A — Cell-Level Aggregation
# ============================================================
print("\n" + "="*80)
print("PLAN A: Cell-Level Aggregation (RECOMMENDED)")
print("="*80)

cell_level = (hopkins_df
    .groupby(['group', 'cell_id', 'category'])
    .agg(mean_hopkins=('hopkins', 'mean'),
         median_hopkins=('hopkins', 'median'),
         n_clusters=('hopkins', 'count'))
    .reset_index()
)
cell_level = cell_level[cell_level['n_clusters'] >= 3]

nested_results = []
for cat in category_order:
    cd = cell_level[cell_level['category'] == cat]
    ctrl = cd[cd['group'] == 'control']['mean_hopkins'].dropna().values
    iso = cd[cd['group'] == 'iso']['mean_hopkins'].dropna().values

    if len(ctrl) >= 2 and len(iso) >= 2:
        stat, p_val = stats.mannwhitneyu(ctrl, iso, alternative='two-sided')
        eff = (np.mean(iso) - np.mean(ctrl)) / np.mean(ctrl) * 100
        sig = '***' if p_val < 0.001 else '**' if p_val < 0.01 else '*' if p_val < 0.05 else 'ns'
        nested_results.append({
            'category': cat, 'n_cells_Basal': len(ctrl), 'n_cells_BAR': len(iso),
            'mean_Basal': np.mean(ctrl), 'mean_BAR': np.mean(iso),
            'effect_pct': eff, 'p_value': p_val, 'sig': sig
        })
        print(f"  {cat:<16} Basal(n={len(ctrl)})={np.mean(ctrl):.4f}  BAR(n={len(iso)})={np.mean(iso):.4f}  p={p_val:.4f} {sig}")
    else:
        print(f"  {cat:<16} Insufficient cells (Basal={len(ctrl)}, BAR={len(iso)})")

nested_df = pd.DataFrame(nested_results)
nested_df.to_csv(os.path.join(FIGURES_DIR, f"hopkins_planA_cell_level_{TAG}.csv"), index=False)

# ============================================================
# STEP 7: PLAN B — Linear Mixed Model
# ============================================================
print("\n" + "="*80)
print("PLAN B: Linear Mixed Model (Hopkins ~ Group + (1|Cell))")
print("="*80)

hopkins_df['group_binary'] = (hopkins_df['group'] == 'iso').astype(int)
hopkins_df['cell_id_str'] = hopkins_df['group'] + '_' + hopkins_df['cell_id']

mixed_results = []
for cat in category_order:
    cd = hopkins_df[hopkins_df['category'] == cat].dropna(subset=['hopkins']).copy()
    if len(cd) < 20:
        print(f"  {cat:<16} Insufficient data (n={len(cd)})")
        continue
    cpg = cd.groupby('group')['cell_id'].nunique()
    if (cpg < 2).any():
        print(f"  {cat:<16} Not enough cells per group")
        continue
    try:
        model = MixedLM.from_formula('hopkins ~ group_binary', groups='cell_id_str', data=cd)
        result = model.fit(method='lbfgs', maxiter=200)
        gp = result.pvalues['group_binary']
        gc = result.fe_params['group_binary']
        bm = cd[cd['group']=='control']['hopkins'].mean()
        im = cd[cd['group']=='iso']['hopkins'].mean()
        eff = (im - bm) / bm * 100
        sig = '***' if gp < 0.001 else '**' if gp < 0.01 else '*' if gp < 0.05 else 'ns'
        mixed_results.append({
            'category': cat, 'n_clusters': len(cd), 'n_cells': cd['cell_id_str'].nunique(),
            'mean_Basal': bm, 'mean_BAR': im, 'effect_pct': eff,
            'LMM_coefficient': gc, 'LMM_p_value': gp, 'sig': sig
        })
        print(f"  {cat:<16} n={len(cd)}, cells={cd['cell_id_str'].nunique()}  p={gp:.4f} {sig}")
    except Exception as e:
        print(f"  {cat:<16} Mixed model failed: {e}")

mixed_df = pd.DataFrame(mixed_results)
mixed_df.to_csv(os.path.join(FIGURES_DIR, f"hopkins_planB_mixed_model_{TAG}.csv"), index=False)

# ============================================================
# STEP 8: PLAN C — Simple Cluster-Level (reference)
# ============================================================
print("\n" + "="*80)
print("PLAN C: Simple Cluster-Level Comparison (REFERENCE ONLY)")
print("WARNING: p-values inflated by pseudoreplication!")
print("="*80)

simple_results = []
for cat in category_order:
    ctrl_h = hopkins_df[(hopkins_df['group']=='control') & (hopkins_df['category']==cat)]['hopkins'].dropna()
    iso_h = hopkins_df[(hopkins_df['group']=='iso') & (hopkins_df['category']==cat)]['hopkins'].dropna()
    if len(ctrl_h) > 0 and len(iso_h) > 0:
        st, pv = stats.mannwhitneyu(ctrl_h, iso_h, alternative='two-sided')
        eff = (iso_h.mean() - ctrl_h.mean()) / ctrl_h.mean() * 100
        sig = '***' if pv < 0.001 else '**' if pv < 0.01 else '*' if pv < 0.05 else 'ns'
        simple_results.append({
            'category': cat, 'n_Basal': len(ctrl_h), 'n_BAR': len(iso_h),
            'mean_Basal': ctrl_h.mean(), 'mean_BAR': iso_h.mean(),
            'effect_pct': eff, 'p_value_SIMPLE': pv, 'sig': sig
        })
        print(f"  {cat:<16} Basal(n={len(ctrl_h)}) BAR(n={len(iso_h)})  p={pv:.6f} {sig}")

simple_df = pd.DataFrame(simple_results)
simple_df.to_csv(os.path.join(FIGURES_DIR, f"hopkins_planC_simple_{TAG}.csv"), index=False)

# ============================================================
# SENSITIVITY COMPARISON
# ============================================================
print("\n" + "="*80)
print("SENSITIVITY COMPARISON: All Methods")
print("="*80)
print(f"{'Category':<16} {'p_simple':>12} {'p_nested':>12} {'p_mixed':>12}")
print("-"*52)

comparison = []
for cat in category_order:
    row = {'category': cat}
    sr = simple_df[simple_df['category']==cat]
    nr = nested_df[nested_df['category']==cat]
    mr = mixed_df[mixed_df['category']==cat]
    row['p_simple'] = sr['p_value_SIMPLE'].values[0] if len(sr) else np.nan
    row['p_nested'] = nr['p_value'].values[0] if len(nr) else np.nan
    row['p_mixed'] = mr['LMM_p_value'].values[0] if len(mr) else np.nan
    comparison.append(row)
    ps = f"{row['p_simple']:.6f}" if np.isfinite(row.get('p_simple', np.nan)) else "N/A"
    pn = f"{row['p_nested']:.6f}" if np.isfinite(row.get('p_nested', np.nan)) else "N/A"
    pm = f"{row['p_mixed']:.6f}" if np.isfinite(row.get('p_mixed', np.nan)) else "N/A"
    print(f"  {cat:<16} {ps:>12} {pn:>12} {pm:>12}")

comparison_df = pd.DataFrame(comparison)
comparison_df.to_csv(os.path.join(FIGURES_DIR, f"hopkins_method_comparison_{TAG}.csv"), index=False)

# ============================================================
# STEP 9: ANCOVA
# ============================================================
print("\n" + "="*80)
print("ANCOVA: BAR Effect Controlling for Cell Area")
print("="*80)

summary_5min = summary_df[summary_df['time'] == '5min'].copy()
summary_5min['group_binary'] = (summary_5min['group'] == 'iso').astype(int)

ancova_metrics = {
    'mean_cluster_size': 'Mean Cluster Size',
    'cluster_size_percentile': '95th Percentile Size',
    'mean_NND_nm': 'Mean NND (nm)',
    'density_post_pts_per_um2': 'RyR Density'
}

ancova_results = []
for metric, label in ancova_metrics.items():
    cdf = summary_5min.dropna(subset=[metric, 'final_area'])
    if len(cdf) < 5:
        print(f"  {label}: Insufficient data")
        continue

    basal_m = cdf[cdf['group']=='control'][metric].mean()
    bar_m = cdf[cdf['group']=='iso'][metric].mean()
    pct = ((bar_m - basal_m) / basal_m * 100) if basal_m != 0 else np.nan

    model = smf.ols(f'{metric} ~ final_area + group_binary', data=cdf).fit()
    ap = model.pvalues.get('group_binary', np.nan)
    asig = '***' if ap < 0.001 else '**' if ap < 0.01 else '*' if ap < 0.05 else 'ns'

    bv = cdf[cdf['group']=='control'][metric].values
    iv = cdf[cdf['group']=='iso'][metric].values
    _, mwp = stats.mannwhitneyu(bv, iv, alternative='two-sided') if len(bv)>0 and len(iv)>0 else (np.nan, np.nan)
    msig = '***' if mwp < 0.001 else '**' if mwp < 0.01 else '*' if mwp < 0.05 else 'ns'

    ancova_results.append({
        'Metric': label, 'Basal_Mean': basal_m, 'BAR_Mean': bar_m,
        'Pct_Change': pct, 'ANCOVA_p': ap, 'ANCOVA_sig': asig,
        'MWU_p': mwp, 'MWU_sig': msig, 'R2': model.rsquared
    })
    print(f"  {label:<25} Basal={basal_m:.2f} BAR={bar_m:.2f} ({pct:+.1f}%)  ANCOVA p={ap:.4f} {asig}  MWU p={mwp:.4f} {msig}")

ancova_df = pd.DataFrame(ancova_results)
ancova_df.to_csv(os.path.join(FIGURES_DIR, f"ancova_results_{TAG}.csv"), index=False)

# ============================================================
# STEP 10: FIGURES
# ============================================================
print("\n" + "="*80)
print("Generating figures...")
print("="*80)

control_color = '#ff7f0e'
iso_color = '#1f77b4'

# Figure 1: Hopkins nested analysis
fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(15, 6))
for i, cat in enumerate(category_order):
    cd = cell_level[cell_level['category'] == cat]
    bd = cd[cd['group'] == 'control']['mean_hopkins'].values
    id_ = cd[cd['group'] == 'iso']['mean_hopkins'].values
    if len(bd) > 0:
        ax1.boxplot([bd], positions=[i*2], widths=0.6, patch_artist=True, showfliers=False,
                    medianprops=dict(color='black', linewidth=1.5),
                    boxprops=dict(edgecolor='black', facecolor=control_color))
    if len(id_) > 0:
        ax1.boxplot([id_], positions=[i*2+0.8], widths=0.6, patch_artist=True, showfliers=False,
                    medianprops=dict(color='black', linewidth=1.5),
                    boxprops=dict(edgecolor='black', facecolor=iso_color))

ax1.axhline(y=0.5, color='red', linestyle='--', alpha=0.5, linewidth=1)
ax1.axhline(y=0.75, color='green', linestyle='--', alpha=0.5, linewidth=1)
ax1.set_xlabel('Cluster Size Category', fontsize=12)
ax1.set_ylabel('Hopkins Statistic (Cell-Level Mean)', fontsize=12)
ax1.set_title('Plan A: Cell-Level Aggregation', fontsize=14)
ax1.set_xticks([i*2+0.4 for i in range(len(category_order))])
ax1.set_xticklabels(category_order, rotation=45, ha='right')
ax1.legend(handles=[Patch(facecolor=control_color, edgecolor='black', label='Basal'),
                     Patch(facecolor=iso_color, edgecolor='black', label='BAR')], loc='upper right')
ax1.grid(True, alpha=0.3)

if len(nested_df) > 0:
    xp = np.arange(len(nested_df))
    colors = ['steelblue' if p < 0.05 else 'gray' for p in nested_df['p_value']]
    ax2.bar(xp, nested_df['effect_pct'], color=colors, alpha=0.7)
    for i_b, (es, s) in enumerate(zip(nested_df['effect_pct'], nested_df['sig'])):
        if s != 'ns':
            ax2.text(i_b, es + (0.5 if es > 0 else -0.5), s, ha='center',
                    va='bottom' if es > 0 else 'top', fontsize=12, fontweight='bold')
    ax2.set_xlabel('Category', fontsize=12)
    ax2.set_ylabel('% Change (BAR vs Basal)', fontsize=12)
    ax2.set_title('Plan A: Effect Sizes', fontsize=14)
    ax2.set_xticks(xp)
    ax2.set_xticklabels(nested_df['category'], rotation=45, ha='right')
    ax2.axhline(y=0, color='black', linewidth=1)
    ax2.grid(True, alpha=0.3)

plt.suptitle(f'Hopkins Statistic: Cell-Level Nested Analysis (seed={RANDOM_SEED})', fontsize=16)
plt.tight_layout()
plt.savefig(os.path.join(FIGURES_DIR, f"hopkins_planA_{TAG}.png"), dpi=300, bbox_inches="tight")
plt.close()

# Figure 2: Method comparison
fig, ax = plt.subplots(figsize=(12, 5))
xp = np.arange(len(comparison_df))
w = 0.25
ax.bar(xp - w, comparison_df['p_simple'], w, label='Plan C: Simple (inflated)', color='#d62728', alpha=0.7)
ax.bar(xp, comparison_df['p_nested'], w, label='Plan A: Cell-level', color='#2ca02c', alpha=0.7)
ax.bar(xp + w, comparison_df['p_mixed'], w, label='Plan B: Mixed model', color='#9467bd', alpha=0.7)
ax.axhline(y=0.05, color='red', linestyle='--', alpha=0.7, linewidth=1.5, label='alpha=0.05')
ax.set_xlabel('Cluster Size Category', fontsize=12)
ax.set_ylabel('p-value', fontsize=12)
ax.set_title('Hopkins: P-Value Comparison Across Methods', fontsize=14)
ax.set_xticks(xp)
ax.set_xticklabels(comparison_df['category'], rotation=45, ha='right')
ax.legend(loc='upper left', fontsize=10)
ax.grid(True, alpha=0.3)
plt.tight_layout()
plt.savefig(os.path.join(FIGURES_DIR, f"hopkins_comparison_{TAG}.png"), dpi=300, bbox_inches="tight")
plt.close()

# Figure 3: ANCOVA scatter plots
if len(ancova_df) > 0:
    n_metrics = len(ancova_metrics)
    fig, axes = plt.subplots(2, 2, figsize=(14, 10))
    axes = axes.flatten()
    for idx, (metric, label) in enumerate(ancova_metrics.items()):
        ax = axes[idx]
        cdf = summary_5min.dropna(subset=[metric, 'final_area'])
        if len(cdf) < 5:
            ax.text(0.5, 0.5, 'Insufficient data', ha='center', va='center', transform=ax.transAxes)
            ax.set_title(label)
            continue
        model = smf.ols(f'{metric} ~ final_area + group_binary', data=cdf).fit()
        ctrl_d = cdf[cdf['group']=='control']
        iso_d = cdf[cdf['group']=='iso']
        ax.scatter(ctrl_d['final_area'], ctrl_d[metric], color=control_color, s=80, alpha=0.7, label='Basal', edgecolors='black')
        ax.scatter(iso_d['final_area'], iso_d[metric], color=iso_color, s=80, alpha=0.7, label='BAR', edgecolors='black')
        xr = np.linspace(cdf['final_area'].min(), cdf['final_area'].max(), 100)
        yc = model.params['Intercept'] + model.params['final_area'] * xr
        yi = model.params['Intercept'] + model.params['group_binary'] + model.params['final_area'] * xr
        ax.plot(xr, yc, '--', color=control_color, linewidth=2, alpha=0.8)
        ax.plot(xr, yi, '--', color=iso_color, linewidth=2, alpha=0.8)
        pv = model.pvalues['group_binary']
        st = '***' if pv < 0.001 else '**' if pv < 0.01 else '*' if pv < 0.05 else 'ns'
        ax.text(0.05, 0.95, f'ANCOVA p={pv:.4f} {st}', transform=ax.transAxes, fontsize=10,
               bbox=dict(boxstyle='round', facecolor='white', alpha=0.8), va='top')
        ax.set_xlabel('Cell Area (um2)', fontsize=11)
        ax.set_ylabel(label, fontsize=11)
        ax.set_title(label, fontsize=12, fontweight='bold')
        if idx == 0: ax.legend(loc='lower right', fontsize=10)
        ax.grid(True, alpha=0.3)
    plt.suptitle('ANCOVA: BAR Effects (Controlling for Cell Area)', fontsize=14, fontweight='bold')
    plt.tight_layout()
    plt.savefig(os.path.join(FIGURES_DIR, f"ancova_all_{TAG}.png"), dpi=300, bbox_inches="tight")
    plt.close()

# ============================================================
# STEP 11: README
# ============================================================
print("\n" + "="*80)
print("Generating README...")
print("="*80)

lines_out = []
lines_out.append("# dSTORM Statistical Analysis Results\n\n")
lines_out.append(f"**Generated:** {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
lines_out.append(f"**Random Seed:** {RANDOM_SEED}\n\n")
lines_out.append(f"**Cells:** {len([k for k in v1_data if k[1]=='5min' and k[0]=='control'])} Basal, "
                 f"{len([k for k in v1_data if k[1]=='5min' and k[0]=='iso'])} BAR (5 min)\n\n")

lines_out.append("## Hopkins Statistic\n\n")
lines_out.append("### Plan A: Cell-Level Aggregation (RECOMMENDED)\n\n")
lines_out.append("| Category | n_Basal | n_BAR | Mean_Basal | Mean_BAR | Effect(%) | p-value | Sig |\n")
lines_out.append("|----------|---------|-------|------------|----------|-----------|---------|-----|\n")
for _, r in nested_df.iterrows():
    lines_out.append(f"| {r['category']} | {r['n_cells_Basal']} | {r['n_cells_BAR']} | "
                     f"{r['mean_Basal']:.4f} | {r['mean_BAR']:.4f} | {r['effect_pct']:+.2f}% | "
                     f"{r['p_value']:.4f} | {r['sig']} |\n")
lines_out.append("\n")

lines_out.append("### Plan B: Linear Mixed Model\n\n")
lines_out.append("| Category | n_clusters | n_cells | LMM_p | Sig |\n")
lines_out.append("|----------|-----------|---------|-------|-----|\n")
for _, r in mixed_df.iterrows():
    lines_out.append(f"| {r['category']} | {r['n_clusters']} | {r['n_cells']} | "
                     f"{r['LMM_p_value']:.4f} | {r['sig']} |\n")
lines_out.append("\n")

lines_out.append("### Plan C: Simple Cluster-Level (Reference Only)\n\n")
lines_out.append("**WARNING: p-values inflated by pseudoreplication**\n\n")
lines_out.append("| Category | n_Basal | n_BAR | p_simple | Sig |\n")
lines_out.append("|----------|---------|-------|----------|-----|\n")
for _, r in simple_df.iterrows():
    lines_out.append(f"| {r['category']} | {r['n_Basal']} | {r['n_BAR']} | "
                     f"{r['p_value_SIMPLE']:.6f} | {r['sig']} |\n")
lines_out.append("\n")

lines_out.append("### Method Comparison\n\n")
lines_out.append("| Category | p_simple | p_nested (A) | p_mixed (B) |\n")
lines_out.append("|----------|----------|--------------|-------------|\n")
for _, r in comparison_df.iterrows():
    ps = f"{r['p_simple']:.6f}" if pd.notna(r['p_simple']) else "N/A"
    pn = f"{r['p_nested']:.6f}" if pd.notna(r['p_nested']) else "N/A"
    pm = f"{r['p_mixed']:.6f}" if pd.notna(r['p_mixed']) else "N/A"
    lines_out.append(f"| {r['category']} | {ps} | {pn} | {pm} |\n")
lines_out.append("\n")

lines_out.append("## ANCOVA Results\n\n")
lines_out.append("| Metric | Basal | BAR | Change(%) | ANCOVA_p | MWU_p | ANCOVA_sig | MWU_sig |\n")
lines_out.append("|--------|-------|-----|-----------|----------|-------|------------|--------|\n")
for _, r in ancova_df.iterrows():
    lines_out.append(f"| {r['Metric']} | {r['Basal_Mean']:.2f} | {r['BAR_Mean']:.2f} | "
                     f"{r['Pct_Change']:+.1f}% | {r['ANCOVA_p']:.4f} | {r['MWU_p']:.4f} | "
                     f"{r['ANCOVA_sig']} | {r['MWU_sig']} |\n")
lines_out.append("\n")

lines_out.append("## Reproducibility\n\n")
lines_out.append(f"- RANDOM_SEED = {RANDOM_SEED}\n")
lines_out.append("- Each cluster gets deterministic seed: RANDOM_SEED + cluster_index\n")
lines_out.append("- Re-running produces identical results\n")

readme_path = os.path.join(FIGURES_DIR, "README_Statistical_Results.md")
with open(readme_path, 'w', encoding='utf-8') as f:
    f.writelines(lines_out)

print(f"\nREADME saved: {readme_path}")
print(f"Figures saved to: {FIGURES_DIR}")
print("\n" + "="*80)
print("ALL ANALYSES COMPLETE")
print("="*80)
