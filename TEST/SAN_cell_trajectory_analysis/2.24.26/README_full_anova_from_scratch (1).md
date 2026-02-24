# Mixed ANOVA Analysis: From Raw Data

## Overview

Build a single Jupyter notebook that starts from raw Excel data and runs the complete statistical analysis. Self-contained — no intermediate files needed except raw data and FlexMix/GMM label files.

## Input Files

1. `UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx` — raw long-format data (Rabbit, Cell, Dose, Freq)
2. `FlexMix_k3_Cell_Assignments_UPDATED.csv` — FlexMix population labels (Cell, Population, Control_Freq, DA_Category)
3. `DA_cells_GMM_labeled.xlsx` — GMM subtype labels (Cell, Old_Subtype, GMM_Subtype, GMM_Posterior, Retention_Ratio)

## Output Directory

Save all outputs to: `outputs_anova/`

## Python Packages

```python
import pandas as pd
import numpy as np
from scipy import stats
import statsmodels.formula.api as smf
import matplotlib.pyplot as plt
import seaborn as sns
from itertools import combinations
```

Install if needed: `pip install statsmodels seaborn openpyxl`

---

## Notebook Structure (9 Sections)

---

### Section 1: Setup and Imports

Standard imports, plot settings (dpi=150, spines off), create output directory, `np.random.seed(42)`.

---

### Section 2: Load and Merge All Data

```python
# Load raw data
raw = pd.read_excel('UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx', usecols=[0,1,2,3])
raw.columns = ['Rabbit', 'Cell', 'Dose', 'Freq']

# Load FlexMix population assignments
assignments = pd.read_csv('FlexMix_k3_Cell_Assignments_UPDATED.csv')

# Load GMM DA subtype labels
gmm_labels = pd.read_excel('DA_cells_GMM_labeled.xlsx')

# Merge
df = raw.merge(assignments[['Cell', 'Population', 'Control_Freq', 'DA_Category']], on='Cell', how='inner')
df = df.merge(gmm_labels[['Cell', 'GMM_Subtype']], on='Cell', how='left')

# Filter to treatment doses, drop missing
df = df[df['Dose'].isin(['0.1 uM', '1 uM', '10 uM'])].copy()
df = df.dropna(subset=['Freq'])

# Compute response
df['Delta_Freq'] = df['Freq'] - df['Control_Freq']

# Set types
df['Rabbit'] = df['Rabbit'].astype(str)
df['Population'] = pd.Categorical(df['Population'])
df['Dose'] = pd.Categorical(df['Dose'], categories=['0.1 uM', '1 uM', '10 uM'], ordered=True)
```

Print dataset summary: observations, unique cells, unique rabbits, cells per population, observations per dose.

---

### Section 3: Exclusion Tracking

Cell-by-cell accounting. Every cell from raw data traced to its fate. Assert nothing unaccounted for.

```
Total raw:              437
Dropped (all NaN):        2
No_Control:              22
Permanently Dormant:      7
Total excluded:          31
DA cells:                24
Classical cells:        382
Total analyzed:         406
Sum check:              437 ✓
```

---

### Section 4: Descriptive Statistics

For each Population × Dose combination: N, Mean, SD, SEM, Median.

Two tables:
1. 3-population (DA, Classical_1, Classical_2) × 3 doses
2. DA subtypes (Returns_to_Dormant, Maintains_Activity) × 3 doses

---

### Section 5: Assumption Check

One cell. Run Shapiro-Wilk on LMM residuals. Note the result justifies ART ANOVA.

```python
lmm = smf.mixedlm("Delta_Freq ~ C(Dose) * C(Population)", data=df_anova, groups=df_anova["Rabbit"])
lmm_result = lmm.fit(reml=True)
sw_stat, sw_p = stats.shapiro(lmm_result.resid)
print(f"Shapiro-Wilk: W={sw_stat:.4f}, p={sw_p:.4f}")
print(f"Normality violated: {'YES → using ART ANOVA' if sw_p < 0.05 else 'NO'}")
```

---

### Section 6: ART Mixed ANOVA — 3 Populations (Primary Analysis)

**Aligned Rank Transform procedure:**

For a two-factor design (Dose × Population), to test each effect:
- Strip out all effects EXCEPT the one being tested (alignment)
- Rank the aligned residuals
- Fit the mixed model on ranks with (1|Rabbit)

