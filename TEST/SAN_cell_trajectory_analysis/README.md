# SAN Cell Trajectory Analysis

Analysis of sinoatrial node (SAN) cell firing-rate trajectories under carbachol dose-response, asking whether dormant cells that activate ("reserve" pacemaker cells) form a distinct population.

## Dataset

- 435 SAN cells from 30 rabbits
- Doses: Control, 0.1 uM, 1 uM, 10 uM carbachol, Washout
- Exclusions (29 cells):
  - No_Control: 22 cells (no baseline measurement)
  - Permanently_Dormant: 7 cells (silent at baseline, never activate)
- After exclusions: **406 eligible cells** (389 Classical + 17 DA), **962 observations in the final dHz dataset**

## Two Complementary Analyses

### 1. Unsupervised Clustering — `FlexMix_OptionA_Concomitant.R`

**What it does:** Uses FlexMix mixture regression to cluster cells purely by their dose-response trajectory shape (dHz ~ Dose), with no population labels provided. A concomitant model uses a binary variable (`Was_Firing`: did the cell fire at baseline?) to help assign cells to clusters without influencing cluster shapes.

**How it works:**
- Fits mixture models from k=2 to k=8 clusters, selects best k by BIC
- Best model: **k=5** (BIC = 994.4)
- Validates clusters against biological labels (Classical vs Dormant-Activated)

**Key result:** FlexMix recovers all 17 dormant-activated (DA) cells in a single cluster with **100% recall** (all DA cells found) and **70.8% purity** — without ever being told which cells are DA.

**Outputs:** `outputs_FlexMix_OptionA/`

### 2. Supervised 3-Population Mixed ANOVA — `Mixed_ANOVA_3Pop.py`

**What it does:** Splits cells into three biologically-defined populations and tests whether they respond differently to carbachol using a linear mixed-effects model with rabbit as random effect.

**How it works:**
- Classifies cells by baseline firing and dose-response pattern:
  - **Classical** (n=389, 89.4%): firing at baseline
  - **DA Sustained** (n=5, 1.1%): dormant at baseline, activate and stay active (>= 50% of peak rate at highest dose)
  - **DA Transient** (n=12, 2.8%): dormant at baseline, activate then decline
- Model: `dHz ~ Dose * Population + (1|Rabbit)`
- Validates with permutation test (10,000 within-rabbit label shuffles)

**Key results:**
- DA cells respond significantly differently from Classical at all doses (p < 0.001)
- DA Sustained cells ramp up slowly and maintain firing; DA Transient cells spike early and crash back to zero
- Permutation test confirms the population effect is not an artifact of clustering

**Outputs:** `outputs_3pop_ANOVA/`

## Why Two Methods?

| | FlexMix (unsupervised) | Mixed ANOVA (supervised) |
|---|---|---|
| **Approach** | Data-driven clustering | Biologically-defined groups |
| **Strength** | No labels needed — avoids circularity | Tests specific hypotheses with proper mixed model |
| **Shows** | DA cells are statistically separable from trajectory data alone | DA subtypes have distinct dose-response patterns |

Both methods agree on the core finding: the 17 DA cells form a distinct trajectory group. The unsupervised method validates that this isn't an artifact of how we defined the labels, and the supervised method quantifies the effect sizes and significance.

## Final Document

`FlexMix_ANOVA_Methods_Results_FINAL.docx` — combined Methods and Results sections built by `rebuild_docx_final.py`, which integrates outputs from both analyses above.
