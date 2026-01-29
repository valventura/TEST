"""
Internal spatial organization analysis for RyR clusters.
Tests: Within-cluster NND, Clark-Evans ratio, Ripley's L function.
Runs Plans A (cell-level), B (LMM), C (simple) on each metric.

Uses 14 cells from retained_txt_pca_backup directory.
"""
import sys, os, re, warnings, random, datetime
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

INPUT_DIR   = r"C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup"
FIGURES_DIR = r"C:\Users\venturasubirav2\claude\TEST\HOPKINS TEST\statistical_figures"
os.makedirs(FIGURES_DIR, exist_ok=True)

DBSCAN_MIN_SAMPLES = 3
TAG = "spatial_org"

BLACKLIST = {
    ("iso", 20, 5), ("control", 5, 20), ("control", 20, 16),
    ("control", 20, 20), ("control", 20, 224), ("iso", 20, 1),
    ("control", 5, 23), ("control", 20, 18), ("iso", 5, 1),
}

FILE_PAT = re.compile(r'^(iso|control)_(\d+min)_c(\d+)_retained_pca\.txt$', re.IGNORECASE)

category_order = ['Small', 'Medium-Small', 'Medium-Large', 'Large', 'Supercluster']

def size_category(sz):
    if sz <= 6: return 'Small'
    elif sz <= 10: return 'Medium-Small'
    elif sz <= 21: return 'Medium-Large'
    elif sz <= 76: return 'Large'
    else: return 'Supercluster'

# ============================================================
# STEP 1: LOAD DATA + DBSCAN
# ============================================================
print("=" * 80)
print("STEP 1: Loading data and running DBSCAN...")
print("=" * 80)

def dbscan_ms(coords, ms):
    nn = NearestNeighbors(n_neighbors=ms + 1)
    nn.fit(coords)
    dists, _ = nn.kneighbors(coords)
    eps = 4.0 * np.percentile(dists[:, -1], 5)
    db = DBSCAN(eps=eps, min_samples=ms).fit(coords)
    return db.labels_, eps

cell_data = {}  # key -> (coords_array, labels_array)

for f in sorted(os.listdir(INPUT_DIR)):
    m = FILE_PAT.match(f)
    if not m:
        continue
    cond = m.group(1).lower()
    time_str = m.group(2).lower()
    cell = int(m.group(3))
    minutes = int(re.search(r'(\d+)', time_str).group(1))
    if (cond, minutes, cell) in BLACKLIST:
        continue

    df = pd.read_csv(os.path.join(INPUT_DIR, f), sep='\t')
    coords = df[['x', 'y']].values.astype(float)
    labels, eps = dbscan_ms(coords, DBSCAN_MIN_SAMPLES)
    key = (cond, time_str, f"c{cell}")
    cell_data[key] = (coords, labels)
    n_cl = len(np.unique(labels[labels >= 0]))
    print(f"  {cond:>7} c{cell:<3}: {len(coords):>6} pts, {n_cl:>5} clusters (eps={eps:.1f})")

print(f"\nLoaded {len(cell_data)} cells")

# ============================================================
# STEP 2: COMPUTE SPATIAL METRICS PER CLUSTER
# ============================================================
print("\n" + "=" * 80)
print("STEP 2: Computing spatial metrics per cluster...")
print("  - Within-cluster mean NND")
print("  - Clark-Evans ratio (R)")
print("  - Ripley's L deviation at characteristic scale")
print("=" * 80)


def within_cluster_nnd(pts):
    """Mean nearest-neighbor distance within a cluster."""
    if len(pts) < 2:
        return np.nan
    tree = cKDTree(pts)
    dists, _ = tree.query(pts, k=2)  # k=2 because closest is self
    nnd = dists[:, 1]
    return float(np.mean(nnd))


def clark_evans_ratio(pts):
    """Clark-Evans R = observed_mean_NND / expected_mean_NND under CSR.
    R < 1: regular/dispersed, R = 1: random, R > 1: clustered.
    Expected NND under CSR = 1 / (2 * sqrt(density))
    where density = n / area (convex hull area).
    """
    n = len(pts)
    if n < 5:
        return np.nan
    try:
        hull = ConvexHull(pts)
        area = hull.volume  # 2D: volume = area
    except:
        return np.nan
    if area <= 0:
        return np.nan

    tree = cKDTree(pts)
    dists, _ = tree.query(pts, k=2)
    observed_mean_nnd = np.mean(dists[:, 1])

    density = n / area
    expected_mean_nnd = 1.0 / (2.0 * np.sqrt(density))

    if expected_mean_nnd <= 0:
        return np.nan
    return float(observed_mean_nnd / expected_mean_nnd)


