# SAN Cell Trajectory Analysis: Methods and Code Logic

## Overview

This document describes the statistical methods used to identify and characterize two distinct populations of sinoatrial node (SAN) cells based on their response to carbachol:

1. **Classical cells**: Active at baseline, firing rate decreases with carbachol
2. **Dormant-Activated cells**: Silent/dormant at baseline, become active with carbachol

Two complementary analytical approaches are used:
- **FlexMix Mixture Modeling** (`analysis_absolute_change.R`) - Data-driven clustering
- **GLMM Analysis** (`GLMM_2Pop_Analysis.R`) - Hypothesis-driven statistical testing

---

## Part 1: Absolute Change Analysis (FlexMix)

### File: `analysis_absolute_change.R`

### Purpose
Use finite mixture modeling to discover cell populations based on their dose-response trajectories, without pre-specifying the number or nature of populations.

### Why Absolute Change (Not Percent Change)?

**Critical Issue**: Dormant cells have 0 Hz firing rate at control.

| Method | Formula | Problem with Dormant Cells |
|--------|---------|---------------------------|
| Percent Change | `(Dose - Control) / Control * 100` | Division by zero when Control = 0 |
| **Absolute Change** | `Dose - Control` | Works perfectly: `X - 0 = X` |

**Example**:
- Dormant cell: Control = 0 Hz, at 1µM = 1.5 Hz
- Percent change: `(1.5 - 0) / 0 = undefined` (cell excluded!)
- Absolute change: `1.5 - 0 = +1.5 Hz` (cell included, shows activation)

### Step-by-Step Logic

#### Step 1: Load and Prepare Data
```r
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
```
Input columns: `Rabbit Number`, `Cell Name`, `Dose`, `Average (Hz)`

#### Step 2: Calculate Absolute Change
```r
df_with_control <- df %>%
  filter(Dose != "Washout") %>%
  group_by(`Rabbit Number`, `Cell Name`) %>%
  mutate(
    control_hz = `Average (Hz)`[Dose == "Control"],
    `Absolute Change (Hz)` = `Average (Hz)` - control_hz
  )
```

**What this does**:
- For each cell, finds its Control (baseline) frequency
- Subtracts Control from each dose to get the change
- Negative values = cell slowed down
- Positive values = cell sped up (or activated from dormancy)

#### Step 3: Identify Dormant-to-Active Cells
```r
dormant_to_active <- temp %>%
  group_by(`Cell Name`) %>%
  summarize(
    control_hz = first(control_hz),
    max_hz = max(`Average (Hz)`, na.rm = TRUE)
  ) %>%
  filter(control_hz < 0.5, max_hz > 1.0)
```

**Classification criteria**:
- `control_hz < 0.5`: Cell is "dormant" at baseline (barely firing or silent)
- `max_hz > 1.0`: Cell achieves meaningful firing at some dose
- Both conditions = **Dormant-to-Active** (the novel population)

#### Step 4: FlexMix Mixture Modeling
```r
linear_model <- stepFlexmix(
  `Absolute Change (Hz)` ~ Dose | `Cell Name`,
  data = temp,
  k = 1:10,      # Test 1 to 10 clusters
  nrep = 5,      # 5 random starts per k
  verbose = TRUE
)
```

**What FlexMix does**:
1. Fits a regression model for each hypothetical cluster
2. Each cluster has its own intercept and dose coefficients
3. Assigns cells to clusters based on posterior probabilities
4. Tests multiple values of k (number of clusters)
5. Uses BIC to select optimal k

**Model formula breakdown**:
- `Absolute Change (Hz) ~ Dose`: Predict change from dose
- `| Cell Name`: Group observations by cell (repeated measures)
- Result: Different cell populations have different dose-response slopes

#### Step 5: Select Optimal Number of Populations
```r
bic_values <- BIC(linear_model)
k_best <- which.min(bic_values)
final_model <- getModel(linear_model, which = k_best)
```

BIC (Bayesian Information Criterion) balances model fit against complexity. Lower = better.

#### Step 6: Extract Results
```r
# Posterior probabilities (how strongly each cell belongs to each cluster)
post_probs <- posterior(final_model)

# Hard assignment (which cluster each cell belongs to)
clusters(final_model)

# Model parameters (intercept and slopes for each population)
parameters(final_model)
```

### Output Interpretation

**Model Parameters** (from actual analysis):
```
                     Comp.1     Comp.2     Comp.3     Comp.4     Comp.5
coef.(Intercept) -0.311     -0.617      0.676     -1.634     -0.881
coef.Dose1 uM    -0.557     -0.722     -0.448     -0.268     -0.956
coef.Dose10 uM   -0.822     -0.985     -0.667     -0.569     -1.280
```

**Reading the parameters**:
- Intercept = predicted change at 0.1µM (reference dose)
- `Comp.3` has **positive intercept (+0.676)** = cells that INCREASE activity
- All other components have negative intercepts = cells that DECREASE activity
- `Comp.3` contains 41.9% of the dormant-to-active cells

---

## Part 2: GLMM Analysis (Hypothesis Testing)

