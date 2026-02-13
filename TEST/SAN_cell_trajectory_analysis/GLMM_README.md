# GLMM Analysis: SAN Cell Two-Population Model
## README

---

## What This Script Does

This R script runs **Generalized Linear Mixed Models (GLMMs)** to statistically
test whether two biologically-defined populations of sinoatrial node (SAN) cells
respond differently to Carbachol.

The two populations (per Victor Maltsev's framework, email 2/12/2026):
- **Classical** — cells active at baseline that decline with increasing Carbachol
- **Dormant-Activated** — cells silent at baseline (0 Hz) that begin firing under Carbachol

A third group, **Permanently Dormant** (7 cells, silent at all doses), exists but is
excluded from the GLMM because they have zero variance — there is no trajectory to model.

---

## Why GLMM and Not ANOVA?

Regular ANOVA assumes each observation is independent. Our data violates this:
multiple cells come from the same rabbit. Cells from the same rabbit may be more
similar to each other than cells from different rabbits. The GLMM handles this with
a **random intercept for Rabbit**: `+ (1 | Rabbit)`. This accounts for the
non-independence without discarding data.

---

## Before You Run

### 1. Install packages (first time only)

```r
install.packages(c("lme4", "lmerTest", "emmeans", "ggplot2", "dplyr",
                    "readxl", "MuMIn", "performance"))
```

You already have lme4, lmerTest, emmeans, readxl, tidyr, and dplyr installed.
You may still need MuMIn and performance — install them if you get errors.

### 2. Update the file path (Line 24)

Change this line to match where your Excel file is:

```r
DATA_PATH <- "C:/Users/venturasubirav2/Downloads/UPDATED_calcium_analysis_long_format_CORRECTED.xlsx"
```

Use forward slashes `/` not backslashes `\`. R treats backslashes as escape characters.

### 3. Input file format

The script expects your standard long-format Excel file with columns:
- Column 1: Rabbit Number
- Column 2: Cell Name
- Column 3: Dose (Control, 0.1 uM, 1 uM, 10 uM, Washout)
- Column 4: Average Frequency (Hz)

Only the first 4 columns are used. SEM, SD, CV columns are ignored.

---

## What Each Section Does

### Section 1: Load Data
Reads the Excel file, names columns Rabbit/Cell/Dose/Freq, sets factor levels.

### Section 2: Biological Classification
Classifies every cell into one of four groups based on a simple rule:

```
Is Control frequency available?
  NO  → "No_Control" (excluded)
  YES → Is Control = 0 Hz?
          YES → Does the cell fire at ANY later dose?
                  YES → "Dormant_Activated"  ← the novel population
                  NO  → "Permanently_Dormant" (excluded from GLMM)
          NO  → "Classical"
```

No clustering model is involved. No k is chosen. The biology defines the groups.

### Section 3: Compute Absolute Change (ΔHz)
For each cell, subtracts that cell's own Control value from each dose:

```
ΔHz = Freq_at_dose - Freq_at_control
```

Negative = cell slowed down. Positive = cell sped up (or activated from zero).

We use absolute change (not % change) because Dormant-Activated cells have
Control = 0 Hz, making percentage change undefined (division by zero).

### Section 4: MODEL 1 — The Main Model

```r
Freq ~ Dose * Population + (1 | Rabbit)
```

**What it tests:** Do Classical and Dormant-Activated cells have different
dose-response trajectories?

- `Dose` = categorical (Control, 0.1µM, 1µM, 10µM). Washout excluded.
- `Population` = Classical or Dormant_Activated
- `Dose * Population` = the INTERACTION. This is the key test. If significant,
  the two populations respond differently to dose.
- `(1 | Rabbit)` = random intercept. Accounts for cells nested within rabbits.

**What to look for in the output:**
- The `Dose:Population` interaction terms. If p < 0.05, the trajectories are
  statistically different.
- The Type III ANOVA table gives an overall F-test for the interaction.
- ICC tells you what % of variance is between-rabbit vs within-rabbit.

### Section 5: Estimated Marginal Means (emmeans)

`emmeans` computes model-estimated mean firing rates at each Dose × Population
combination, adjusting for the random effect. Think of these as the "corrected"
means that account for rabbit nesting.

It also runs **pairwise contrasts**: at each dose, how different is Classical
from Dormant-Activated? With p-values and confidence intervals.

### Section 6: MODEL 2 — Direction of Change

```r
delta_freq ~ Dose * Population + (1 | Rabbit)
```

Same structure but the outcome is ΔHz (change from Control) instead of raw Hz.
This directly tests: does one population go UP while the other goes DOWN?

**What to look for:**
- The emmeans output: Classical should show negative ΔHz (declining),
  Dormant-Activated should show positive ΔHz (activating).
- The contrast: the difference between populations at each dose.

### Section 7: MODEL 2b — Separate Tests Per Dose

Runs a simpler model at each dose individually:

```r
delta_freq ~ is_DA + (1 | Rabbit)
```

This gives you one clean result per dose: "At 0.1µM, the Dormant-Activated
population changed by X Hz more than Classical (p = ...)."

Easier to report in a paper than the full interaction model.

### Section 8: MODEL 3 — Linear Trend

```r
Freq ~ Dose_rank * Population + (1 | Rabbit)
```

Dose treated as a continuous number (0, 1, 2, 3) instead of categorical.
Tests whether the **slope** differs between populations. Classical should have
a negative slope (firing decreases). Dormant-Activated should have a less
negative or positive slope (firing increases from zero).

Fewer parameters than Model 1. Useful if the dose-response is roughly linear.

### Section 9: MODEL 4 — Logistic GLMM (Activation Probability)

```r
Activated ~ Dose + (1 | Rabbit)
```

Among cells that are dormant at Control (including both Dormant-Activated and
Permanently Dormant), does the probability of activation change by dose?

This is the only model that **includes Washout**, because it tests reversibility:
do cells that activated under Carbachol return to dormancy at washout?

Output includes:
- Odds ratios (how much more/less likely to activate at each dose vs reference)
- Predicted activation probabilities at each dose
- ICC for rabbit-level clustering

### Section 10: Permutation Test

Non-parametric validation. Shuffles the Dormant-Activated labels 10,000 times
**within each rabbit** (preserving the nesting structure) and checks whether the
observed difference is larger than what you'd expect by chance.

This is the strongest evidence against the criticism that "the effect is just
driven by certain rabbits having different cells."

**What to look for:** p < 0.0001 at each dose, observed difference far outside
the null 95% CI.

### Section 11: Diagnostics

- Residuals vs fitted (should show no pattern)
- Q-Q plot (should be roughly straight)
- Histogram of residuals (should be roughly normal)
- Random effects distribution (should be roughly normal)
- Shapiro-Wilk test (formal normality test — often significant with large n,
  look at the Q-Q plot visually instead)
- Bartlett test for equal variances across populations

### Section 12: Model Comparison

AIC/BIC table across Models 1, 2, and 3. Lower = better fit.

### Section 13: Publication Figures

Generates two plots:
- Panel A: Mean trajectories (±SEM) for both populations
- Panel B: Absolute change (±95% CI) — shows opposite direction

Saved as PNG files in your working directory.

### Sections 14-15: Results Table & Summary

Formatted output of all emmeans results for copy-pasting into a paper.

---

## Key Results to Report

For the paper, the essential statistics are:

1. **Dose × Population interaction** from Model 1 (Type III ANOVA p-value)
   → "The two populations had significantly different dose-response trajectories"

2. **Emmeans contrasts** from Model 2 at each dose
   → "At 0.1µM, Dormant-Activated cells changed by +X Hz while Classical cells
   changed by -Y Hz (difference = Z Hz, 95% CI [...], p = ...)"

3. **Permutation test** p-values
   → "Within-rabbit permutation test confirmed the effect (p < 0.0001)"

4. **Activation rates** from Model 4
   → "Activation peaked at 1µM (67%) and was largely reversible at washout"

5. **ICC** from Model 1
   → "X% of variance was attributable to between-rabbit differences"

---

## What You Ran Previously vs This Script

The code you ran earlier tested pairwise transitions (Control→0.1µM, Control→1µM,
0.1µM→1µM, etc.) — asking "if a cell is dormant at dose A, does it activate at
dose B?" That analysis lumps together inherently dormant cells (Control=0) with
drug-silenced cells (became 0 at higher doses).

This script is different. It classifies cells ONCE based on their Control value,
then tracks their entire trajectory. It directly tests Victor's hypothesis:
dormant-activated cells are a distinct biological population that responds in the
opposite direction from classical cells.

Both analyses are valid. The pairwise transition model (what you ran) is useful
for supplementary analysis. The 2-population GLMM (this script) is the main result.

---

## Troubleshooting

**"could not find function glmer"**
→ Run `library(lme4)` first. Make sure the package installed without errors.

**"Error: '\U' used without hex digits"**
→ Use forward slashes in file paths: `"C:/Users/..."` not `"C:\Users\..."`

**Model convergence warnings**
→ Usually fine for simple random intercept models. If you see "failed to converge",
the results are likely still valid. Add `control = lmerControl(optimizer = "bobyqa")`
to the lmer call.

**"boundary (singular) fit"**
→ Means the random effect variance is estimated at zero. The rabbit effect is
negligible for that particular model. Results are still interpretable.

**MuMIn or performance not found**
→ Run: `install.packages(c("MuMIn", "performance"))`
→ Or comment out those lines — they're for ICC and R-squared, not essential.

**Plots tab disabled (RStudio warning)**
→ Your RStudio version is older than your R version. Plots still save to files
via ggsave(). Or update RStudio from https://posit.co/downloads/
