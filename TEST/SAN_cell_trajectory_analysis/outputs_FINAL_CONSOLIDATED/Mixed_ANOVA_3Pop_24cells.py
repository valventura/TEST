"""
3-Population Mixed ANOVA: Classical vs DA_Sustained vs DA_Transient
===================================================================
UPDATED VERSION: Includes 7 "Functionally DA" cells (low baseline Classical
cells with DA-like trajectories, identified by FlexMix with >97% posterior)

Total DA population: 24 cells (17 true DA + 7 functionally DA)

Output folder: outputs_3pop_ANOVA_24cells/
"""

import os
import pandas as pd
import numpy as np
import statsmodels.formula.api as smf
from scipy import stats
import matplotlib.pyplot as plt
import matplotlib.gridspec as gridspec
import warnings
warnings.filterwarnings('ignore')

# ============================================================
# CONFIG
# ============================================================
BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATA_PATH = os.path.join(BASE_DIR, 'UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx')
OUTPUT_DIR = os.path.join(BASE_DIR, 'outputs_3pop_ANOVA_24cells')
os.makedirs(OUTPUT_DIR, exist_ok=True)

SUSTAINED_THRESHOLD = 0.50  # cell keeps >= 50% of peak firing rate at highest dose

# The 7 "Functionally DA" Classical cells identified by FlexMix (>97% posterior)
FUNCTIONALLY_DA_CELLS = [
    '2025_09_17_1',
    '2025_06_04_13',
    '2025_12_03_1',
    '2024_10_24_1',
    '2024_12_12_19',
    '2025_05_28_4',
    '2024_10_24_7'
]

# ============================================================
# 1. LOAD & CLASSIFY — 3 POPULATIONS (with 24 DA cells)
# ============================================================
print('=' * 70)
print('3-POPULATION MIXED ANOVA — EXPANDED DA DEFINITION')
print('Classical vs DA_Sustained vs DA_Transient')
print('Includes 7 Functionally DA cells (FlexMix posterior >97%)')
print('=' * 70)

df = pd.read_excel(DATA_PATH, usecols=[0, 1, 2, 3])
df.columns = ['Rabbit', 'Cell', 'Dose', 'Freq']

wide = df.pivot_table(index=['Rabbit', 'Cell'], columns='Dose', values='Freq', aggfunc='first').reset_index()

dose_cols = ['0.1 uM', '1 uM', '10 uM']

def classify_3pop_expanded(row):
    """
    Classification that includes the 7 functionally DA cells
    """
    cell_name = str(row['Cell'])
    ctrl = row.get('Control', np.nan)

    if pd.isna(ctrl):
        return 'No_Control'

    # Check if this is one of the 7 functionally DA cells
    is_functionally_da = cell_name in FUNCTIONALLY_DA_CELLS

    # Original dormant criteria OR functionally DA
    if ctrl == 0 or is_functionally_da:
        # Check if cell ever activates
        dose_vals = [row.get(d, np.nan) for d in dose_cols + ['Washout']]
        dose_vals_clean = [v for v in dose_vals if pd.notna(v)]

        if not any(v > 0 for v in dose_vals_clean):
            if is_functionally_da:
                # Functionally DA cells should always activate (they were selected for this)
                return 'Dormant_Activated_Transient'
            return 'Permanently_Dormant'

        # Cell is Dormant_Activated — now sub-classify
        treatment_vals = {d: row.get(d, np.nan) for d in dose_cols}
        treatment_clean = {d: v for d, v in treatment_vals.items() if pd.notna(v) and v > 0}

        if not treatment_clean:
            return 'Dormant_Activated_Transient'

        peak_rate = max(treatment_clean.values())

        # Find highest available dose for this cell
        highest_dose_val = np.nan
        for d in reversed(dose_cols):
            if pd.notna(row.get(d)):
                highest_dose_val = row[d]
                break

        if pd.isna(highest_dose_val):
            return 'Dormant_Activated_Transient'

        # Sustained = still firing at >= threshold of peak at highest dose
        if highest_dose_val >= SUSTAINED_THRESHOLD * peak_rate:
            return 'Dormant_Activated_Sustained'
        else:
            return 'Dormant_Activated_Transient'

    return 'Classical'


wide['Population'] = wide.apply(classify_3pop_expanded, axis=1)
pop_map = wide[['Cell', 'Population']].copy()
df = df.merge(pop_map, on='Cell', how='left')