def ripleys_L_deviation(pts, n_radii=20):
    """Ripley's L(r) - r at the characteristic scale.
    Positive = clustering, zero = CSR, negative = regularity.
    Returns the mean L(r)-r across radii from 0 to max_r.
    Also returns L(r)-r at the scale of mean NND (most relevant).
    """
    n = len(pts)
    if n < 10:
        return np.nan, np.nan
    try:
        hull = ConvexHull(pts)
        area = hull.volume
    except:
        return np.nan, np.nan
    if area <= 0:
        return np.nan, np.nan

    tree = cKDTree(pts)
    # Mean NND for characteristic scale
    dists_nn, _ = tree.query(pts, k=2)
    mean_nnd = np.mean(dists_nn[:, 1])

    # Compute K(r) at multiple radii
    max_r = mean_nnd * 3
    radii = np.linspace(mean_nnd * 0.5, max_r, n_radii)
    L_devs = []

    for r in radii:
        # Count pairs within distance r
        count = 0
        for i in range(n):
            neighbors = tree.query_ball_point(pts[i], r)
            count += len(neighbors) - 1  # exclude self
        K_r = area / (n * (n - 1)) * count
        L_r = np.sqrt(K_r / np.pi) - r
        L_devs.append(L_r)

    L_devs = np.array(L_devs)
    # L at characteristic NND scale
    idx_nnd = np.argmin(np.abs(radii - mean_nnd))
    L_at_nnd = float(L_devs[idx_nnd])
    L_mean = float(np.mean(L_devs))

    return L_at_nnd, L_mean


# Process all clusters
cluster_metrics = []
total_clusters = 0
processed = 0

for key in sorted(cell_data.keys()):
    group, tstr, cell_id = key
    coords, labels = cell_data[key]
    unique_labels = np.unique(labels[labels >= 0])
    total_clusters += len(unique_labels)

    for cid in unique_labels:
        mask = labels == cid
        pts = coords[mask]
        sz = len(pts)
        cat = size_category(sz)

        # Within-cluster NND
        mean_nnd = within_cluster_nnd(pts)

        # Clark-Evans ratio (needs >= 5 points and convex hull)
        ce_ratio = clark_evans_ratio(pts)

        # Ripley's L (needs >= 10 points)
        L_at_nnd, L_mean = ripleys_L_deviation(pts)

        cluster_metrics.append({
            'group': group,
            'cell_id': cell_id,
            'cluster_id': int(cid),
            'size': sz,
            'category': cat,
            'mean_nnd': mean_nnd,
            'clark_evans_R': ce_ratio,
            'ripleys_L_at_nnd': L_at_nnd,
            'ripleys_L_mean': L_mean,
        })
        processed += 1

    print(f"  {group:>7} {cell_id:<5}: {len(unique_labels)} clusters done")

metrics_df = pd.DataFrame(cluster_metrics)
metrics_df.to_csv(os.path.join(FIGURES_DIR, f"cluster_spatial_metrics_{TAG}.csv"), index=False)

print(f"\nTotal clusters: {total_clusters}")
print(f"Valid mean_nnd: {metrics_df['mean_nnd'].notna().sum()}")
print(f"Valid clark_evans: {metrics_df['clark_evans_R'].notna().sum()}")
print(f"Valid ripleys_L: {metrics_df['ripleys_L_at_nnd'].notna().sum()}")

# ============================================================
# STEP 3: DESCRIPTIVE STATS
# ============================================================
print("\n" + "=" * 80)
print("STEP 3: Descriptive statistics by group and category")
print("=" * 80)

