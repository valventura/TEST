# Hopkins Statistic Analysis: Nested Structure & Alternative Approaches

## Overview

This document provides a detailed plan for implementing Hopkins test with proper nested/hierarchical structure for your dSTORM analysis, and alternative mixed model approaches if the nested implementation proves problematic.

---

## Current Problem

Your current Hopkins analysis (lines 3620-3888) treats **each cluster as an independent observation**:

```python
# Current approach: Mann-Whitney U test comparing all clusters
_, p_val = stats.mannwhitneyu(control_h, iso_h)
```

**This violates independence assumptions** because:
- Clusters are **nested within cells**
- Clusters from the same cell share common biological/technical variance
- Treating them as independent inflates Type I error (false positives)

### Data Hierarchy
```
Group (Basal/βAR)
  └── Cell (c1, c2, c3, ...)
        └── Cluster (cluster_0, cluster_1, ...)
              └── Hopkins statistic
```

---

## PLAN A: Hopkins Test with Nested Structure

### Approach 1A: Cell-Level Aggregation (Recommended First Try)

**Rationale:** Aggregate Hopkins values to the cell level first, then compare groups. This is the simplest valid approach.

#### Implementation

Replace the statistical comparison section (after line 3744) with:

```python
# =======================================================
# NESTED ANALYSIS: Aggregate to Cell Level
# =======================================================
import scipy.stats as stats
import numpy as np
import pandas as pd

# Cell-level aggregation by category
cell_level_hopkins = (hopkins_df
    .groupby(['group', 'cell_id', 'category'])
    .agg(
        mean_hopkins=('hopkins', 'mean'),
        median_hopkins=('hopkins', 'median'),
        n_clusters=('hopkins', 'count')
    )
    .reset_index()
)

# Filter to cells with at least 3 clusters per category for stability
cell_level_hopkins = cell_level_hopkins[cell_level_hopkins['n_clusters'] >= 3]

print("Cell-level Hopkins statistics aggregated.")
print(f"Total cell-category combinations: {len(cell_level_hopkins)}")

# Statistical test per category (using cell-level means)
nested_results = []
for cat in category_order:
    cat_data = cell_level_hopkins[cell_level_hopkins['category'] == cat]
    
    control_cells = cat_data[cat_data['group'] == 'control']['mean_hopkins'].dropna().values
    iso_cells = cat_data[cat_data['group'] == 'iso']['mean_hopkins'].dropna().values
    
    if len(control_cells) >= 3 and len(iso_cells) >= 3:
        # Mann-Whitney on CELL-LEVEL means (not cluster-level)
        stat, p_val = stats.mannwhitneyu(control_cells, iso_cells, alternative='two-sided')
        
        effect_size = (np.mean(iso_cells) - np.mean(control_cells)) / np.mean(control_cells) * 100
        
        nested_results.append({
            'category': cat,
            'n_cells_Basal': len(control_cells),
            'n_cells_βAR': len(iso_cells),
            'mean_Basal': np.mean(control_cells),
            'mean_βAR': np.mean(iso_cells),
            'effect_pct': effect_size,
            'p_value': p_val,
            'sig': '***' if p_val < 0.001 else '**' if p_val < 0.01 else '*' if p_val < 0.05 else 'ns'
        })
        
        print(f"\n{cat}:")
        print(f"  Basal: n={len(control_cells)} cells, mean={np.mean(control_cells):.4f}")
        print(f"  βAR: n={len(iso_cells)} cells, mean={np.mean(iso_cells):.4f}")
        print(f"  p-value: {p_val:.4f} {nested_results[-1]['sig']}")

nested_results_df = pd.DataFrame(nested_results)
nested_results_df.to_csv(os.path.join(cfg.output_dir, f"hopkins_nested_cell_level_{cfg.tag}.csv"), index=False)
print(f"\nNested results saved.")
```

### Approach 1B: Weighted Cell-Level Analysis

**Rationale:** Weight each cell's contribution by the number of clusters (more clusters = more reliable estimate).

```python
# Weighted analysis
from scipy.stats import mannwhitneyu
import numpy as np

weighted_results = []
for cat in category_order:
    cat_data = cell_level_hopkins[cell_level_hopkins['category'] == cat].copy()
    
    control_data = cat_data[cat_data['group'] == 'control']
    iso_data = cat_data[cat_data['group'] == 'iso']
    
    if len(control_data) >= 3 and len(iso_data) >= 3:
        # Weighted means
        control_weighted_mean = np.average(control_data['mean_hopkins'], 
                                            weights=control_data['n_clusters'])
        iso_weighted_mean = np.average(iso_data['mean_hopkins'], 
                                        weights=iso_data['n_clusters'])
        
        # Still use unweighted test (weighted tests are complex)
        stat, p_val = mannwhitneyu(
            control_data['mean_hopkins'].values,
            iso_data['mean_hopkins'].values,
            alternative='two-sided'
        )
        
        weighted_results.append({
            'category': cat,
            'weighted_mean_Basal': control_weighted_mean,
            'weighted_mean_βAR': iso_weighted_mean,
            'p_value': p_val
        })
```