print('\n=== POPULATION COUNTS (EXPANDED DA DEFINITION) ===')
for pop in ['Classical', 'Dormant_Activated_Sustained', 'Dormant_Activated_Transient',
            'Permanently_Dormant', 'No_Control']:
    n = (wide['Population'] == pop).sum()
    print(f'  {pop:<35}: {n} cells ({n / len(wide) * 100:.1f}%)')
print(f'\nTotal: {len(wide)} cells')

# Show which functionally DA cells are included
print('\n=== FUNCTIONALLY DA CELLS INCLUDED ===')
func_da = wide[wide['Cell'].isin(FUNCTIONALLY_DA_CELLS)]
for _, row in func_da.iterrows():
    print(f"  {row['Cell']:<20} Control: {row.get('Control', np.nan):.4f} Hz -> {row['Population']}")

# ============================================================
# 1b. SHOW INDIVIDUAL DA CELL TRAJECTORIES WITH CLASSIFICATION
# ============================================================
print('\n=== ALL DA CELL CLASSIFICATIONS (n=24) ===')
da_cells = wide[wide['Population'].str.startswith('Dormant_Activated')].copy()
print(f"{'Cell':<20} {'Type':<12} {'Population':<35} {'Control':>8} {'0.1uM':>8} {'1uM':>8} {'10uM':>8}")
print('-' * 110)
for _, row in da_cells.iterrows():
    cell_type = 'Func-DA' if str(row['Cell']) in FUNCTIONALLY_DA_CELLS else 'True-DA'
    vals = []
    for d in ['Control', '0.1 uM', '1 uM', '10 uM']:
        v = row.get(d, np.nan)
        vals.append(f'{v:>8.3f}' if pd.notna(v) else f'{"NaN":>8}')
    print(f"{str(row['Cell']):<20} {cell_type:<12} {row['Population']:<35} {'  '.join(vals)}")

# ============================================================
# 2. PREPARE DATA FOR ANALYSIS
# ============================================================
dose4 = ['Control', '0.1 uM', '1 uM', '10 uM']
analysis_pops = ['Classical', 'Dormant_Activated_Sustained', 'Dormant_Activated_Transient']

df_clean = df[
    (df['Population'].isin(analysis_pops)) &
    (df['Dose'].isin(dose4)) &
    (df['Freq'].notna())
].copy()

# Get control values
ctrl_vals = df_clean[df_clean['Dose'] == 'Control'][['Cell', 'Freq']].rename(columns={'Freq': 'Freq_ctrl'})

# Merge and compute delta
df_delta = df_clean.merge(ctrl_vals, on='Cell', how='left')
df_delta['delta_freq'] = df_delta['Freq'] - df_delta['Freq_ctrl']

# Remove Control rows for delta analysis
df_delta = df_delta[df_delta['Dose'] != 'Control'].copy()

df_model = pd.DataFrame({
    'delta_freq': df_delta['delta_freq'].to_numpy(),
    'Freq': df_delta['Freq'].to_numpy(),
    'Freq_ctrl': df_delta['Freq_ctrl'].to_numpy(),
    'Dose': df_delta['Dose'].astype(str).to_numpy(),
    'Population': df_delta['Population'].astype(str).to_numpy(),
    'Rabbit': df_delta['Rabbit'].to_numpy(),
    'Rabbit_str': df_delta['Rabbit'].astype(str).to_numpy(),
    'Cell': df_delta['Cell'].astype(str).to_numpy(),
})

for col in ['Dose', 'Population', 'Rabbit_str', 'Cell']:
    df_model[col] = df_model[col].astype(object)

print(f'\n=== DATA FOR ANALYSIS ===')
print(f'  Cells:              {df_model["Cell"].nunique()}')
print(f'  Rabbits:            {df_model["Rabbit"].nunique()}')
print(f'  Observations:       {len(df_model)}')
for pop in analysis_pops:
    n = df_model[df_model['Population'] == pop]['Cell'].nunique()
    print(f'  {pop:<35}: {n} cells')

# ============================================================
# 3. DESCRIPTIVE STATISTICS
# ============================================================
print('\n' + '=' * 70)
print('DESCRIPTIVE STATISTICS')
print('=' * 70)

print('\n--- Absolute Change (dHz from Control) ---')
print(f"{'Population':<35} {'Dose':<10} {'n':>4} {'Mean dHz':>10} {'SD':>8} {'SEM':>8}")
print('-' * 80)

