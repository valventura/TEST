# FlexMix Improvement Instructions

## Background

We are analyzing calcium imaging dose-response trajectories from ~402 cells. Each cell has firing rate measurements at 4 doses: Control, 0.1 µM, 1 µM, and 10 µM (some cells are missing 10 µM data — ~42% missingness at that dose). The goal is to identify distinct subpopulations of cell behavior using unsupervised mixture model clustering.

We previously ran FlexMix with k=5 components. The results revealed:
- **Cluster 4 (Dormant-to-Active)** is excellent — 26 cells, all with posteriors ≥0.998
- **Clusters 1, 3, and 5 are poorly separated** — these are all "Classical" cells (active at baseline, declining with dose) that differ only in baseline firing rate. 17–21% of cells in each have posteriors below 0.7, some as low as 0.44. The model is oversplitting a continuous gradient into discrete bins.
- **Cluster 2** is small (n=27) with a sharp-drop trajectory

BIC/ICL comparison showed:
- Best BIC: k=6 (but k=5 is only 3.3 higher — borderline)
- Best ICL: k=5
- Large BIC drops from k=2→3→4→5, then plateau after k=5

## Task

Refactor and improve the existing FlexMix R script to:

1. Run FlexMix systematically for k=2 through k=8
2. Produce comprehensive diagnostics at each k
3. Determine whether k=3 or k=4 gives better-separated clusters than k=5
4. Generate all outputs needed to justify the final choice of k

## Input Files

- `UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx` — long-format data with columns: Rabbit, Cell, Dose, Freq
- The 7 Functionally DA cells (identified by prior FlexMix with >97% posterior): `2025_09_17_1`, `2025_06_04_13`, `2025_12_03_1`, `2024_10_24_1`, `2024_12_12_19`, `2025_05_28_4`, `2024_10_24_7`

## Required Output Directory

Save everything to: `outputs_flexmix_k_comparison/`

## Specific Requirements

### 1. Model Fitting (for each k from 2 to 8)

```r
# Use flexmix with:
# - FLXMRglm family (gaussian) for the dose-response trajectories
# - Random intercepts or slopes as appropriate
# - Multiple random starts (nrep >= 20) to avoid local optima
# - Set seed for reproducibility
```

- Fit each model with at least 20 random initializations (`nrep = 20`)
- Store the best model (highest log-likelihood) for each k
- Handle missing data at 10 µM gracefully — use all available observations per cell

### 2. Model Selection Table

Generate a table saved as both CSV and printed to console:

| k | LogLik | BIC | ICL | AIC | n_params | Entropy | Mean_Max_Posterior | Pct_Below_0.7 | Pct_Below_0.8 | Pct_Below_0.9 | Smallest_Cluster_N | Smallest_Cluster_Pct |
|---|--------|-----|-----|-----|----------|---------|-------------------|---------------|---------------|---------------|-------------------|---------------------|

- **Entropy**: classification entropy from posterior probabilities. Lower = better separation.
  - Formula: `E = -sum(p_ij * log(p_ij)) / (N * log(K))` normalized to [0,1]
- **Mean_Max_Posterior**: average of each cell's highest posterior across clusters
- **Pct_Below_X**: percentage of cells whose max posterior falls below threshold X
- **Smallest_Cluster_N/Pct**: size of the smallest cluster (flag if <5% of cells)

Also compute ΔBIC and ΔICL relative to the best model for each.

### 3. Per-Cluster Diagnostics (for each k)

For every cluster at every k value, report:
- Cluster size (n and %)
- Mean max posterior for cells assigned to that cluster
- % of cells in that cluster with posterior < 0.7
- Mean trajectory: mean firing rate at each dose (Control, 0.1 µM, 1 µM, 10 µM)
- SD of firing rates at each dose

Save as: `cluster_diagnostics_k{K}.csv`

### 4. Posterior Probability Analysis

For each k, save the full posterior matrix:
- Rows = cells, Columns = clusters
- Include: Cell ID, Assigned_Cluster, Max_Posterior, all cluster posteriors
- Save as: `posteriors_k{K}.csv`

Also generate a **classification table** for each k showing how many cells have max posterior in each bin: [0.5-0.6), [0.6-0.7), [0.7-0.8), [0.8-0.9), [0.9-0.95), [0.95-1.0]

### 5. Figures to Generate