---

## PLAN B: Mixed Model Approaches (If Nested Test Doesn't Work)

### Why Mixed Models?

Mixed models (also called multilevel or hierarchical models) **properly account for the nested structure** by:
- Treating `cell_id` as a **random effect**
- Allowing clusters within the same cell to be correlated
- Providing valid p-values for group comparisons

### Approach 2A: Linear Mixed Model (LMM)

```python
# =======================================================
# MIXED MODEL: Hopkins ~ Group + (1|Cell)
# =======================================================
import statsmodels.formula.api as smf
from statsmodels.regression.mixed_linear_model import MixedLM
import pandas as pd
import numpy as np

# Prepare data
hopkins_df['group_binary'] = (hopkins_df['group'] == 'iso').astype(int)
hopkins_df['cell_id_str'] = hopkins_df['group'] + '_' + hopkins_df['cell_id']

mixed_results = []

for cat in category_order:
    cat_data = hopkins_df[hopkins_df['category'] == cat].dropna(subset=['hopkins']).copy()
    
    if len(cat_data) < 20:  # Need sufficient data for mixed model
        print(f"{cat}: Insufficient data for mixed model (n={len(cat_data)})")
        continue
    
    # Check if we have multiple cells per group
    cells_per_group = cat_data.groupby('group')['cell_id'].nunique()
    if (cells_per_group < 3).any():
        print(f"{cat}: Not enough cells per group for mixed model")
        continue
    
    try:
        # Fit mixed model: Hopkins ~ Group + (1|Cell)
        # Random intercept for cell accounts for within-cell correlation
        model = MixedLM.from_formula(
            'hopkins ~ group_binary',
            groups='cell_id_str',
            data=cat_data
        )
        result = model.fit(method='lbfgs', maxiter=100)
        
        # Extract results
        group_coef = result.fe_params['group_binary']
        group_pval = result.pvalues['group_binary']
        
        # Calculate means
        basal_mean = cat_data[cat_data['group'] == 'control']['hopkins'].mean()
        bar_mean = cat_data[cat_data['group'] == 'iso']['hopkins'].mean()
        effect_pct = (bar_mean - basal_mean) / basal_mean * 100
        
        mixed_results.append({
            'category': cat,
            'n_clusters': len(cat_data),
            'n_cells': cat_data['cell_id_str'].nunique(),
            'mean_Basal': basal_mean,
            'mean_βAR': bar_mean,
            'effect_pct': effect_pct,
            'LMM_coefficient': group_coef,
            'LMM_p_value': group_pval,
            'sig': '***' if group_pval < 0.001 else '**' if group_pval < 0.01 else '*' if group_pval < 0.05 else 'ns'
        })
        
        print(f"\n{cat}:")
        print(f"  n_clusters={len(cat_data)}, n_cells={cat_data['cell_id_str'].nunique()}")
        print(f"  Basal mean: {basal_mean:.4f}")
        print(f"  βAR mean: {bar_mean:.4f}")
        print(f"  Mixed Model p-value: {group_pval:.4f} {mixed_results[-1]['sig']}")
        
    except Exception as e:
        print(f"{cat}: Mixed model failed - {e}")

mixed_results_df = pd.DataFrame(mixed_results)
mixed_results_df.to_csv(os.path.join(cfg.output_dir, f"hopkins_mixed_model_{cfg.tag}.csv"), index=False)
```

### Approach 2B: Generalized Estimating Equations (GEE)

GEE is more robust when mixed model assumptions are violated:

```python
# =======================================================
# GEE: Hopkins ~ Group with cell clustering
# =======================================================
from statsmodels.genmod.generalized_estimating_equations import GEE
from statsmodels.genmod.families import Gaussian
from statsmodels.genmod.cov_struct import Exchangeable

gee_results = []

for cat in category_order:
    cat_data = hopkins_df[hopkins_df['category'] == cat].dropna(subset=['hopkins']).copy()
    
    if len(cat_data) < 20:
        continue
    
    # Sort by cell for GEE
    cat_data = cat_data.sort_values('cell_id_str')
    
    try:
        # GEE with exchangeable correlation structure
        model = GEE.from_formula(
            'hopkins ~ group_binary',
            groups='cell_id_str',
            data=cat_data,
            family=Gaussian(),
            cov_struct=Exchangeable()
        )
        result = model.fit()
        
        group_pval = result.pvalues['group_binary']
        
        gee_results.append({
            'category': cat,
            'GEE_p_value': group_pval,
            'sig': '***' if group_pval < 0.001 else '**' if group_pval < 0.01 else '*' if group_pval < 0.05 else 'ns'
        })
        
        print(f"{cat}: GEE p-value = {group_pval:.4f}")
        
    except Exception as e:
        print(f"{cat}: GEE failed - {e}")

gee_results_df = pd.DataFrame(gee_results)
```

---

## PLAN C: Simple Comparison (Ignoring Cell Structure)

If you want to see what results would look like **without** accounting for cell nesting (for comparison purposes):