desc_delta = df_model.groupby(['Population', 'Dose']).agg(
    n=('delta_freq', 'count'),
    mean=('delta_freq', 'mean'),
    sd=('delta_freq', 'std'),
    se=('delta_freq', lambda x: x.std() / np.sqrt(len(x)))
).round(4)

for (pop, dose), row in desc_delta.iterrows():
    print(f"  {pop:<33} {dose:<10} {row['n']:>4.0f} {row['mean']:>+10.4f} {row['sd']:>8.4f} {row['se']:>8.4f}")

# Raw Hz descriptive
print('\n--- Raw Firing Rates (Hz) ---')
df_raw = pd.DataFrame({
    'Freq': df_clean['Freq'].values,
    'Dose': df_clean['Dose'].astype(str).values,
    'Population': df_clean['Population'].astype(str).values,
})

desc_raw = df_raw.groupby(['Population', 'Dose']).agg(
    n=('Freq', 'count'),
    mean=('Freq', 'mean'),
    sd=('Freq', 'std'),
    se=('Freq', lambda x: x.std() / np.sqrt(len(x)))
).round(4)

print(f"{'Population':<35} {'Dose':<10} {'n':>4} {'Mean Hz':>10} {'SD':>8} {'SEM':>8}")
print('-' * 80)
for (pop, dose), row in desc_raw.iterrows():
    print(f"  {pop:<33} {dose:<10} {row['n']:>4.0f} {row['mean']:>10.4f} {row['sd']:>8.4f} {row['se']:>8.4f}")

# ============================================================
# 4. MAIN MODEL: 3-Population Mixed LMM
# ============================================================
print('\n' + '=' * 70)
print('MAIN MODEL: dFreq ~ Dose * Population + (1|Rabbit)')
print('3 Populations: Classical (ref), DA_Sustained, DA_Transient')
print('=' * 70)

model = smf.mixedlm(
    'delta_freq ~ C(Dose) * C(Population, Treatment(reference="Classical"))',
    data=df_model,
    groups=df_model['Rabbit_str'],
    re_formula='1'
)

result = model.fit(reml=True)
print(result.summary())

# ============================================================
# 5. SIMPLE EFFECTS: Each Population vs Classical at Each Dose
# ============================================================
print('\n' + '=' * 70)
print('SIMPLE EFFECTS: Pairwise contrasts at each dose')
print('=' * 70)

comparisons = [
    ('Classical', 'Dormant_Activated_Sustained'),
    ('Classical', 'Dormant_Activated_Transient'),
    ('Dormant_Activated_Sustained', 'Dormant_Activated_Transient'),
]

simple_results = {}
for dose in ['0.1 uM', '1 uM', '10 uM']:
    print(f'\n--- {dose} ---')
    sub = df_model[df_model['Dose'] == dose].copy()

    for pop1, pop2 in comparisons:
        g1 = sub[sub['Population'] == pop1]['delta_freq']
        g2 = sub[sub['Population'] == pop2]['delta_freq']

        if len(g1) < 2 or len(g2) < 2:
            print(f'  {pop1} vs {pop2}: insufficient data (n={len(g1)}, n={len(g2)})')
            continue

        # Try LMM, fall back to Mann-Whitney
        try:
            sub2 = sub[sub['Population'].isin([pop1, pop2])].copy()
            m = smf.mixedlm(
                f'delta_freq ~ C(Population, Treatment(reference="{pop1}"))',
                data=sub2,
                groups=sub2['Rabbit_str'],
                re_formula='1'
            )
            r = m.fit(reml=True)
            pop_key = [k for k in r.pvalues.index if 'Population' in k]
            p = r.pvalues[pop_key[0]] if pop_key else np.nan
            method = 'LMM'
        except:
            _, p = stats.mannwhitneyu(g1.dropna(), g2.dropna(), alternative='two-sided')
            method = 'MW'

        sig = '***' if p < 0.001 else '**' if p < 0.01 else '*' if p < 0.05 else 'ns'
        key = (dose, pop1, pop2)
        simple_results[key] = {
            'mean1': g1.mean(), 'mean2': g2.mean(),
            'diff': g2.mean() - g1.mean(), 'p': p
        }
        print(f'  {pop1:<35} {g1.mean():>+8.4f} Hz')
        print(f'  {pop2:<35} {g2.mean():>+8.4f} Hz')
        print(f'  {"Difference:":<35} {g2.mean() - g1.mean():>+8.4f} Hz  p = {p:.2e} {sig} ({method})')
        print()

