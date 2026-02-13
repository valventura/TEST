# SAN Cell Trajectory Analysis Summary

## Overview

This analysis identifies distinct cell populations in SA node (SAN) cells based on their response trajectories to carbachol treatment. The goal is to statistically validate and quantify:

1. **Classical responders**: Cells that decrease firing rate as carbachol concentration increases
2. **Novel dormant-to-active cells**: Cells that are dormant at baseline but become active with carbachol stimulation

This second population is the focus of the study, as described in the project email from Dr. Victor Maltsev.

## Methods Compared

Three analytical approaches were tested:

| Method | Data File | Status | Notes |
|--------|-----------|--------|-------|
| **Absolute Change** | UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx | **SUCCESS - RECOMMENDED** | Best for detecting dormant-to-active cells |
| Percent Change | EXCEL FILE SA_node_CCh_long_form_percent_change.xlsx | Success | Excludes dormant cells (division by zero) |
| Raw Hz | UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx | Failed | Model convergence issues with zero values |

---

## RECOMMENDATION: Use Absolute Change Analysis

### Why Absolute Change is Superior for This Study

The **Absolute Change method** (Hz at dose - Hz at control) is the optimal approach because:

1. **Preserves dormant-to-active cells**: Dormant cells with 0 Hz at control would cause division by zero in percent change calculations, **excluding them from analysis entirely**. Absolute change avoids this problem.

2. **Directly interpretable**: Change in Hz is biologically meaningful (e.g., +0.5 Hz means the cell gained 0.5 Hz of activity).

3. **Captures the key population**: This analysis successfully identified **13 dormant-to-active cells** that cluster into a distinct population.

### Data Comparison

| Metric | Absolute Change | Percent Change |
|--------|-----------------|----------------|
| **Unique cells** | 408 | 389 |
| **Missing cells** | 0 | **19 (dormant cells excluded)** |
| **Rabbits** | 31 | 29 |
| **Populations identified** | 5 | 8 |
| **Dormant-to-active detectable** | **Yes (13 cells)** | **No** |

---

## Key Results: Absolute Change Analysis

### Population Summary (k=5)

| Population | N Cells | Response Pattern | Contains Dormant-to-Active |
|------------|---------|------------------|---------------------------|
| 1 | 96 | Moderate decrease | No (0%) |
| 2 | 178 | Strong decrease (classical) | No (0%) |
| **3** | **31** | **INCREASE (dormant activation)** | **Yes (41.9%)** |
| 4 | 27 | Very strong decrease | No (0%) |
| 5 | 76 | Strong decrease | No (0%) |

### Critical Finding

**Population 3 is the novel dormant-to-active population**:
- 31 cells total
- 13 of these (41.9%) are confirmed dormant-to-active cells
- These cells show **positive change** with carbachol (increasing activity)
- This supports the hypothesis that dormant SAN cells can be activated by parasympathetic stimulation

### Model Parameters (Absolute Change)

```
                     Comp.1     Comp.2     Comp.3     Comp.4     Comp.5
coef.(Intercept) -0.311     -0.617      0.676     -1.634     -0.881
coef.Dose1 uM    -0.557     -0.722     -0.448     -0.268     -0.956
coef.Dose10 uM   -0.822     -0.985     -0.667     -0.569     -1.280
```

**Key observation**: Population 3 (Comp.3) has a **positive intercept (0.676)** at 0.1 uM, indicating these cells INCREASE activity at low carbachol concentrations before showing the typical decrease at higher doses.

---

## Statistical Validation

### Chi-squared Test for Population x Rabbit Association

**Absolute Change Analysis:**
- Chi-squared = 223.95
- df = 120
- **p-value = 2.77e-08**

This highly significant result indicates that population distribution varies across rabbits, which is expected given biological heterogeneity.

---

## Output Files

### Absolute Change Analysis (outputs_absolute_change/)

| File | Description |
|------|-------------|
| 01_raw_trajectories.png | Raw cell trajectories (all cells) |
| 01b_trajectories_by_type.png | Trajectories colored by cell type (dormant-to-active highlighted) |
| 02_AIC_plot.png | Model selection: AIC vs k |
| 03_BIC_plot.png | Model selection: BIC vs k |
| 04_ICL_plot.png | Model selection: ICL vs k |
| 05_population_trajectories.png | Fitted population trajectories |
| 06_population_by_rabbit.png | Population distribution by rabbit |
| posteriors_absolute_change.csv | Posterior probabilities for each cell |
| cell_classification_summary.csv | Cell-level summary with classifications |
| analysis_summary.txt | Full analysis summary |

### Percent Change Analysis (outputs_percent_change/)

| File | Description |
|------|-------------|
| 01_raw_trajectories.png | Raw cell trajectories |
| 02-04_*.png | Model selection plots |
| 05_population_trajectories.png | Fitted population trajectories |
| 06_population_by_rabbit.png | Population distribution by rabbit |
| posteriors_percent_change.csv | Posterior probabilities |
| analysis_summary.txt | Analysis summary |

---

## R Scripts

| Script | Description | Runtime |
|--------|-------------|---------|
| analysis_absolute_change.R | **Recommended** - Absolute change analysis | ~2-3 min |
| analysis_percent_change.R | Percent change analysis | ~2-3 min |
| analysis_raw_hz.R | Raw Hz analysis (does not converge) | N/A |

### Running the Analysis

```r
# From R or RStudio:
setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
source("analysis_absolute_change.R")

# OR from command line:
Rscript analysis_absolute_change.R
```

---

## Biological Interpretation

Based on Dr. Maltsev's email:

1. **Classical population (Populations 1, 2, 4, 5)**: These cells show the expected dose-dependent decrease in firing rate with increasing carbachol. They represent the majority of SAN cells.

2. **Novel dormant-to-active population (Population 3)**:
   - These cells are dormant (not firing or firing very slowly) at baseline
   - They become active when exposed to carbachol
   - **Proposed mechanism**: Large ICaL with deficient K currents keeps cells depolarized with L-channels inactivated. Adding IKACh (via carbachol) hyperpolarizes the cell and reactivates L-channels, enabling firing.
   - **Clinical relevance**: This population may help maintain SAN function during strong parasympathetic stimulation when other cells stop firing. If diminished with aging, could contribute to age-related SAN dysfunction including sinus arrest.

---

## Next Steps

1. **Validate population assignments** with additional experimental data
2. **Model the dormant cell activation mechanism** using single SAN cell models (sensitivity analysis for ICaL and K currents)
3. **Include in SAN tissue model** to understand functional significance
4. **Measure percentage of dormant cells** objectively in fresh Bruce isolations

---

*Analysis performed: February 13, 2026*
*Methods: FlexMix mixture modeling with stepFlexmix (k=1:10, nrep=5)*
