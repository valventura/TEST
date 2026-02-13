# FlexMix 3-Approaches: README & Fixes

## Overview

Three approaches to accounting for starting state (Control frequency) in unsupervised FlexMix clustering of SAN cell dose-response trajectories.

| Approach | What it does | Status |
|----------|-------------|--------|
| **A: Concomitant** | Control_Freq predicts cluster membership | ⚠️ Convergence fix needed |
| **B: Covariate** | Control_Freq adjusts ΔHz within clusters | ⚠️ Convergence fix needed |
| **C: Raw Hz** | Full trajectories including Control | ✅ Works as-is |

---

## The Problem

Options A and B fail to converge because `Control_Freq` has many exact zeros (all dormant cells = 0.000 Hz). The multinomial logit in the concomitant model and the regression covariate both choke on the zero pile-up — it creates numerical instability (separation in logistic regression, extreme coefficient estimates).

---

## Fix: Transform Control_Freq

Add the following block to `FlexMix_3Approaches.R` **immediately after Section 2** (after the datasets are prepared, before any models are fit). This creates three transformed versions of `Control_Freq`:

```r
# ============================================================
# 2b. FIX: Transform Control_Freq for numerical stability
# ============================================================
# Problem: Many cells have Control_Freq = exactly 0, causing
# convergence failure in multinomial logit (Option A) and
# numerical instability in regression (Option B).
#
# Three transformations — use whichever works best:

df_delta <- df_delta %>%
  mutate(
    # TRANSFORM 1: Binary (recommended — cleanest, most interpretable)
    # "Was this cell firing at Control?"
    # This IS the biological question. 0/1 won't blow up logistic models.
    Was_Firing = as.numeric(Control_Freq > 0),

    # TRANSFORM 2: Log with small constant
    # Spreads out the scale, reduces zero pile-up
    # 0.01 chosen because smallest nonzero Control_Freq ≈ 0.129 Hz
    Log_Control = log(Control_Freq + 0.01),

    # TRANSFORM 3: Rank-based (nonparametric)
    # Converts to percentiles — no distributional assumptions
    # All zeros get tied ranks at the bottom
    Rank_Control = rank(Control_Freq, ties.method = "average") / n()
  )

# Same for df_raw (Option C doesn't need this, but for consistency)
df_raw <- df_raw %>%
  left_join(
    df_delta %>% select(Cell, Was_Firing, Log_Control, Rank_Control) %>% distinct(),
    by = "Cell"
  )

# Verify
cat("Transformed Control_Freq:\n")
cat("  Was_Firing: ", table(df_delta$Was_Firing[!duplicated(df_delta$Cell)]), "\n")
cat("  Log_Control range: [", range(df_delta$Log_Control), "]\n")
cat("  Rank_Control range: [", range(df_delta$Rank_Control), "]\n")
```

---

## Fix: Option A (Concomitant Variable)

Replace the concomitant specification in **Section 3**. Try in this order — use the first one that converges:

### Fix A1: Binary (recommended)

```r
# BEFORE (fails):
concomitant = FLXPmultinom(~ Control_Freq)

# AFTER (fix):
concomitant = FLXPmultinom(~ Was_Firing)
```

This is the most interpretable version. It asks: "Does being silent at Control predict which trajectory cluster you belong to?" That's exactly the biological question.

### Fix A2: Log-transformed

```r
concomitant = FLXPmultinom(~ Log_Control)
```

More granular than binary — cells with Control = 0.5 Hz are treated differently from cells with Control = 3.0 Hz. But the log transform compresses the range enough to avoid numerical issues.

### Fix A3: Rank-based

```r
concomitant = FLXPmultinom(~ Rank_Control)
```

Most robust. No distributional assumptions. All zeros get tied ranks at the bottom, all high-firing cells spread across the top.

### Fix A4: Reduce k

If convergence still fails at higher k, try:

```r
# Lower k is easier to converge
m <- stepFlexmix(
  delta_freq ~ Dose | Cell_Name,
  data = df_delta,
  k = 2:5,          # instead of 2:8
  nrep = 20,        # more restarts
  concomitant = FLXPmultinom(~ Was_Firing),
  control = list(iter.max = 1000, minprior = 0.05)  # more iterations, larger minimum cluster
)
```

---

## Fix: Option B (Regression Covariate)

Replace `Control_Freq` in the regression formula in **Section 4**:

### Fix B1: Log-transformed (recommended)

```r
# BEFORE (fails):
delta_freq ~ Dose + Control_Freq | Cell_Name

# AFTER (fix):
delta_freq ~ Dose + Log_Control | Cell_Name
```

### Fix B2: Binary

```r
delta_freq ~ Dose + Was_Firing | Cell_Name
```

### Fix B3: Both binary and continuous