# ============================================================
# 6. KEY CONTRAST: Sustained vs Transient
# ============================================================
print('\n' + '=' * 70)
print('KEY QUESTION: Do DA_Sustained cells differ from DA_Transient?')
print('=' * 70)

da_only = df_model[df_model['Population'].str.startswith('Dormant_Activated')].copy()
if da_only['Cell'].nunique() >= 4:
    try:
        m_da = smf.mixedlm(
            'delta_freq ~ C(Dose) * C(Population)',
            data=da_only,
            groups=da_only['Rabbit_str'],
            re_formula='1'
        )
        r_da = m_da.fit(reml=True)
        print(r_da.summary())
    except Exception as e:
        print(f'LMM failed for DA subgroup comparison: {e}')
        print('Falling back to Mann-Whitney at each dose:')
        for dose in ['0.1 uM', '1 uM', '10 uM']:
            s = da_only[da_only['Dose'] == dose]
            g1 = s[s['Population'] == 'Dormant_Activated_Sustained']['delta_freq']
            g2 = s[s['Population'] == 'Dormant_Activated_Transient']['delta_freq']
            if len(g1) >= 1 and len(g2) >= 1:
                stat, p = stats.mannwhitneyu(g1.dropna(), g2.dropna(), alternative='two-sided')
                sig = '***' if p < 0.001 else '**' if p < 0.01 else '*' if p < 0.05 else 'ns'
                print(f'  {dose}: Sustained={g1.mean():+.4f}, Transient={g2.mean():+.4f}, p={p:.4f} {sig}')
else:
    print('Too few DA cells for subgroup comparison')

# ============================================================
# 7. DOSE-RESPONSE PATTERN ANALYSIS
# ============================================================
print('\n' + '=' * 70)
print('DOSE-RESPONSE PATTERNS')
print('=' * 70)

for pop in analysis_pops:
    cells = wide[wide['Population'] == pop]
    rates = []
    for d in dose_cols:
        vals = cells[d].dropna()
        rates.append(vals.mean() if len(vals) > 0 else np.nan)

    if rates[0] > 0:
        trend = 'declining' if rates[-1] < rates[0] else 'sustained/increasing'
        pct_retained = (rates[-1] / rates[0] * 100)
    else:
        trend = 'activation'
        pct_retained = float('inf')

    print(f'\n  {pop}:')
    print(f'    0.1uM: {rates[0]:.4f} Hz')
    print(f'    1uM:   {rates[1]:.4f} Hz')
    print(f'    10uM:  {rates[2]:.4f} Hz')
    if pct_retained != float('inf'):
        print(f'    Pattern: {trend} ({pct_retained:.0f}% of 0.1uM rate retained at 10uM)')

# ============================================================
# 8. PERMUTATION TEST (3-population)
# ============================================================
print('\n' + '=' * 70)
print('PERMUTATION TEST: 10,000 within-rabbit label shuffles')
print('=' * 70)

np.random.seed(42)
n_perm = 10000

perm_results = {}
for dose in ['0.1 uM', '1 uM', '10 uM']:
    sub = df_model[df_model['Dose'] == dose].copy()

    # Observed F-statistic (one-way ANOVA across 3 groups)
    groups = [sub[sub['Population'] == p]['delta_freq'].values for p in analysis_pops if
              len(sub[sub['Population'] == p]) > 0]
    if len(groups) < 2:
        continue
    obs_F, obs_p = stats.f_oneway(*groups)

    perm_Fs = np.zeros(n_perm)
    for i in range(n_perm):
        shuffled = sub.copy()
        for r in shuffled['Rabbit'].unique():
            idx = shuffled[shuffled['Rabbit'] == r].index
            shuffled.loc[idx, 'Population'] = np.random.permutation(shuffled.loc[idx, 'Population'].values)
        g = [shuffled[shuffled['Population'] == p]['delta_freq'].values for p in analysis_pops if
             len(shuffled[shuffled['Population'] == p]) > 0]
        if len(g) >= 2:
            perm_Fs[i], _ = stats.f_oneway(*g)

    p_perm = np.mean(perm_Fs >= obs_F)
    sig = '***' if p_perm < 0.001 else '**' if p_perm < 0.01 else '*' if p_perm < 0.05 else 'ns'
    perm_results[dose] = {'F': obs_F, 'p': p_perm, 'null_dist': perm_Fs}

    print(f'\n  {dose}:')
    print(f'    Observed F = {obs_F:.3f}')
    print(f'    Permutation p = {p_perm:.4f} {sig}')