for metric_name in ['mean_nnd', 'clark_evans_R', 'ripleys_L_at_nnd']:
    print(f"\n--- {metric_name} ---")
    for cat in category_order:
        cd = metrics_df[metrics_df['category'] == cat].dropna(subset=[metric_name])
        ctrl = cd[cd['group'] == 'control'][metric_name]
        iso = cd[cd['group'] == 'iso'][metric_name]
        if len(ctrl) > 0 and len(iso) > 0:
            print(f"  {cat:16s}: Basal={ctrl.mean():.4f}(n={len(ctrl)})  BAR={iso.mean():.4f}(n={len(iso)})")


# ============================================================
# STEP 4: PLAN A — Cell-Level Aggregation
# ============================================================
print("\n" + "=" * 80)
print("PLAN A: Cell-Level Aggregation (per metric)")
print("=" * 80)

all_planA = {}
for metric_name, metric_label in [('mean_nnd', 'Within-Cluster NND'),
                                    ('clark_evans_R', 'Clark-Evans Ratio'),
                                    ('ripleys_L_at_nnd', "Ripley's L at NND scale")]:
    print(f"\n--- {metric_label} ---")
    cell_level = (metrics_df
        .dropna(subset=[metric_name])
        .groupby(['group', 'cell_id', 'category'])
        .agg(mean_val=(metric_name, 'mean'),
             median_val=(metric_name, 'median'),
             n_clusters=(metric_name, 'count'))
        .reset_index()
    )
    cell_level = cell_level[cell_level['n_clusters'] >= 3]

    results = []
    for cat in category_order:
        cd = cell_level[cell_level['category'] == cat]
        ctrl = cd[cd['group'] == 'control']['mean_val'].dropna().values
        iso = cd[cd['group'] == 'iso']['mean_val'].dropna().values

        if len(ctrl) >= 2 and len(iso) >= 2:
            stat, p_val = stats.mannwhitneyu(ctrl, iso, alternative='two-sided')
            eff = (np.mean(iso) - np.mean(ctrl)) / abs(np.mean(ctrl)) * 100 if np.mean(ctrl) != 0 else np.nan
            sig = '***' if p_val < 0.001 else '**' if p_val < 0.01 else '*' if p_val < 0.05 else 'ns'
            results.append({
                'metric': metric_label, 'category': cat,
                'n_cells_Basal': len(ctrl), 'n_cells_BAR': len(iso),
                'mean_Basal': np.mean(ctrl), 'mean_BAR': np.mean(iso),
                'effect_pct': eff, 'p_value': p_val, 'sig': sig
            })
            print(f"  {cat:<16} Basal(n={len(ctrl)})={np.mean(ctrl):.4f}  BAR(n={len(iso)})={np.mean(iso):.4f}  p={p_val:.4f} {sig}")
        else:
            print(f"  {cat:<16} Insufficient cells (Basal={len(ctrl)}, BAR={len(iso)})")

    rdf = pd.DataFrame(results)
    all_planA[metric_name] = rdf

planA_all = pd.concat(all_planA.values(), ignore_index=True)
planA_all.to_csv(os.path.join(FIGURES_DIR, f"spatial_planA_{TAG}.csv"), index=False)


# ============================================================
# STEP 5: PLAN B — Linear Mixed Model
# ============================================================
print("\n" + "=" * 80)
print("PLAN B: Linear Mixed Model (per metric)")
print("=" * 80)

metrics_df['group_binary'] = (metrics_df['group'] == 'iso').astype(int)
metrics_df['cell_id_str'] = metrics_df['group'] + '_' + metrics_df['cell_id']

all_planB = {}
for metric_name, metric_label in [('mean_nnd', 'Within-Cluster NND'),
                                    ('clark_evans_R', 'Clark-Evans Ratio'),
                                    ('ripleys_L_at_nnd', "Ripley's L at NND scale")]:
    print(f"\n--- {metric_label} ---")
    results = []
    for cat in category_order:
        cd = metrics_df[(metrics_df['category'] == cat)].dropna(subset=[metric_name]).copy()
        if len(cd) < 20:
            print(f"  {cat:<16} Insufficient data (n={len(cd)})")
            continue
        cpg = cd.groupby('group')['cell_id'].nunique()
        if (cpg < 2).any():
            print(f"  {cat:<16} Not enough cells per group")
            continue
        try:
            model = MixedLM.from_formula(f'{metric_name} ~ group_binary', groups='cell_id_str', data=cd)
            result = model.fit(method='lbfgs', maxiter=200)
            gp = result.pvalues.get('group_binary', np.nan)
            gc = result.fe_params.get('group_binary', np.nan)
            bm = cd[cd['group'] == 'control'][metric_name].mean()
            im = cd[cd['group'] == 'iso'][metric_name].mean()
            sig = '***' if gp < 0.001 else '**' if gp < 0.01 else '*' if gp < 0.05 else 'ns'
            results.append({
                'metric': metric_label, 'category': cat,
                'n_clusters': len(cd), 'n_cells': cd['cell_id_str'].nunique(),
                'mean_Basal': bm, 'mean_BAR': im,
                'LMM_coefficient': gc, 'LMM_p_value': gp, 'sig': sig
            })
            print(f"  {cat:<16} n={len(cd)}, cells={cd['cell_id_str'].nunique()}  coeff={gc:.4f}  p={gp:.4f} {sig}")
        except Exception as e:
            print(f"  {cat:<16} LMM failed: {e}")

    rdf = pd.DataFrame(results)
    all_planB[metric_name] = rdf