#### Figure A: BIC/ICL/Entropy Elbow Plot
- `model_selection_plot.png` (300 dpi)
- 3-panel figure: BIC vs k, ICL vs k, Mean Max Posterior vs k
- Mark the best k for each criterion
- Add horizontal reference lines or annotations

#### Figure B: Mean Trajectory Plots (one per k)
- `mean_trajectories_k{K}.png` (300 dpi)
- Plot mean trajectory (±SEM) for each cluster
- X-axis: Control → 0.1 µM → 1 µM → 10 µM
- Color-code clusters, include n in legend
- Title should include k and BIC value

#### Figure C: Posterior Quality Heatmap
- `posterior_quality_heatmap.png` (300 dpi)
- Rows = k values (2–8), Columns = clusters (1 through k)
- Cell color = mean max posterior for that cluster
- Annotate each cell with n (cluster size)
- This shows at a glance where classification quality breaks down

#### Figure D: Individual Trajectories by Cluster (for k=3 and k=4 specifically)
- `individual_trajectories_k3.png` and `individual_trajectories_k4.png` (300 dpi)
- Panel per cluster, show every cell's trajectory as a thin line
- Bold mean trajectory overlay
- Highlight the DA cells (True DA and Functional DA) with a different color/marker

#### Figure E: Alluvial/Sankey Comparison (k=3 vs k=5)
- `cluster_migration_k3_vs_k5.png` (300 dpi)
- Show how cells move between clusters when going from k=3 to k=5
- This demonstrates whether the extra clusters in k=5 are splitting existing groups

#### Figure F: Posterior Distribution Violins
- `posterior_violins_k3_k4_k5.png` (300 dpi)
- For k=3, k=4, and k=5 side by side
- Violin plot of max posterior per cluster
- Red dashed line at 0.7 threshold
- This is the key visual showing that k=3/k=4 has better posteriors

### 6. DA Cell Tracking

Across all k values, track what happens to the 24 DA cells (17 True DA + 7 Functional DA):
- Which cluster are they assigned to at each k?
- Do they always cluster together, or do they split?
- At what k do they first form their own clean cluster?
- Report the mean posterior of DA cells at each k

Save as: `da_cell_tracking.csv` with columns: Cell, Type (True_DA/Functional_DA), Cluster_k2, Cluster_k3, ..., Cluster_k8, Posterior_k2, ..., Posterior_k8

### 7. Recommendation Output

Generate a `recommendation.txt` file that programmatically determines the best k based on these criteria (in priority order):

1. **No cluster should have >15% of its cells with posterior < 0.7** (hard requirement)
2. **DA cells must form a single, well-defined cluster** with mean posterior > 0.99
3. **Minimize BIC** among models that pass criteria 1 and 2
4. **No cluster smaller than 3% of total cells** (avoid spurious micro-clusters)

The file should state which k values pass/fail each criterion and which k is recommended.

### 8. Summary Comparison Table

Generate `k_comparison_summary.csv`:

| Metric | k=2 | k=3 | k=4 | k=5 | k=6 | k=7 | k=8 |
|--------|-----|-----|-----|-----|-----|-----|-----|
| BIC | | | | | | | |
| ICL | | | | | | | |
| Mean Max Posterior | | | | | | | |
| % cells posterior > 0.9 | | | | | | | |
| % cells posterior > 0.7 | | | | | | | |
| Smallest cluster size | | | | | | | |
| DA cells in single cluster? | | | | | | | |
| DA cluster mean posterior | | | | | | | |
| Passes all criteria? | | | | | | | |

## R Package Requirements

```r
library(flexmix)
library(readxl)
library(ggplot2)
library(dplyr)
library(tidyr)
library(patchwork)    # for multi-panel figures
library(ggalluvial)   # for alluvial/sankey plot (Figure E)
library(viridis)      # for heatmap colors
library(writexl)      # for Excel export
```

Install any missing packages at the top of the script.

## Code Quality Notes

- Use `set.seed(123)` for full reproducibility
- Print progress messages (e.g., "Fitting k=3... done (BIC=1204.7)")
- Wrap FlexMix calls in tryCatch — some k values may fail to converge
- The script should run end-to-end without manual intervention
- Total runtime target: under 10 minutes on a standard laptop
- Comment the code explaining WHY each diagnostic matters, not just what it does
