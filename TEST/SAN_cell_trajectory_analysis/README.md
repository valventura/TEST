# SAN Cell Trajectory Analysis

Analysis of sinoatrial node (SAN) cell firing-rate trajectories under carbachol dose-response, asking whether dormant cells that activate ("reserve" pacemaker cells) form a distinct population.

## Dataset

- 435 SAN cells from 30 rabbits
- Doses: Control, 0.1 uM, 1 uM, 10 uM carbachol, Washout
- Exclusions (29 cells):
  - No_Control: 22 cells (no baseline measurement)
  - Permanently_Dormant: 7 cells (silent at baseline, never activate)

## Key Finding: Expanded DA Population (n=24)

The original analysis identified 17 cells with Control = 0 as "Dormant-Activated" (DA). However, FlexMix unsupervised clustering identified **7 additional Classical cells** that have DA-like trajectories (low baseline + activation pattern). These cells were assigned to the DA cluster with **>97% posterior probability**.

### The 7 "Functionally DA" Cells

| Cell | Control (Hz) | FlexMix Posterior | Pattern |
|------|-------------|-------------------|---------|
| 2025_09_17_1 | 0.455 | 100% | +273% at 0.1uM |
| 2025_06_04_13 | 0.433 | 100% | +236% at 0.1uM |
| 2025_12_03_1 | 0.437 | 100% | +199% at 0.1uM |
| 2024_10_24_1 | 0.487 | 100% | +137% at 0.1uM |
| 2024_12_12_19 | 0.129 | 100% | +12% at 0.1uM |
| 2025_05_28_4 | 0.774 | 99.6% | +87% at 0.1uM |
| 2024_10_24_7 | 0.999 | 97.8% | +7% at 0.1uM |

**Average baseline: 0.53 Hz** (vs 1.78 Hz for typical Classical cells)

### Validation: FlexMix WITHOUT Concomitant Variable

To validate that these cells are genuinely DA-like, we ran FlexMix using **only trajectory shape** (delta_freq ~ Dose) with no information about initial firing state:

- **24/24 DA cells recovered (100%)** — all True DA + Functional DA
- **+2 additional Classical cells** identified with DA-like trajectories
- **Purity: 92.3%**
- **Best k = 6 clusters**

This confirms that the 24 DA cells have statistically distinct trajectories that can be identified from trajectory shape alone.

## Three Complementary Analyses

### 1. Unsupervised Clustering with Concomitant — `FlexMix_OptionA_Concomitant.R`

**What it does:** Uses FlexMix mixture regression to cluster cells by trajectory shape (dHz ~ Dose). A concomitant model uses `Was_Firing` (binary) to help assign cells to clusters.

- Best model: **k=5** (BIC = 994.4)
- **24 cells in DA cluster** (17 True DA + 7 Functional DA)
- Purity: 70.8% | Recall: 100%

**Outputs:** `outputs_FlexMix_OptionA/`

### 2. Unsupervised Clustering WITHOUT Concomitant — `FlexMix_NoConcomitant_v2.R`

**What it does:** Pure trajectory-based clustering with NO initial state information.

- Best model: **k=6** (BIC = 1071.0)
- **26 cells in DA cluster** (24 DA + 2 Classical)
- Purity: 92.3% | Recall: 100%

**Outputs:** `outputs_FlexMix_NoConcomitant/`

### 3. Supervised 3-Population Mixed ANOVA — `Mixed_ANOVA_3Pop_24cells.py`

**What it does:** Tests whether the 3 populations respond differently using a linear mixed-effects model with rabbit as random effect.

**Populations (expanded definition, n=24 DA):**
- **Classical** (n=382): firing at baseline, typical response
- **DA Sustained** (n=7, 2 Functional DA): dormant/low baseline, activate and stay active
- **DA Transient** (n=17, 5 Functional DA): dormant/low baseline, activate then decline

**Key results:**
- All populations significantly different at all doses (p < 0.001)
- DA Sustained retain 70% of peak at 10uM; DA Transient retain only 10%
- Dose × Population interaction: p = 0.002 (distinct trajectories)
- Permutation tests: all p < 0.0001

**Outputs:** `outputs_3pop_ANOVA_24cells/`

## Summary Table

| Analysis | DA Cells | Method | Key Finding |
|----------|----------|--------|-------------|
| FlexMix + Concomitant | 24 | Unsupervised | 100% recall, 70.8% purity |
| FlexMix (trajectory only) | 24 (+2) | Unsupervised | 100% recall, 92.3% purity |
| Mixed ANOVA | 24 | Supervised | p < 0.001, distinct trajectories |

## Conclusion

Both unsupervised and supervised methods converge on a **24-cell DA population** (17 True DA + 7 Functionally DA). The 7 additional cells were identified by FlexMix with >97% posterior probability and have average baseline 3.4× lower than typical Classical cells. Pure trajectory-based clustering (no initial state info) recovers all 24 cells with 100% recall.

## Output Files

- `outputs_FlexMix_OptionA/` — FlexMix with concomitant model
- `outputs_FlexMix_NoConcomitant/` — FlexMix without concomitant (validation)
- `outputs_3pop_ANOVA_24cells/` — Mixed ANOVA with 24 DA cells
- `FlexMix_ANOVA_Methods_Results_FINAL.docx` — Combined Methods and Results for publication