### File: `GLMM_2Pop_Analysis.R`

### Purpose
Statistically test whether biologically-defined populations (Classical vs Dormant-Activated) have significantly different dose-response trajectories.

### Why GLMM (Not Regular ANOVA)?

**Problem**: Multiple cells come from the same rabbit. Cells from the same rabbit may be correlated.

**Solution**: Generalized Linear Mixed Model with random intercept for Rabbit.

```r
Freq ~ Dose * Population + (1 | Rabbit)
```

- `(1 | Rabbit)` = random intercept that accounts for rabbit-to-rabbit variation
- Properly handles the nested structure (cells within rabbits)

### Step-by-Step Logic

#### Step 1: Biological Classification
```r
DORMANT_THRESHOLD <- 0.1  # Hz

classify <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]], row[["Washout"]]))
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) return("Dormant_Activated")
    else return("Permanently_Dormant")
  }
  return("Classical")
}
```

**Classification decision tree**:
```
Is Control frequency available?
  NO  --> "No_Control" (excluded)
  YES --> Is Control < 0.1 Hz?
          YES --> Does cell fire at ANY later dose?
                  YES --> "Dormant_Activated"  <-- THE NOVEL POPULATION
                  NO  --> "Permanently_Dormant" (excluded - no trajectory)
          NO  --> "Classical"
```

**Key difference from FlexMix**: Classification is based on biology (Control Hz), not statistical clustering.

#### Step 2: Compute Absolute Change
```r
ctrl_vals <- df_model %>%
  filter(Dose == "Control") %>%
  select(Cell, Freq_ctrl = Freq)

df_model <- df_model %>%
  left_join(ctrl_vals, by = "Cell") %>%
  mutate(delta_freq = Freq - Freq_ctrl)
```

Same logic as FlexMix analysis - subtract each cell's own control value.

#### Step 3: Model 1 - Main Interaction Test
```r
model1 <- lmer(
  Freq ~ Dose * Population + (1 | Rabbit),
  data = df_dose4,
  REML = TRUE
)
```

**What this tests**:
- `Dose`: Do firing rates change across doses? (yes, obviously)
- `Population`: Do populations differ overall? (yes)
- `Dose * Population`: **THE KEY TEST** - Do populations respond DIFFERENTLY to dose?

**Interpretation of significant interaction (p < 2.2e-16)**:
The two populations have statistically different dose-response curves.

#### Step 4: Model 2 - Direction of Change
```r
model2 <- lmer(
  delta_freq ~ Dose * Population + (1 | Rabbit),
  data = df_change,
  REML = TRUE
)
```

Uses absolute change (ΔHz) as outcome. Directly tests: does one population go UP while the other goes DOWN?

#### Step 5: Model 2b - Simple Contrasts Per Dose
```r
for (d in c("0.1 uM", "1 uM", "10 uM")) {
  m <- lmer(delta_freq ~ is_DA + (1 | Rabbit), data = sub)
}
```

At each dose separately, asks: "How different are the two populations?"

**Example output**:
```
0.1 uM:
  Classical mean ΔHz:     -0.650 Hz  (decreasing)
  Dormant_Activated ΔHz:  +1.032 Hz  (increasing!)
  Difference:             +1.681 Hz
  p = 1.62e-35
```

#### Step 6: Model 4 - Activation Probability (Logistic GLMM)
```r
model4 <- glmer(
  Activated ~ Dose + (1 | Rabbit),
  data = act_long,
  family = binomial(link = "logit")
)
```

Among dormant cells only: What's the probability of activation at each dose?

**Results**:
| Dose | Activation Probability |
|------|----------------------|
| 0.1 µM | 55% |
| 1 µM | **67% (peak)** |
| 10 µM | 43% |
| Washout | 19% (reversible!) |

#### Step 7: Permutation Test (Validation)
```r
for (i in 1:10000) {
  # Shuffle DA labels WITHIN each rabbit
  for (r in unique(shuffled$Rabbit)) {
    idx <- which(shuffled$Rabbit == r)
    shuffled$is_DA[idx] <- sample(shuffled$is_DA[idx])
  }
  # Compute difference under null
}
```

**Why within-rabbit shuffling?**
- Preserves the nested structure
- Tests: "Could this effect just be due to certain rabbits having different cells?"
- Result: p < 0.0001 at all doses - effect is real, not a rabbit artifact

---

## Part 3: GLMM Trajectories Plot Generation

### File: `GLMM_2Pop_Analysis.R`, Section 13

### How `GLMM_trajectories.png` Is Created

#### Step 1: Summarize Data by Population and Dose
```r
plot_data <- df_model %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  group_by(Population, Dose) %>%
  summarise(
    mean_freq = mean(Freq, na.rm = TRUE),
    se_freq = sd(Freq, na.rm = TRUE) / sqrt(n()),
    .groups = "drop"
  ) %>%
  mutate(Dose_num = as.numeric(Dose) - 1)
```

