# Mixed ANOVA Analysis: Summary of Main Findings

**Date:** 2024-02-24
**Analysis:** ART Mixed ANOVA on SAN cell carbachol dose-response data

---

## Dataset Overview

| Metric | Value |
|--------|-------|
| Total cells analyzed | 402 |
| DA (Dormant-to-Active) | 28 cells |
| Classical_1 | 139 cells |
| Classical_2 | 235 cells |
| Treatment doses | 0.1 µM, 1 µM, 10 µM carbachol |
| Response variable | Delta_Freq (Hz change from control) |

---

## Classification Methods: FlexMix and GMM

### FlexMix: Identifying the 3 Populations

**What it is:** FlexMix is a model-based clustering method (finite mixture of regressions) implemented in R. Unlike k-means which clusters on static values, FlexMix clusters cells based on their *trajectory patterns* across doses.

**What it did:**
- Input: Each cell's firing frequency at Control, 0.1 µM, 1 µM, and 10 µM
- Method: Fitted mixture of linear regression models (k=3 components)
- Output: Assigned each cell to one of 3 populations based on trajectory similarity

**Why k=3?** Model selection (BIC) indicated 3 populations best fit the data.

**Result:**
| Population | n | Characteristic Trajectory |
|------------|---|---------------------------|
| DA | 28 | Starts near 0 Hz, increases with CCh |
| Classical_1 | 139 | Higher baseline (~2.1 Hz), steep decline |
| Classical_2 | 235 | Moderate baseline (~1.6 Hz), gradual decline |

**Key output:** `FlexMix_k3_Cell_Assignments_UPDATED.csv` containing each cell's population assignment and posterior probabilities.

---

### GMM: Subtyping DA Cells

**What it is:** Gaussian Mixture Model - a probabilistic clustering method that assumes data comes from a mixture of Gaussian distributions.

**What it did:**
- Input: Only the 24 DA cells (subset with complete dose data)
- Features: Retention ratio (activity at 10 µM / peak activity) and trajectory shape
- Output: Classified DA cells into 2 subtypes

**Result:**
| GMM Subtype | n | Behavior |
|-------------|---|----------|
| Maintains_Activity | 14 | Stays active at high CCh doses |
| Returns_to_Dormant | 10 | Activity declines back toward baseline at high doses |

**Key output:** `DA_cells_GMM_labeled.xlsx` containing GMM subtype assignments and posterior probabilities.

---

### Relationship Between Methods

```
Raw Data (437 cells)
       │
       ▼
   FlexMix (k=3)
       │
       ├──► DA (28 cells) ──► GMM ──► Maintains_Activity (14)
       │                          └──► Returns_to_Dormant (10)
       │
       ├──► Classical_1 (139 cells)
       │
       └──► Classical_2 (235 cells)
```

**FlexMix** identifies the major population structure (3 groups).
**GMM** refines the DA population into biologically meaningful subtypes.

---

## 1. Primary Analysis: 3-Population Comparison

### ART Mixed ANOVA Results

| Effect | Key Finding | Significance |
|--------|-------------|--------------|
| **Population** | Strong main effect | p < 10⁻⁵⁷ |
| **Dose** | Strong main effect | p < 10⁻¹⁶⁸ |
| **Dose × Population** | Significant interaction | p < 10⁻¹⁵ |

**Interpretation:** The three populations respond differently to carbachol, and this difference varies by dose (significant interaction).

### Post-Hoc Pairwise Comparisons (Bonferroni-corrected)

| Dose | Comparison | Mean Diff (Hz) | Cohen's d | p_adj | Sig |
|------|------------|----------------|-----------|-------|-----|
| **0.1 µM** | DA vs Classical_1 | +1.83 | 2.81 | <10⁻¹⁵ | *** |
| | DA vs Classical_2 | +1.23 | 2.05 | <10⁻¹⁴ | *** |
| | Classical_1 vs Classical_2 | -0.59 | -1.72 | <10⁻³⁶ | *** |
| **1 µM** | DA vs Classical_1 | +2.06 | 4.76 | <10⁻¹⁴ | *** |
| | DA vs Classical_2 | +1.39 | 3.28 | <10⁻¹⁵ | *** |
| | Classical_1 vs Classical_2 | -0.67 | -2.31 | <10⁻⁴² | *** |
| **10 µM** | DA vs Classical_1 | +2.05 | 5.59 | <10⁻¹⁰ | *** |
| | DA vs Classical_2 | +1.37 | 3.94 | <10⁻¹¹ | *** |
| | Classical_1 vs Classical_2 | -0.68 | -2.20 | <10⁻²⁶ | *** |