```python
def art_align(data, response, factors, test_factor):
    """
    Aligned Rank Transform for one effect.
    
    Parameters:
    - data: DataFrame
    - response: str, response column
    - factors: list of str, all factor columns
    - test_factor: str or list — what we're testing
    
    Returns: DataFrame with 'aligned' and 'ranked' columns
    """
    df_art = data.copy()
    
    if isinstance(test_factor, str):
        test_factor = [test_factor]
    
    grand_mean = df_art[response].mean()
    
    # Marginal means for each factor
    effects = {}
    for f in factors:
        marginal = df_art.groupby(f)[response].mean()
        effects[f] = df_art[f].map(marginal) - grand_mean
    
    # Interaction effect
    if len(factors) == 2:
        cell_means = df_art.groupby(factors)[response].mean()
        df_art['_cell_mean'] = df_art.set_index(factors).index.map(cell_means)
        effects['interaction'] = (
            df_art['_cell_mean'] - effects[factors[0]] - effects[factors[1]] - grand_mean
        )
        df_art.drop('_cell_mean', axis=1, inplace=True)
    
    # Alignment: strip everything except what we're testing
    aligned = df_art[response].copy()
    for f in factors:
        if f not in test_factor:
            aligned = aligned - effects[f]
    
    if len(factors) == 2 and sorted(test_factor) != sorted(factors):
        aligned = aligned - effects['interaction']
    
    df_art['aligned'] = aligned
    df_art['ranked'] = stats.rankdata(aligned)
    
    return df_art


def art_test(data, response, factors, group_var, test_factor):
    """Run ART for one effect, return mixed model result."""
    df_art = art_align(data, response, factors, test_factor)
    
    if isinstance(test_factor, str):
        formula = f"ranked ~ C({test_factor})"
        test_name = test_factor
    else:
        formula = f"ranked ~ C({test_factor[0]}) * C({test_factor[1]})"
        test_name = ' × '.join(test_factor)
    
    model = smf.mixedlm(formula, data=df_art, groups=df_art[group_var])
    result = model.fit(reml=True)
    return result, test_name
```

Run all three tests:
```python
factors = ['Dose', 'Population']

# Population main effect
result_pop, _ = art_test(df_anova, 'Delta_Freq', factors, 'Rabbit', 'Population')

# Dose main effect
result_dose, _ = art_test(df_anova, 'Delta_Freq', factors, 'Rabbit', 'Dose')

# Dose × Population interaction (KEY RESULT)
result_int, _ = art_test(df_anova, 'Delta_Freq', factors, 'Rabbit', ['Dose', 'Population'])
```

Print summary table and full model outputs. Save as `ART_ANOVA_3pop_results.csv`.

---

### Section 7: Simple Effects (Post-Hoc)

Pairwise comparisons at each dose after confirming significant interaction.

```python
populations = ['DA', 'Classical_1', 'Classical_2']
pairs = list(combinations(populations, 2))
n_tests = len(pairs) * 3  # 9 total

simple_results = []
for dose in ['0.1 uM', '1 uM', '10 uM']:
    dose_data = df_anova[df_anova['Dose'] == dose]
    for pop1, pop2 in pairs:
        g1 = dose_data[dose_data['Population'] == pop1]['Delta_Freq']
        g2 = dose_data[dose_data['Population'] == pop2]['Delta_Freq']
        
        diff = g1.mean() - g2.mean()
        u_stat, p_mw = stats.mannwhitneyu(g1, g2, alternative='two-sided')
        p_adj = min(p_mw * n_tests, 1.0)
        
        # Effect sizes
        n1, n2 = len(g1), len(g2)
        rank_biserial = 1 - (2 * u_stat) / (n1 * n2)
        pooled_sd = np.sqrt((g1.std()**2 + g2.std()**2) / 2)
        cohens_d = diff / pooled_sd if pooled_sd > 0 else 0
        
        simple_results.append({
            'Dose': dose, 'Comparison': f'{pop1} vs {pop2}',
            'Diff_Hz': diff, 'Cohens_d': cohens_d,
            'Rank_Biserial': rank_biserial,
            'U': u_stat, 'p': p_mw, 'p_adj': p_adj,
            'Sig': '***' if p_adj<0.001 else '**' if p_adj<0.01 else '*' if p_adj<0.05 else 'ns'
        })
```

Save as `simple_effects_3pop.csv`.

---

### Section 8: DA Subtype Analysis

Subset to 24 DA cells. Same pipeline:

```python
da_df = df_anova[df_anova['Population'] == 'DA'].copy()
da_df = da_df.merge(gmm_labels[['Cell', 'GMM_Subtype']], on='Cell', how='left')
da_df = da_df.dropna(subset=['GMM_Subtype'])
```

**Model:** `Delta_Freq ~ Dose × GMM_Subtype + (1|Rabbit)`

Run:
1. ART ANOVA (3 effects)
2. Simple effects at each dose (Returns_to_Dormant vs Maintains_Activity)

**Caveat:** Only 24 cells (10 vs 14). Report effect sizes alongside p-values. If Rabbit random effect variance is near zero, note this.

Save as `ART_ANOVA_DA_subtypes_results.csv` and `simple_effects_DA_subtypes.csv`.

---

### Section 9: Percent Change Analysis — Classical Cells Only

**Purpose:** Determine whether the Classical populations identified by FlexMix (using absolute change) are truly different in their SENSITIVITY to carbachol, or whether FlexMix split them based on baseline firing rate magnitude alone.