planB_all = pd.concat(all_planB.values(), ignore_index=True)
planB_all.to_csv(os.path.join(FIGURES_DIR, f"spatial_planB_{TAG}.csv"), index=False)


# ============================================================
# STEP 6: PLAN C — Simple Cluster-Level
# ============================================================
print("\n" + "=" * 80)
print("PLAN C: Simple Cluster-Level (reference, pseudoreplication warning)")
print("=" * 80)

all_planC = {}
for metric_name, metric_label in [('mean_nnd', 'Within-Cluster NND'),
                                    ('clark_evans_R', 'Clark-Evans Ratio'),
                                    ('ripleys_L_at_nnd', "Ripley's L at NND scale")]:
    print(f"\n--- {metric_label} ---")
    results = []
    for cat in category_order:
        ctrl = metrics_df[(metrics_df['group'] == 'control') & (metrics_df['category'] == cat)][metric_name].dropna()
        iso = metrics_df[(metrics_df['group'] == 'iso') & (metrics_df['category'] == cat)][metric_name].dropna()
        if len(ctrl) > 0 and len(iso) > 0:
            st, pv = stats.mannwhitneyu(ctrl, iso, alternative='two-sided')
            eff = (iso.mean() - ctrl.mean()) / abs(ctrl.mean()) * 100 if ctrl.mean() != 0 else np.nan
            sig = '***' if pv < 0.001 else '**' if pv < 0.01 else '*' if pv < 0.05 else 'ns'
            results.append({
                'metric': metric_label, 'category': cat,
                'n_Basal': len(ctrl), 'n_BAR': len(iso),
                'mean_Basal': ctrl.mean(), 'mean_BAR': iso.mean(),
                'effect_pct': eff, 'p_value': pv, 'sig': sig
            })
            print(f"  {cat:<16} Basal(n={len(ctrl)}) BAR(n={len(iso)})  p={pv:.6f} {sig}")

    rdf = pd.DataFrame(results)
    all_planC[metric_name] = rdf

planC_all = pd.concat(all_planC.values(), ignore_index=True)
planC_all.to_csv(os.path.join(FIGURES_DIR, f"spatial_planC_{TAG}.csv"), index=False)


# ============================================================
# STEP 7: FIGURES
# ============================================================
print("\n" + "=" * 80)
print("Generating figures...")
print("=" * 80)

control_color = '#ff7f0e'
iso_color = '#1f77b4'

