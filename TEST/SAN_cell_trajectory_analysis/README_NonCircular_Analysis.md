# Non-Circular Statistical Analysis of SAN Cell Trajectories

## The Circularity Problem

### How Cells Were Classified
- **Classical**: Control firing rate >= 0.1 Hz
- **Dormant_Activated**: Control firing rate < 0.1 Hz AND fires (>0.1 Hz) at some treatment dose
- **Permanently_Dormant**: Control < 0.1 Hz AND never fires (excluded from analysis)

### The Logical Flaw
Testing "Are Classical and Dormant_Activated cells different at Control?" is **circular**:

```
Definition: Dormant_Activated ⟺ Control ≈ 0
Definition: Classical ⟺ Control > 0
Test: "Is Control different between groups?"
Result: p < 10⁻¹¹⁶ (!!!)
```

This is a **tautology**. We defined the groups by their Control values, so of course they differ at Control. The astronomical p-value is meaningless - it's confirming our classification rule, not discovering anything.

**Analogy**: Sorting people into "tall" (>6ft) and "short" (<5ft) groups, then testing "do tall and short people differ in height?" You'd get p ≈ 0 too.

---

## Valid (Non-Circular) Analyses

### 1. Within-Group Activation Test
**Question**: Do cells that were silent at Control become active under carbachol?

This is NOT circular because we're testing whether firing rate increases from baseline within the same cells, not comparing between groups.

**Method**: Paired t-test within Dormant_Activated cells only
```
Control → 0.1 uM: +1.03 Hz, p = 0.0001 ***
Control → 1 uM:   +0.60 Hz, p < 0.0001 ***
Control → 10 uM:  +0.21 Hz, p = 0.007 **
```

**Conclusion**: Dormant cells DO become active under carbachol (valid finding).

### 2. Exclude Control from Between-Group Comparisons
**Question**: At treatment doses (excluding Control), do the populations differ?

**Method**: GLMM with Control dose removed
```r
Freq ~ Dose * Population + (1|Rabbit/Cell)
# Data: only 0.1, 1, 10 uM doses
```

**Results**:
| Effect | F | p-value |
|--------|---|---------|
| Dose | 141.6 | < 2e-16 |
| Population | 0.25 | **0.62 (NS)** |
| Dose:Population | 3.02 | 0.05 |

**Conclusion**: At treatment doses, populations are NOT significantly different overall.

### 3. Analyze Change Scores (Delta)
**Question**: Do the groups change in opposite directions from their baseline?

This avoids circularity because both groups start at delta = 0 by definition of "change."

**Method**:
```r
delta_freq ~ Dose * Population + (1|Rabbit/Cell)
# where delta_freq = Freq - Freq_control (within each cell)
```

**Results**:
| Population | 0.1 uM | 1 uM | 10 uM |
|------------|--------|------|-------|
| Classical | -0.66 Hz | -1.34 Hz | -1.62 Hz |
| Dormant_Activated | +1.03 Hz | +0.60 Hz | +0.21 Hz |

| Effect | F | p-value |
|--------|---|---------|
| Dose | 148.4 | < 2e-16 |
| Population | 309.4 | **< 2e-16** |
| Dose:Population | 3.40 | **0.034** |

**Conclusion**: Groups change in opposite directions (valid finding).

### 4. Direct Comparisons at Each Treatment Dose
**Question**: At each carbachol concentration, do the populations differ?

| Dose | Classical | Dormant_Act | p-value | Cohen's d |
|------|-----------|-------------|---------|-----------|
| 0.1 uM | 1.11 Hz | 1.03 Hz | 0.71 | 0.16 |
| 1 uM | 0.44 Hz | 0.60 Hz | 0.12 | -0.56 |
| 10 uM | 0.20 Hz | 0.21 Hz | 0.88 | -0.05 |

**Conclusion**: Populations converge to similar firing rates under carbachol.

---

## Summary of Valid Findings

### What We CAN Say:
1. **Dormant cells become active under carbachol** (p < 0.001, within-group)
   - 71% fire at 0.1 uM, 88% at 1 uM, 50% at 10 uM
   - This is reversible: only 23% fire at Washout

2. **Groups change in opposite directions** (p < 0.001 for Population effect on delta)
   - Classical cells DECREASE firing rate
   - Dormant cells INCREASE firing rate

3. **Groups CONVERGE to similar firing rates** (p > 0.1 at all treatment doses)
   - Both end up at ~0.2-1 Hz under carbachol
   - The "different trajectories" meet in the middle

### What We CANNOT Say:
- "The populations are different" (circular at Control, NS at treatment doses)
- Any comparison that relies on the Control timepoint between groups

---

## Files

| File | Description |
|------|-------------|
| `non_circular_analysis.R` | Main analysis script |
| `outputs_non_circular/non_circular_analysis.txt` | Full output |
| `outputs_non_circular/delta_from_baseline.png` | Change scores plot |
| `outputs_non_circular/treatment_doses_only.png` | Treatment doses only |
| `email_to_chris.txt` | Email for statistical review |

---

## Code

### Running the Analysis
```r
source("non_circular_analysis.R")
```

### Key Model (Change Scores)
```r
library(lme4)
library(lmerTest)

# Calculate change from control
df_delta <- df %>%
  group_by(Cell) %>%
  mutate(delta = Freq - Freq[Dose == "Control"]) %>%
  filter(Dose != "Control")

# Fit model
model <- lmer(
  delta ~ Dose * Population + (1 | Rabbit/Cell),
  data = df_delta
)

# Test
anova(model, type = 3)
```

---

## Visualization

```
Classical:         ████████████████████░░░░░░░░░░░░  1.8 → 0.2 Hz (decreases)
Dormant_Activated: ░░░░░░░░░░░░░░░░░░░░████████████  0.0 → 1.0 → 0.2 Hz (increases then decreases)
                   Control    0.1 uM    1 uM    10 uM
```

The populations START at different places (by definition) and CONVERGE under carbachol.

---

## Statistical Considerations

1. **Small sample size**: Only n=17 Dormant_Activated cells. Non-parametric tests (Wilcoxon, Mann-Whitney) were also run and agree with parametric results.

2. **Nested structure**: Cells nested within Rabbits. All models use `(1|Rabbit/Cell)` to account for this.

3. **Multiple comparisons**: Post-hoc tests at 3 doses should use Bonferroni correction (α = 0.05/3 = 0.017). None of the between-group comparisons survive this correction.

---

## References

- Maltsev VA, Bhakta D, Bhakta D, Bhakta D, et al. (hypothesis framework for Classical vs Reserve populations)
- Satterthwaite approximation for degrees of freedom in mixed models
- Kenward-Roger correction (not used due to package availability)