**The logic (from PI):**
- Cell 1: Baseline 100 Hz → 0.1 µM = 80 Hz → absolute change = -20 Hz, % change = -20%
- Cell 2: Baseline 20 Hz → 0.1 µM = 16 Hz → absolute change = -4 Hz, % change = -20%
- FlexMix sees -20 Hz vs -4 Hz and puts them in different clusters
- But they have IDENTICAL sensitivity (both -20% response to the same dose)
- If the Classical populations are not significantly different in % change, they have the same drug sensitivity and should be modeled as one population in the numerical model

**Subset to Classical cells only (Control > 0).** Cannot compute % change for True DA cells (Control = 0 → division by zero).

```python
# Compute % change
pct_df = df[df['Control_Freq'] > 0].copy()
pct_df['Pct_Change'] = ((pct_df['Freq'] - pct_df['Control_Freq']) / pct_df['Control_Freq']) * 100
pct_df = pct_df.dropna(subset=['Pct_Change'])

# Flag Functional DA cells (small denominators amplify noise)
pct_df['Small_Denom'] = pct_df['Control_Freq'] < 0.5
print(f"Observations with Control < 0.5 Hz (noisy % change): {pct_df['Small_Denom'].sum()}")

# Filter to Classical populations only (Classical_1 and Classical_2)
pct_classical = pct_df[pct_df['Population'].isin(['Classical_1', 'Classical_2'])].copy()
pct_classical['Rabbit'] = pct_classical['Rabbit'].astype(str)
pct_classical['Population'] = pct_classical['Population'].astype(str)
pct_classical['Dose'] = pct_classical['Dose'].astype(str)
```

**Run ART ANOVA on % change:**

Same ART pipeline as Section 6 but with `Pct_Change` as response and only 2 populations (Classical_1, Classical_2):

```python
factors = ['Dose', 'Population']

# Population main effect
result_pop, _ = art_test(pct_classical, 'Pct_Change', factors, 'Rabbit', 'Population')

# Dose main effect
result_dose, _ = art_test(pct_classical, 'Pct_Change', factors, 'Rabbit', 'Dose')

# Dose × Population interaction
result_int, _ = art_test(pct_classical, 'Pct_Change', factors, 'Rabbit', ['Dose', 'Population'])
```

**Simple effects:** At each dose, compare Classical_1 vs Classical_2 on % change using Mann-Whitney U with Bonferroni correction (3 tests). Report rank-biserial effect size.

**Descriptive stats table:** For each Classical population × Dose, report mean % change, SD, SEM, median.

**Generate trajectory plot:** Mean ± SEM % change trajectories for Classical_1 vs Classical_2, same format as the absolute change interaction plot.

**Interpretation guide (print this explicitly in the notebook):**

```
INTERPRETING THE % CHANGE RESULTS:
═══════════════════════════════════════════════════════════════

SCENARIO A: Classical_1 ≠ Classical_2 in absolute change, BUT Classical_1 = Classical_2 in % change
→ Same drug sensitivity, different baselines
→ FlexMix split them based on magnitude, not sensitivity
→ For the numerical model: treat as ONE population with variable baseline

SCENARIO B: Classical_1 ≠ Classical_2 in BOTH absolute change AND % change
→ Genuinely different drug sensitivity
→ FlexMix found real biological subtypes
→ For the numerical model: treat as TWO populations with different sensitivity parameters

SCENARIO C: Classical_1 = Classical_2 in absolute change (unlikely given FlexMix split them)
→ FlexMix found no meaningful difference — reconsider k=3
```

Save as `Pct_Change_ANOVA_results.csv` and `simple_effects_pct_change.csv`.

---

## Figures (all 300 dpi)

1. `interaction_plot_3pop.png` — Mean ± SEM trajectories for 3 populations (absolute change)
2. `interaction_plot_DA_subtypes.png` — Mean ± SEM for DA subtypes
3. `simple_effects_heatmap.png` — Effect sizes by dose × comparison
4. `boxplot_by_dose_population.png` — Grouped boxplot with individual points
5. `pct_change_trajectories.png` — Mean ± SEM % change for Classical_1 vs Classical_2

---

## Output Files

- `ART_ANOVA_3pop_results.csv`
- `simple_effects_3pop.csv`
- `ART_ANOVA_DA_subtypes_results.csv`
- `simple_effects_DA_subtypes.csv`
- `Pct_Change_ANOVA_results.csv`
- `simple_effects_pct_change.csv`
- `descriptive_statistics.csv`
- All 5 figures above

---

## Code Quality

- `np.random.seed(42)` at top
- Print progress messages
- Handle edge cases: cells with 1 dose, empty groups, small denominators in % change
- Assert statements for cell tracking
- Comments explaining WHY, not just WHAT
- Runtime target: under 5 minutes