```python
# =======================================================
# SIMPLE ANALYSIS: Ignore cell structure (for comparison only)
# WARNING: This inflates Type I error and is statistically inappropriate
# =======================================================

simple_results = []

for cat in category_order:
    control_h = hopkins_df[(hopkins_df['group'] == 'control') & 
                           (hopkins_df['category'] == cat)]['hopkins'].dropna()
    iso_h = hopkins_df[(hopkins_df['group'] == 'iso') & 
                       (hopkins_df['category'] == cat)]['hopkins'].dropna()
    
    if len(control_h) > 0 and len(iso_h) > 0:
        stat, p_val = stats.mannwhitneyu(control_h, iso_h)
        
        simple_results.append({
            'category': cat,
            'n_Basal': len(control_h),
            'n_βAR': len(iso_h),
            'mean_Basal': control_h.mean(),
            'mean_βAR': iso_h.mean(),
            'p_value_SIMPLE': p_val,  # NOTE: This is INFLATED
            'sig': '***' if p_val < 0.001 else '**' if p_val < 0.01 else '*' if p_val < 0.05 else 'ns'
        })

simple_df = pd.DataFrame(simple_results)
simple_df.to_csv(os.path.join(cfg.output_dir, f"hopkins_simple_NO_NESTING_{cfg.tag}.csv"), index=False)

print("\n⚠️  WARNING: These p-values do NOT account for cell nesting!")
print("    They are likely INFLATED (too many false positives).")
print("    Use cell-level or mixed model results for valid inference.")
```

---

## Recommended Workflow

### Step 1: Try Cell-Level Aggregation First (Plan A)

This is the simplest and most interpretable approach. Insert the code from **Approach 1A** after your Hopkins calculation loop.

### Step 2: If Results Differ Substantially, Try Mixed Model (Plan B)

If you have enough clusters per cell and cells per group, the mixed model provides more power while maintaining valid inference.

### Step 3: Compare All Three for Sensitivity Analysis

Create a comparison table:

```python
# =======================================================
# COMPARISON: Nested vs Simple vs Mixed Model
# =======================================================

comparison = []
for cat in category_order:
    row = {'category': cat}
    
    # Get p-values from each method (if available)
    simple_row = simple_df[simple_df['category'] == cat]
    nested_row = nested_results_df[nested_results_df['category'] == cat]
    mixed_row = mixed_results_df[mixed_results_df['category'] == cat]
    
    row['p_simple'] = simple_row['p_value_SIMPLE'].values[0] if len(simple_row) > 0 else np.nan
    row['p_nested'] = nested_row['p_value'].values[0] if len(nested_row) > 0 else np.nan
    row['p_mixed'] = mixed_row['LMM_p_value'].values[0] if len(mixed_row) > 0 else np.nan
    
    comparison.append(row)

comparison_df = pd.DataFrame(comparison)
print("\nP-VALUE COMPARISON:")
print("(Simple = inflated; Nested/Mixed = valid)")
print(comparison_df.to_string(index=False))

comparison_df.to_csv(os.path.join(cfg.output_dir, f"hopkins_method_comparison_{cfg.tag}.csv"), index=False)
```

---

## Key Differences to Expect

| Method | What it tests | Sample size | P-value tendency |
|--------|--------------|-------------|-----------------|
| **Simple (current)** | Cluster-level differences | n = clusters | Inflated (too liberal) |
| **Cell-level nested** | Cell-level differences | n = cells | Conservative but valid |
| **Mixed model** | Group effect accounting for cell | Uses all data | Valid with proper variance |

### Expected outcomes:
- **Simple p-values will be smallest** (artificially inflated significance)
- **Cell-level p-values will be larger** (fewer independent observations)
- **Mixed model p-values** should be between the two

If a result is significant with cell-level aggregation, you can be confident it's a real effect.

---

## Code Location Summary

Insert the new code in your notebook **after the Hopkins calculation loop** (after line 3744):

```
Line 3744: hopkins_df = pd.DataFrame(hopkins_data)

# INSERT NEW CODE HERE:
# 1. Cell-level aggregation (Plan A)
# 2. Mixed model (Plan B) 
# 3. Simple comparison (Plan C)

Line 3747: # Create figure (keep existing visualization)
```

---

## Required Dependencies

```python
# Add to imports at the top of your notebook
import statsmodels.api as sm
import statsmodels.formula.api as smf
from statsmodels.regression.mixed_linear_model import MixedLM
from statsmodels.genmod.generalized_estimating_equations import GEE
from statsmodels.genmod.families import Gaussian
from statsmodels.genmod.cov_struct import Exchangeable
```

Install if needed:
```bash
pip install statsmodels>=0.13.0
```

---

## Summary

1. **Start with Plan A (cell-level aggregation)** - simplest, always valid
2. **Try Plan B (mixed model)** if you want to use all cluster data with valid inference
3. **Run Plan C (simple)** only for comparison to show how much p-values change
4. **Report the cell-level or mixed model results** in your paper - these are the statistically appropriate analyses

The key insight: **your unit of replication is the cell, not the cluster**. Any valid analysis must respect this hierarchy.