for metric_name, metric_label, unit in [
    ('mean_nnd', 'Within-Cluster NND', 'nm'),
    ('clark_evans_R', 'Clark-Evans Ratio (R)', ''),
    ('ripleys_L_at_nnd', "Ripley's L(r)-r at NND scale", 'nm')]:

    # Cell-level aggregation for plotting
    cell_level = (metrics_df
        .dropna(subset=[metric_name])
        .groupby(['group', 'cell_id', 'category'])
        .agg(mean_val=(metric_name, 'mean'), n_clusters=(metric_name, 'count'))
        .reset_index()
    )
    cell_level = cell_level[cell_level['n_clusters'] >= 3]

    fig, (ax1, ax2) = plt.subplots(1, 2, figsize=(15, 6))

    # Box plots
    for i, cat in enumerate(category_order):
        cd = cell_level[cell_level['category'] == cat]
        bd = cd[cd['group'] == 'control']['mean_val'].values
        id_ = cd[cd['group'] == 'iso']['mean_val'].values
        if len(bd) > 0:
            ax1.boxplot([bd], positions=[i * 2], widths=0.6, patch_artist=True, showfliers=False,
                        medianprops=dict(color='black', linewidth=1.5),
                        boxprops=dict(edgecolor='black', facecolor=control_color))
            ax1.scatter([i * 2] * len(bd), bd, color='black', s=20, zorder=3, alpha=0.7)
        if len(id_) > 0:
            ax1.boxplot([id_], positions=[i * 2 + 0.8], widths=0.6, patch_artist=True, showfliers=False,
                        medianprops=dict(color='black', linewidth=1.5),
                        boxprops=dict(edgecolor='black', facecolor=iso_color))
            ax1.scatter([i * 2 + 0.8] * len(id_), id_, color='black', s=20, zorder=3, alpha=0.7)

    if metric_name == 'clark_evans_R':
        ax1.axhline(y=1.0, color='red', linestyle='--', alpha=0.5, linewidth=1, label='CSR (R=1)')
    elif metric_name == 'ripleys_L_at_nnd':
        ax1.axhline(y=0.0, color='red', linestyle='--', alpha=0.5, linewidth=1, label='CSR (L=0)')

    ax1.set_xlabel('Cluster Size Category', fontsize=12)
    ylabel = f'{metric_label} ({unit})' if unit else metric_label
    ax1.set_ylabel(f'Cell-Level Mean {ylabel}', fontsize=12)
    ax1.set_title(f'Plan A: {metric_label}', fontsize=14)
    ax1.set_xticks([i * 2 + 0.4 for i in range(len(category_order))])
    ax1.set_xticklabels(category_order, rotation=45, ha='right')
    ax1.legend(handles=[Patch(facecolor=control_color, edgecolor='black', label='Basal'),
                         Patch(facecolor=iso_color, edgecolor='black', label='BAR')], loc='best')
    ax1.grid(True, alpha=0.3)

    # Effect size bar chart
    rdf = all_planA.get(metric_name, pd.DataFrame())
    if len(rdf) > 0:
        xp = np.arange(len(rdf))
        colors = ['steelblue' if p < 0.05 else 'gray' for p in rdf['p_value']]
        ax2.bar(xp, rdf['effect_pct'], color=colors, alpha=0.7)
        for i_b, (es, s) in enumerate(zip(rdf['effect_pct'], rdf['sig'])):
            if s != 'ns':
                ax2.text(i_b, es + (1 if es > 0 else -1), s, ha='center',
                         va='bottom' if es > 0 else 'top', fontsize=12, fontweight='bold')
        ax2.set_xlabel('Category', fontsize=12)
        ax2.set_ylabel('% Change (BAR vs Basal)', fontsize=12)
        ax2.set_title(f'Plan A: Effect Sizes ({metric_label})', fontsize=14)
        ax2.set_xticks(xp)
        ax2.set_xticklabels(rdf['category'], rotation=45, ha='right')
        ax2.axhline(y=0, color='black', linewidth=1)
        ax2.grid(True, alpha=0.3)

    plt.suptitle(f'{metric_label}: Cell-Level Nested Analysis (seed={RANDOM_SEED})', fontsize=16)
    plt.tight_layout()
    safe_name = metric_name.replace("'", "")
    plt.savefig(os.path.join(FIGURES_DIR, f"{safe_name}_planA_{TAG}.png"), dpi=300, bbox_inches="tight")
    plt.close()
    print(f"  Saved {safe_name}_planA_{TAG}.png")


# ============================================================
# STEP 8: SUMMARY COMPARISON TABLE
# ============================================================
print("\n" + "=" * 80)
print("SUMMARY: All metrics, all plans")
print("=" * 80)

print(f"\n{'Metric':<25} {'Category':<16} {'p_A (nested)':>14} {'p_B (LMM)':>14} {'p_C (simple)':>14}")
print("-" * 85)