### Key Finding #1: DA Cells Show Opposite Response Pattern

- **Classical cells:** Decrease firing with carbachol (negative Delta_Freq)
- **DA cells:** Increase firing with carbachol (positive Delta_Freq)
- Effect sizes are **very large** (Cohen's d > 2.0 for all comparisons)

---

## 2. DA Subtype Analysis (n=24 cells)

### GMM-Identified Subtypes
- **Maintains_Activity:** 14 cells
- **Returns_to_Dormant:** 10 cells

### ART Mixed ANOVA Results

| Effect | p-value | Interpretation |
|--------|---------|----------------|
| GMM_Subtype | p = 0.036 | Significant main effect |
| Dose | p < 10⁻⁵ | Strong dose effect |
| Dose × GMM_Subtype | p = 0.018 | Significant interaction |

### Post-Hoc: Maintains_Activity vs Returns_to_Dormant

| Dose | Mean Diff (Hz) | Cohen's d | p_adj | Sig |
|------|----------------|-----------|-------|-----|
| 0.1 µM | +0.01 | 0.02 | 1.0 | ns |
| 1 µM | +0.23 | 0.49 | 0.66 | ns |
| **10 µM** | **+0.54** | **2.88** | **0.004** | ** |

### Key Finding #2: DA Subtypes Diverge at High Dose

- At low doses (0.1, 1 µM): No significant difference between subtypes
- At 10 µM: **Maintains_Activity cells retain significantly more activity** than Returns_to_Dormant cells
- This validates the GMM classification based on retention behavior

---

## 3. Percent Change Analysis (Classical Cells Only)

**Purpose:** Determine if Classical_1 and Classical_2 differ in drug *sensitivity* (% change) or just baseline firing rate.

### Why DA Cells Excluded
- 60.7% of DA cells have Control < 0.1 Hz
- Division by zero or near-zero creates undefined/inflated values

### ART ANOVA on % Change

| Effect | p-value | Interpretation |
|--------|---------|----------------|
| Population | p < 10⁻³⁶ | Significant difference |
| Dose | p < 10⁻¹⁷⁶ | Strong dose effect |
| Dose × Population | p < 10⁻⁴ | Significant interaction |

### Post-Hoc: Classical_1 vs Classical_2 (% Change)

| Dose | Mean Diff (%) | Cohen's d | p_adj | Sig |
|------|---------------|-----------|-------|-----|
| 0.1 µM | -21.2% | -1.04 | <10⁻¹⁷ | *** |
| 1 µM | -10.9% | -0.85 | <10⁻¹¹ | *** |
| 10 µM | -6.1% | -0.58 | <0.001 | *** |

### Key Finding #3: Classical Populations Have Different Drug Sensitivities

**Result: SCENARIO B confirmed**

- Classical_1 ≠ Classical_2 in **BOTH** absolute change AND percent change
- Classical_1 shows 21% greater suppression than Classical_2 at 0.1 µM
- This is NOT just a baseline magnitude difference

**Implication for numerical modeling:**
> Treat Classical_1 and Classical_2 as **TWO distinct populations** with different carbachol sensitivity parameters.

---

## Summary Table: Population Characteristics

| Population | n | Control Freq | Response to CCh | Drug Sensitivity |
|------------|---|--------------|-----------------|------------------|
| **DA** | 28 | ~0 Hz (dormant) | Activated (+) | N/A (no baseline) |
| **Classical_1** | 139 | 2.15 Hz | Suppressed (-) | HIGH sensitivity |
| **Classical_2** | 235 | 1.58 Hz | Suppressed (-) | MODERATE sensitivity |

---

## Conclusions

### Statistical Validation of Classification Methods

1. **FlexMix 3-population classification is validated:**
   - All pairwise comparisons significant (p < 10⁻¹⁰)
   - Very large effect sizes (Cohen's d = 1.7 to 5.6)
   - The populations are not just statistically different but *qualitatively* different (DA activated vs Classical suppressed)

2. **GMM DA subtype classification is validated:**
   - Significant Dose × GMM_Subtype interaction (p = 0.018)
   - At 10 µM: Maintains_Activity vs Returns_to_Dormant (p = 0.004, d = 2.88)
   - The subtypes behave identically at low doses but diverge at high dose, confirming the "retention" criterion used by GMM

3. **FlexMix did NOT just split by baseline magnitude:**
   - Classical_1 vs Classical_2 differ in % change (p < 10⁻¹⁷)
   - This proves they have genuinely different drug sensitivities
   - FlexMix captured real biological heterogeneity

### Biological Conclusions

4. **DA cells are fundamentally different:** They are activated by carbachol while Classical cells are suppressed - opposite physiological responses

5. **DA subtypes represent different regulatory mechanisms:**
   - Maintains_Activity: sustained muscarinic response
   - Returns_to_Dormant: transient response with desensitization or adaptation

6. **Classical subtypes represent different sensitivity levels:**
   - Classical_1: high CCh sensitivity (21% more suppression)
   - Classical_2: moderate CCh sensitivity

### Modeling Recommendation

Use **3 populations** with distinct parameters:
- **DA:** activation mechanism (If current or similar)
- **Classical_1:** high muscarinic sensitivity (stronger IKACh)
- **Classical_2:** moderate muscarinic sensitivity (weaker IKACh)

---

## Code and File Locations

### 1. FlexMix Analysis (R)

**Code:**
- `../FlexMix_Updated_Analysis.R` (in `2.24.26/`)
- `../outputs_FINAL_CONSOLIDATED/FlexMix_Updated_Analysis.R`

**Input:**
- `UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx` (raw data)

**Output:**
- `../outputs_FINAL_CONSOLIDATED/FlexMix_k3_Cell_Assignments_UPDATED.csv`
  - Contains: Cell, Population, Control_Freq, DA_Category, posterior probabilities

---

### 2. GMM DA Subtype Analysis (Python)

**Code:**
- `DA_Bimodality_Analysis.ipynb` (in `2.24.26/`)
- `../outputs_FINAL_CONSOLIDATED/2.23.2026/run_DA_bimodality_analysis.py`

**Input:**
- FlexMix output (DA cells subset)

**Output:**
- `../outputs_FINAL_CONSOLIDATED/DA_cells_GMM_labeled.xlsx`
  - Contains: Cell, GMM_Subtype, GMM_Posterior, Retention_Ratio, Peak_Activity

---

### 3. ART Mixed ANOVA Analysis (Python)

**Code:**
- `Full_ANOVA_From_Scratch.ipynb` (in `2.24.26/`)

**Input:**
- `UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx` (raw data)
- `../outputs_FINAL_CONSOLIDATED/FlexMix_k3_Cell_Assignments_UPDATED.csv`
- `../outputs_FINAL_CONSOLIDATED/DA_cells_GMM_labeled.xlsx`

**Output directory:** `outputs_anova/`

**Output files:**
| File | Description |
|------|-------------|
| `ART_ANOVA_3pop_results.csv` | Main ANOVA: Population, Dose, Interaction effects |
| `ART_ANOVA_DA_subtypes_results.csv` | DA subtype ANOVA results |
| `simple_effects_3pop.csv` | Pairwise comparisons (9 tests, Bonferroni) |
| `simple_effects_DA_subtypes.csv` | DA subtype comparisons at each dose |
| `Pct_Change_ANOVA_results.csv` | % change ANOVA (Classical only) |
| `simple_effects_pct_change.csv` | Classical_1 vs Classical_2 % change |
| `descriptive_statistics.csv` | N, Mean, SD, SEM, Median by group |
| `SUMMARY_Main_Findings.md` | This summary document |

**Figures:**
| File | Description |
|------|-------------|
| `interaction_plot_3pop.png` | Mean ± SEM trajectories, 3 populations |
| `interaction_plot_DA_subtypes.png` | Mean ± SEM trajectories, DA subtypes |
| `boxplot_by_dose_population.png` | Boxplots with individual points |
| `simple_effects_heatmap.png` | Cohen's d effect sizes heatmap |
| `pct_change_trajectories.png` | % change for Classical_1 vs Classical_2 |

---

## Complete Analysis Pipeline

```
Step 1: FlexMix (R)
├── Input:  Raw Excel data
├── Code:   FlexMix_Updated_Analysis.R
└── Output: FlexMix_k3_Cell_Assignments_UPDATED.csv
                    │
                    ▼
Step 2: GMM (Python)
├── Input:  DA cells from FlexMix
├── Code:   DA_Bimodality_Analysis.ipynb
└── Output: DA_cells_GMM_labeled.xlsx
                    │
                    ▼
Step 3: ANOVA (Python)
├── Input:  Raw data + FlexMix labels + GMM labels
├── Code:   Full_ANOVA_From_Scratch.ipynb
└── Output: outputs_anova/ (all results & figures)
```