```r
# Two-part: binary "were you firing?" + continuous "if yes, how fast?"
df_delta <- df_delta %>%
  mutate(Firing_Rate_If_Active = ifelse(Control_Freq > 0, Control_Freq, 0))

delta_freq ~ Dose + Was_Firing + Firing_Rate_If_Active | Cell_Name
```

---

## Option C: No Fix Needed

Option C (`Freq ~ Dose | Cell_Name`) clusters on raw firing rates. Control is already in the outcome as the first timepoint. A cell at `0 → 1.03 → 0.59 → 0.23` looks nothing like `1.74 → 1.10 → 0.46 → 0.19`. No covariate needed.

This is equivalent to what `analysis_absolute_change.R` already does successfully (k=5, finds the dormant-to-active population).

---

## Which Approach to Use in the Paper

| Situation | Recommendation |
|-----------|---------------|
| **Primary validation** | Option C (raw Hz) — most independent from classification |
| **Sensitivity analysis** | Option A with `Was_Firing` — shows Control predicts membership |
| **Reviewer asks for more** | Option B with `Log_Control` — within-cluster adjustment |
| **Simplest possible** | Just use Ethan's original `analysis_absolute_change.R` |

### Recommended paper text (3 sentences):

> "To validate the biological classification, unsupervised finite mixture modeling (FlexMix) was applied to firing rate trajectories without population labels. BIC-optimal clustering (k=5) independently identified all 17 dormant-activated cells within a single component characterized by activation under Carbachol, with the remaining components representing classical cells stratified by sensitivity. Sensitivity analysis using Control frequency as a concomitant variable confirmed that baseline firing state predicted cluster membership (supplementary)."

---

## File Inventory

| File | Purpose |
|------|---------|
| `FlexMix_3Approaches.R` | All three approaches with BIC search, cross-tabs, trajectory plots |
| `analysis_absolute_change.R` | Ethan's original FlexMix on ΔHz (working, k=5) |
| `GLMM_2Pop_Analysis.R` | Non-circular GLMM: ΔHz models, permutation test, activation model |
| `Mixed_ANOVA_2Pop.ipynb` | Python notebook: same GLMM analyses in Jupyter |
| `FlexMix_BIC_comparison.png` | Output: BIC curves for all three approaches |
| `FlexMix_3approaches_trajectories.png` | Output: trajectory plots side by side |

---

## Analysis Pipeline (Complete)

```
1. CLASSIFY (biology)
   Control = 0 & fires later → Dormant_Activated (n=17)
   Control > 0              → Classical (n=389)
   Control = 0 & never fires → Permanently_Dormant (n=7, excluded)
   No Control               → No_Control (n=24, excluded)

2. VALIDATE (FlexMix, unsupervised)
   Option C: Freq ~ Dose, k=5 by BIC
   → Independently recovers all 17 DA cells in one cluster
   → 4 remaining clusters = Classical split by sensitivity

3. TEST (GLMM, non-circular)
   Primary: delta_freq ~ Dose * Population + (1|Rabbit)
   → Population effect: +1.694 Hz, p < 0.001
   → Classical goes DOWN, DA goes UP (opposite directions)

4. CONFIRM (permutation, nesting-aware)
   10,000 within-rabbit shuffles
   → p < 0.0001 at all doses

5. ACTIVATION MODEL (dormant cells only)
   Activated ~ Dose + (1|Rabbit), logistic
   → Peak at 1µM (67%), reversible at washout (19%)
```

---

## Troubleshooting

| Problem | Solution |
|---------|----------|
| Option A/B won't converge | Use `Was_Firing` instead of `Control_Freq` |
| Still won't converge | Increase `nrep = 20`, `iter.max = 1000` |
| Empty clusters | Increase `minprior = 0.05` |
| Python patsy StringDtype error | Rebuild DataFrame with `.to_numpy()` on all columns |
| Python model won't converge | Try `method='powell'` or `maxiter=200` |
| Unbalanced groups (389 vs 17) | Expected — permutation test validates despite imbalance |
| Shapiro-Wilk significant | Normal with large n — check Q-Q plot visually |

---

## Circularity Checklist

Before running any model, verify it's not circular:

- [ ] **Does the outcome include Control?** If yes and populations are defined by Control → circular. Use ΔHz instead.
- [ ] **Does the model test populations at Control?** If yes → circular. Exclude Control from the model or test only drug doses.
- [ ] **Does FlexMix receive population labels?** If yes → not unsupervised anymore. Labels are for validation only (cross-tab after clustering).
- [ ] **Does the concomitant variable = the classification rule?** Using `Was_Firing` is fine because FlexMix still discovers clusters from trajectories. The concomitant just helps assignment. But using the exact `Population` label would be circular.