for metric_name, metric_label in [('mean_nnd', 'Within-Cluster NND'),
                                    ('clark_evans_R', 'Clark-Evans R'),
                                    ('ripleys_L_at_nnd', "Ripley's L")]:
    for cat in category_order:
        pa_row = all_planA.get(metric_name, pd.DataFrame())
        pb_row = all_planB.get(metric_name, pd.DataFrame())
        pc_row = all_planC.get(metric_name, pd.DataFrame())

        pa = pa_row[pa_row['category'] == cat]['p_value'].values
        pb = pb_row[pb_row['category'] == cat]['LMM_p_value'].values
        pc = pc_row[pc_row['category'] == cat]['p_value'].values

        pa_str = f"{pa[0]:.6f}" if len(pa) else "N/A"
        pb_str = f"{pb[0]:.6f}" if len(pb) and np.isfinite(pb[0]) else "N/A"
        pc_str = f"{pc[0]:.6f}" if len(pc) else "N/A"

        # Add sig markers
        def add_sig(s):
            try:
                v = float(s)
                if v < 0.001: return s + " ***"
                elif v < 0.01: return s + " **"
                elif v < 0.05: return s + " *"
            except:
                pass
            return s

        print(f"  {metric_label:<23} {cat:<16} {add_sig(pa_str):>14} {add_sig(pb_str):>14} {add_sig(pc_str):>14}")


# ============================================================
# STEP 9: UPDATE README
# ============================================================
print("\n" + "=" * 80)
print("Updating README...")
print("=" * 80)

readme_path = os.path.join(FIGURES_DIR, "README_Statistical_Results.md")
with open(readme_path, 'r', encoding='utf-8') as f:
    existing = f.read()

lines = []
lines.append("\n\n## Internal Spatial Organization (Alternative to Hopkins)\n\n")
lines.append(f"**Generated:** {datetime.datetime.now().strftime('%Y-%m-%d %H:%M:%S')}\n\n")
lines.append("Three metrics tested, each with Plans A (cell-level), B (LMM), C (simple):\n\n")
lines.append("1. **Within-Cluster NND** — mean nearest-neighbor distance between RyRs inside each cluster\n")
lines.append("2. **Clark-Evans Ratio (R)** — R<1 regular, R=1 random, R>1 clustered\n")
lines.append("3. **Ripley's L(r)-r** — scale-dependent spatial structure; positive=clustering, zero=CSR, negative=regular\n\n")

lines.append("### Plan A Results (Cell-Level, RECOMMENDED)\n\n")
lines.append("| Metric | Category | n_Basal | n_BAR | Mean_Basal | Mean_BAR | Effect(%) | p-value | Sig |\n")
lines.append("|--------|----------|---------|-------|------------|----------|-----------|---------|-----|\n")
for _, r in planA_all.iterrows():
    lines.append(f"| {r['metric']} | {r['category']} | {r['n_cells_Basal']} | {r['n_cells_BAR']} | "
                 f"{r['mean_Basal']:.4f} | {r['mean_BAR']:.4f} | {r['effect_pct']:+.2f}% | "
                 f"{r['p_value']:.4f} | {r['sig']} |\n")
lines.append("\n")

lines.append("### Plan B Results (Linear Mixed Model)\n\n")
lines.append("| Metric | Category | n_clusters | n_cells | LMM_p | Sig |\n")
lines.append("|--------|----------|-----------|---------|-------|-----|\n")
for _, r in planB_all.iterrows():
    p_str = f"{r['LMM_p_value']:.4f}" if np.isfinite(r['LMM_p_value']) else "NaN"
    lines.append(f"| {r['metric']} | {r['category']} | {r['n_clusters']} | {r['n_cells']} | "
                 f"{p_str} | {r['sig']} |\n")
lines.append("\n")

lines.append("### Plan C Results (Simple Cluster-Level, pseudoreplication warning)\n\n")
lines.append("| Metric | Category | n_Basal | n_BAR | p-value | Sig |\n")
lines.append("|--------|----------|---------|-------|---------|-----|\n")
for _, r in planC_all.iterrows():
    lines.append(f"| {r['metric']} | {r['category']} | {r['n_Basal']} | {r['n_BAR']} | "
                 f"{r['p_value']:.6f} | {r['sig']} |\n")
lines.append("\n")

with open(readme_path, 'a', encoding='utf-8') as f:
    f.writelines(lines)

print(f"README updated: {readme_path}")
print("\n" + "=" * 80)
print("ALL SPATIAL ANALYSES COMPLETE")
print("=" * 80)