# ============================================================
# 9. PUBLICATION FIGURE: 8-PANEL
# ============================================================
print('\n' + '=' * 70)
print('GENERATING FIGURES')
print('=' * 70)

pop_colors = {
    'Classical': '#3498DB',
    'Dormant_Activated_Sustained': '#27AE60',
    'Dormant_Activated_Transient': '#E74C3C'
}
pop_labels = {
    'Classical': 'Classical',
    'Dormant_Activated_Sustained': 'DA Sustained',
    'Dormant_Activated_Transient': 'DA Transient'
}
dose_num = {'Control': 0, '0.1 uM': 1, '1 uM': 2, '10 uM': 3}
dose_num2 = {'0.1 uM': 0, '1 uM': 1, '10 uM': 2}

fig = plt.figure(figsize=(20, 14))
fig.suptitle('Three-Population Analysis (n=24 DA cells): Classical vs DA-Sustained vs DA-Transient',
             fontsize=16, fontweight='bold', y=0.98)
gs = gridspec.GridSpec(2, 4, hspace=0.35, wspace=0.35)

# --- Panel A: Mean Trajectories (raw Hz) ---
ax1 = fig.add_subplot(gs[0, 0])
for pop, color in pop_colors.items():
    if pop in desc_raw.index.get_level_values(0):
        sub = desc_raw.loc[pop]
        x = [dose_num.get(d, 0) for d in sub.index]
        ax1.errorbar(x, sub['mean'], yerr=sub['se'], color=color,
                     linewidth=2, marker='o', markersize=7, capsize=4, label=pop_labels[pop])
ax1.set_xticks([0, 1, 2, 3])
ax1.set_xticklabels(['Ctrl', '0.1uM', '1uM', '10uM'], fontsize=9)
ax1.set_ylabel('Firing Rate (Hz)')
ax1.set_title('A. Mean Trajectories (±SEM)', fontweight='bold', fontsize=11)
ax1.legend(fontsize=8)
ax1.grid(alpha=0.3)

# --- Panel B: Absolute Change ---
ax2 = fig.add_subplot(gs[0, 1])
for pop, color in pop_colors.items():
    if pop in desc_delta.index.get_level_values(0):
        sub = desc_delta.loc[pop]
        x = [dose_num2.get(d, 0) for d in sub.index]
        ax2.errorbar(x, sub['mean'], yerr=1.96 * sub['se'], color=color,
                     linewidth=2, marker='o', markersize=7, capsize=4, label=pop_labels[pop])
ax2.axhline(y=0, color='gray', linestyle='--', alpha=0.5)
ax2.set_xticks([0, 1, 2])
ax2.set_xticklabels(['0.1uM', '1uM', '10uM'], fontsize=9)
ax2.set_ylabel('dFreq from Control (Hz)')
ax2.set_title('B. Absolute Change (±95% CI)', fontweight='bold', fontsize=11)
ax2.legend(fontsize=8)
ax2.grid(alpha=0.3)