**What this creates**:
| Population | Dose | mean_freq | se_freq | Dose_num |
|-----------|------|-----------|---------|----------|
| Classical | Control | 1.76 | 0.03 | 0 |
| Classical | 0.1 uM | 1.11 | 0.04 | 1 |
| ... | ... | ... | ... | ... |
| Dormant_Activated | Control | 0.005 | 0.10 | 0 |
| Dormant_Activated | 0.1 uM | 1.03 | 0.10 | 1 |

- `mean_freq`: Average firing rate across all cells in that group
- `se_freq`: Standard error = SD / sqrt(n) for error bars
- `Dose_num`: Numeric version of dose for x-axis positioning

#### Step 2: Build the ggplot
```r
p_traj <- ggplot(plot_data, aes(x = Dose_num, y = mean_freq, color = Population)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = mean_freq - se_freq, ymax = mean_freq + se_freq),
                width = 0.1, linewidth = 0.8) +
  scale_x_continuous(breaks = 0:3, labels = c("Control", "0.1µM", "1µM", "10µM")) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  labs(x = "Dose", y = "Firing Rate (Hz)", title = "A. Mean Trajectories (±SEM)") +
  theme_minimal(base_size = 12) +
  theme(legend.position = "top")
```

**Layer-by-layer breakdown**:

1. `ggplot(plot_data, aes(x = Dose_num, y = mean_freq, color = Population))`
   - Initialize plot with x = dose (numeric), y = mean firing rate
   - Color by population (Classical = blue, Dormant_Activated = red)

2. `geom_line(linewidth = 1.2)`
   - Connect points with lines (one line per population)
   - Shows the trajectory shape

3. `geom_point(size = 3)`
   - Add points at each dose
   - Makes individual data points visible

4. `geom_errorbar(aes(ymin = mean_freq - se_freq, ymax = mean_freq + se_freq))`
   - Add error bars showing ±1 SEM (standard error of mean)
   - Shows uncertainty in the mean estimate

5. `scale_x_continuous(breaks = 0:3, labels = c("Control", "0.1µM", "1µM", "10µM"))`
   - Replace numeric x-axis (0,1,2,3) with dose labels

6. `scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C"))`
   - Blue (#3498DB) for Classical
   - Red (#E74C3C) for Dormant_Activated

#### Step 3: Save the Plot
```r
ggsave(file.path(OUTPUT_DIR, "GLMM_trajectories.png"), p_traj,
       width = 7, height = 5, dpi = 300)
```

### Visual Interpretation of the Plot

```
Firing Rate (Hz)
     |
 2.0 |  o----o                          Classical (blue)
     |       \                           starts HIGH
 1.5 |        \                          decreases with dose
     |         \
 1.0 |          o----o----o             Dormant_Activated (red)
     |         /                         starts at ~0
 0.5 |        /                          INCREASES to ~1 Hz
     |       /                           then stabilizes
 0.0 | o----o
     |________________________
       Ctrl  0.1   1    10 µM
```

**Key visual features**:
- **Classical** (blue): Starts high (~1.76 Hz), decreases monotonically
- **Dormant_Activated** (red): Starts near zero, INCREASES at 0.1µM, peaks at 1µM
- **Crossing point**: Around 0.1-1µM, populations converge
- **Error bars**: SEM shows precision of mean estimates

---

## Comparison: FlexMix vs GLMM

| Aspect | FlexMix (Absolute Change) | GLMM (2-Population) |
|--------|--------------------------|---------------------|
| **Approach** | Data-driven clustering | Hypothesis testing |
| **Classification** | Statistical (posterior probabilities) | Biological (Control Hz threshold) |
| **Number of populations** | Determined by BIC (found k=5) | Pre-specified (2) |
| **Accounts for rabbit nesting** | No (via `\| Cell`) | Yes (via `(1\|Rabbit)`) |
| **Main output** | Cluster assignments + parameters | p-values + effect sizes |
| **Best for** | Discovery / exploration | Confirmatory testing |

### When to Use Which

- **FlexMix**: "How many distinct response patterns exist in my data?"
- **GLMM**: "Do these two biologically-defined populations differ significantly?"

Both methods confirm the same key finding: **Dormant-activated cells respond in the opposite direction from classical cells**.

---

## Output Files Summary

### FlexMix Analysis (`outputs_absolute_change/`)
| File | Description |
|------|-------------|
| 01_raw_trajectories.png | All cell trajectories |
| 01b_trajectories_by_type.png | Trajectories colored by dormant/active |
| 02-04_*_plot.png | Model selection (AIC, BIC, ICL) |
| 05_population_trajectories.png | Fitted cluster trajectories |
| posteriors_absolute_change.csv | Cell-level posterior probabilities |

### GLMM Analysis (`outputs_GLMM/`)
| File | Description |
|------|-------------|
| GLMM_trajectories.png | Mean trajectories ±SEM by population |
| GLMM_absolute_change.png | Mean ΔHz ±95% CI by population |
| GLMM_diagnostics.png | Residual plots, Q-Q plot |
| GLMM_analysis_output.txt | Complete statistical output |

---

*Document created: February 13, 2026*