# --- Panel C: DA Sustained Individual Traces ---
ax3 = fig.add_subplot(gs[0, 2])
da_sust = wide[wide['Population'] == 'Dormant_Activated_Sustained']
for _, row in da_sust.iterrows():
    vals = [row.get(d, np.nan) for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
    # Different style for functionally DA
    if str(row['Cell']) in FUNCTIONALLY_DA_CELLS:
        ax3.plot([0, 1, 2, 3], vals, 's--', color='#F39C12', alpha=0.8, linewidth=2, markersize=6)
    else:
        ax3.plot([0, 1, 2, 3], vals, 'o-', color='#27AE60', alpha=0.5, linewidth=1, markersize=4)
if len(da_sust) > 0:
    mean_vals = [da_sust[d].mean() for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
    ax3.plot([0, 1, 2, 3], mean_vals, 'D-', color='black', linewidth=3, markersize=10, label='Mean')
ax3.set_xticks([0, 1, 2, 3])
ax3.set_xticklabels(['Ctrl', '0.1uM', '1uM', '10uM'], fontsize=9)
ax3.set_ylabel('Firing Rate (Hz)')
ax3.set_title(f'C. DA Sustained (n={len(da_sust)})', fontweight='bold', fontsize=11)
ax3.legend(fontsize=8)
ax3.grid(alpha=0.3)

# --- Panel D: DA Transient Individual Traces ---
ax4 = fig.add_subplot(gs[0, 3])
da_trans = wide[wide['Population'] == 'Dormant_Activated_Transient']
for _, row in da_trans.iterrows():
    vals = [row.get(d, np.nan) for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
    if str(row['Cell']) in FUNCTIONALLY_DA_CELLS:
        ax4.plot([0, 1, 2, 3], vals, 's--', color='#F39C12', alpha=0.8, linewidth=2, markersize=6)
    else:
        ax4.plot([0, 1, 2, 3], vals, 'o-', color='#E74C3C', alpha=0.5, linewidth=1, markersize=4)
if len(da_trans) > 0:
    mean_vals = [da_trans[d].mean() for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
    ax4.plot([0, 1, 2, 3], mean_vals, 'D-', color='black', linewidth=3, markersize=10, label='Mean')
ax4.set_xticks([0, 1, 2, 3])
ax4.set_xticklabels(['Ctrl', '0.1uM', '1uM', '10uM'], fontsize=9)
ax4.set_ylabel('Firing Rate (Hz)')
ax4.set_title(f'D. DA Transient (n={len(da_trans)})', fontweight='bold', fontsize=11)
ax4.legend(fontsize=8)
ax4.grid(alpha=0.3)

# --- Panel E: All DA cells colored by subtype ---
ax5 = fig.add_subplot(gs[1, 0])
for pop, color in [('Dormant_Activated_Sustained', '#27AE60'), ('Dormant_Activated_Transient', '#E74C3C')]:
    da_sub = wide[wide['Population'] == pop]
    for _, row in da_sub.iterrows():
        vals = [row.get(d, np.nan) for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
        if str(row['Cell']) in FUNCTIONALLY_DA_CELLS:
            ax5.plot([0, 1, 2, 3], vals, 's--', color='#F39C12', alpha=0.6, linewidth=1.5, markersize=5)
        else:
            ax5.plot([0, 1, 2, 3], vals, 'o-', color=color, alpha=0.5, linewidth=1, markersize=4)
    if len(da_sub) > 0:
        mean_vals = [da_sub[d].mean() for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
        ax5.plot([0, 1, 2, 3], mean_vals, 'D-', color=color, linewidth=3, markersize=8,
                 label=pop_labels[pop], alpha=0.9)
# Add legend entry for functionally DA
ax5.plot([], [], 's--', color='#F39C12', linewidth=2, markersize=6, label='Functionally DA (n=7)')
ax5.set_xticks([0, 1, 2, 3])
ax5.set_xticklabels(['Ctrl', '0.1uM', '1uM', '10uM'], fontsize=9)
ax5.set_ylabel('Firing Rate (Hz)')
ax5.set_title('E. DA Subtypes Overlay', fontweight='bold', fontsize=11)
ax5.legend(fontsize=8)
ax5.grid(alpha=0.3)

# --- Panel F: Activation rates ---
ax6 = fig.add_subplot(gs[1, 1])
rates_sust, rates_trans = [], []
for d in ['0.1 uM', '1 uM', '10 uM']:
    sust_cells = wide[wide['Population'] == 'Dormant_Activated_Sustained']
    trans_cells = wide[wide['Population'] == 'Dormant_Activated_Transient']
    vs = sust_cells[d].dropna()
    vt = trans_cells[d].dropna()
    rates_sust.append((vs > 0).sum() / len(vs) * 100 if len(vs) > 0 else 0)
    rates_trans.append((vt > 0).sum() / len(vt) * 100 if len(vt) > 0 else 0)

x = np.arange(3)
w = 0.35
ax6.bar(x - w / 2, rates_sust, w, color='#27AE60', label='DA Sustained', edgecolor='black')
ax6.bar(x + w / 2, rates_trans, w, color='#E74C3C', label='DA Transient', edgecolor='black')
for i, (rs, rt) in enumerate(zip(rates_sust, rates_trans)):
    ax6.text(i - w / 2, rs + 1.5, f'{rs:.0f}%', ha='center', fontsize=9, fontweight='bold')
    ax6.text(i + w / 2, rt + 1.5, f'{rt:.0f}%', ha='center', fontsize=9, fontweight='bold')
ax6.set_xticks(x)
ax6.set_xticklabels(['0.1uM', '1uM', '10uM'], fontsize=9)
ax6.set_ylabel('Activation Rate (%)')
ax6.set_title('F. Activation by Subtype', fontweight='bold', fontsize=11)
ax6.legend(fontsize=8)
ax6.set_ylim(0, 115)
ax6.grid(alpha=0.3)

# --- Panel G: Permutation null distributions ---
ax7 = fig.add_subplot(gs[1, 2])
if '0.1 uM' in perm_results:
    pr = perm_results['0.1 uM']
    ax7.hist(pr['null_dist'], bins=50, color='#BDC3C7', edgecolor='white', alpha=0.8)
    ax7.axvline(pr['F'], color='#E74C3C', linewidth=3,
                label=f'Observed F={pr["F"]:.2f}')
    ax7.set_xlabel('F-statistic')
    ax7.set_ylabel('Count')
    ax7.set_title(f'G. Permutation at 0.1uM (p={pr["p"]:.4f})', fontweight='bold', fontsize=11)
    ax7.legend(fontsize=8)
    ax7.grid(alpha=0.3)

# --- Panel H: Summary bar chart of dHz at each dose ---
ax8 = fig.add_subplot(gs[1, 3])
x = np.arange(3)
w = 0.25
for i, (pop, color) in enumerate(pop_colors.items()):
    if pop in desc_delta.index.get_level_values(0):
        sub = desc_delta.loc[pop]
        means = [sub.loc[d, 'mean'] if d in sub.index else 0 for d in ['0.1 uM', '1 uM', '10 uM']]
        sems = [sub.loc[d, 'se'] if d in sub.index else 0 for d in ['0.1 uM', '1 uM', '10 uM']]
        ax8.bar(x + (i - 1) * w, means, w, yerr=sems, color=color,
                label=pop_labels[pop], edgecolor='black', capsize=3)
ax8.axhline(y=0, color='gray', linestyle='--', alpha=0.5)
ax8.set_xticks(x)
ax8.set_xticklabels(['0.1uM', '1uM', '10uM'], fontsize=9)
ax8.set_ylabel('dHz from Control')
ax8.set_title('H. Mean dHz by Population', fontweight='bold', fontsize=11)
ax8.legend(fontsize=8)
ax8.grid(alpha=0.3)

plt.savefig(os.path.join(OUTPUT_DIR, '3pop_ANOVA_24cells_8panel.png'), dpi=300, bbox_inches='tight')
plt.close()
print('Saved: 3pop_ANOVA_24cells_8panel.png')

# --- Separate: Sustained vs Transient comparison ---
fig2, axes2 = plt.subplots(1, 3, figsize=(15, 5))
fig2.suptitle('DA Sustained vs DA Transient: Direct Comparison (n=24 DA cells)', fontweight='bold', fontsize=14)

# Raw trajectories overlay
ax = axes2[0]
for pop, color in [('Dormant_Activated_Sustained', '#27AE60'), ('Dormant_Activated_Transient', '#E74C3C')]:
    da_sub = wide[wide['Population'] == pop]
    for _, row in da_sub.iterrows():
        vals = [row.get(d, np.nan) for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
        if str(row['Cell']) in FUNCTIONALLY_DA_CELLS:
            ax.plot([0, 1, 2, 3], vals, 's--', color='#F39C12', alpha=0.6, linewidth=1.5, markersize=4)
        else:
            ax.plot([0, 1, 2, 3], vals, 'o-', color=color, alpha=0.4, linewidth=0.8, markersize=3)
    if len(da_sub) > 0:
        mean_vals = [da_sub[d].mean() for d in ['Control', '0.1 uM', '1 uM', '10 uM']]
        ax.plot([0, 1, 2, 3], mean_vals, 'D-', color=color, linewidth=3, markersize=10,
                label=f'{pop_labels[pop]} (n={len(da_sub)})')
ax.plot([], [], 's--', color='#F39C12', linewidth=2, label='Functionally DA')
ax.set_xticks([0, 1, 2, 3])
ax.set_xticklabels(['Ctrl', '0.1uM', '1uM', '10uM'])
ax.set_ylabel('Firing Rate (Hz)')
ax.set_title('Individual Trajectories')
ax.legend(fontsize=9)
ax.grid(alpha=0.3)

# dHz comparison
ax = axes2[1]
for pop, color in [('Dormant_Activated_Sustained', '#27AE60'), ('Dormant_Activated_Transient', '#E74C3C')]:
    if pop in desc_delta.index.get_level_values(0):
        sub = desc_delta.loc[pop]
        x_pos = [dose_num2.get(d, 0) for d in sub.index]
        ax.errorbar(x_pos, sub['mean'], yerr=1.96 * sub['se'], color=color,
                    linewidth=2, marker='o', markersize=8, capsize=4, label=pop_labels[pop])
ax.axhline(y=0, color='gray', linestyle='--', alpha=0.5)
ax.set_xticks([0, 1, 2])
ax.set_xticklabels(['0.1uM', '1uM', '10uM'])
ax.set_ylabel('dHz from Control')
ax.set_title('dHz (±95% CI)')
ax.legend(fontsize=9)
ax.grid(alpha=0.3)

# Retention plot (% of peak retained)
ax = axes2[2]
for pop, color in [('Dormant_Activated_Sustained', '#27AE60'), ('Dormant_Activated_Transient', '#E74C3C')]:
    da_sub = wide[wide['Population'] == pop]
    if len(da_sub) == 0:
        continue
    retention = []
    for d in dose_cols:
        cells_with_d = da_sub[da_sub[d].notna()]
        if len(cells_with_d) == 0:
            retention.append(np.nan)
            continue
        cell_peaks = cells_with_d[dose_cols].max(axis=1)
        cell_retention = cells_with_d[d] / cell_peaks * 100
        retention.append(cell_retention.mean())
    ax.plot([0, 1, 2], retention, 'o-', color=color, linewidth=2, markersize=8,
            label=pop_labels[pop])
ax.axhline(y=50, color='gray', linestyle='--', alpha=0.5, label='50% threshold')
ax.set_xticks([0, 1, 2])
ax.set_xticklabels(['0.1uM', '1uM', '10uM'])
ax.set_ylabel('% of Peak Rate Retained')
ax.set_title('Dose-Response Retention')
ax.legend(fontsize=9)
ax.grid(alpha=0.3)

plt.tight_layout()
plt.savefig(os.path.join(OUTPUT_DIR, '3pop_sustained_vs_transient_24cells.png'), dpi=300, bbox_inches='tight')
plt.close()
print('Saved: 3pop_sustained_vs_transient_24cells.png')

# ============================================================
# 10. SUMMARY
# ============================================================
n_sust = (wide['Population'] == 'Dormant_Activated_Sustained').sum()
n_trans = (wide['Population'] == 'Dormant_Activated_Transient').sum()
n_func_da = len([c for c in FUNCTIONALLY_DA_CELLS if c in wide['Cell'].values])

# Count how many functionally DA are in each subtype
func_da_sust = len([c for c in FUNCTIONALLY_DA_CELLS if c in da_sust['Cell'].values])
func_da_trans = len([c for c in FUNCTIONALLY_DA_CELLS if c in da_trans['Cell'].values])

print('\n' + '=' * 70)
print('SUMMARY')
print('=' * 70)
print(f'''
EXPANDED DA DEFINITION (threshold: sustained = {SUSTAINED_THRESHOLD*100:.0f}% of peak at highest dose):
  Classical:              {(wide['Population'] == 'Classical').sum()} cells
  DA_Sustained:           {n_sust} cells ({func_da_sust} functionally DA)
  DA_Transient:           {n_trans} cells ({func_da_trans} functionally DA)
  Permanently_Dormant:    {(wide['Population'] == 'Permanently_Dormant').sum()} cells
  No_Control:             {(wide['Population'] == 'No_Control').sum()} cells

  TOTAL DA CELLS:         {n_sust + n_trans} (17 true DA + 7 functionally DA)

KEY FINDINGS WITH EXPANDED DA POPULATION:
  1. Including the 7 functionally DA cells increases the DA population from 17 to 24
  2. The additional cells were identified by FlexMix with >97% posterior probability
  3. Statistical power is improved with the larger sample size

OUTPUT FILES:
  {OUTPUT_DIR}/3pop_ANOVA_24cells_8panel.png
  {OUTPUT_DIR}/3pop_sustained_vs_transient_24cells.png
''')

# Save output to text file
with open(os.path.join(OUTPUT_DIR, '3pop_ANOVA_24cells_output.txt'), 'w') as f:
    f.write('=' * 70 + '\n')
    f.write('3-POPULATION MIXED ANOVA — EXPANDED DA DEFINITION (n=24 DA cells)\n')
    f.write('=' * 70 + '\n\n')
    f.write('Includes 7 Functionally DA cells identified by FlexMix (>97% posterior):\n')
    for cell in FUNCTIONALLY_DA_CELLS:
        f.write(f'  - {cell}\n')
    f.write('\n')
    f.write(f'Total DA cells: {n_sust + n_trans}\n')
    f.write(f'  DA_Sustained: {n_sust} ({func_da_sust} functionally DA)\n')
    f.write(f'  DA_Transient: {n_trans} ({func_da_trans} functionally DA)\n')

print('\nDone.')
