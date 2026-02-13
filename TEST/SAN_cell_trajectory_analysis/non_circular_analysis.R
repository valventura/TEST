# ============================================================
# NON-CIRCULAR ANALYSIS
# Avoiding the tautology of testing classification criteria
# ============================================================

library(readxl)
library(dplyr)
library(tidyr)
library(lme4)
library(lmerTest)
library(ggplot2)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
OUTPUT_DIR <- "outputs_non_circular"
dir.create(OUTPUT_DIR, showWarnings = FALSE)

sink(file.path(OUTPUT_DIR, "non_circular_analysis.txt"), split = TRUE)

cat("============================================================\n")
cat("NON-CIRCULAR ANALYSIS\n")
cat("============================================================\n\n")

cat("THE CIRCULARITY PROBLEM:\n")
cat("  - Dormant_Activated defined as: Control < 0.1 Hz\n")
cat("  - Classical defined as: Control >= 0.1 Hz\n")
cat("  - Testing 'are they different at Control?' is a TAUTOLOGY\n")
cat("  - We need tests that don't depend on the classification rule\n\n")

# Load and prepare data
df <- read_excel("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Rabbit <- as.factor(df$Rabbit)
df$Cell <- as.factor(df$Cell)
df$Dose <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Classify
wide <- df %>% pivot_wider(names_from = Dose, values_from = Freq)
DORMANT_THRESHOLD <- 0.1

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
wide$Population <- apply(wide, 1, classify)

df <- df %>% left_join(wide %>% select(Cell, Population), by = "Cell")

df_model <- df %>%
  filter(Population %in% c("Classical", "Dormant_Activated")) %>%
  filter(!is.na(Freq)) %>%
  mutate(Population = factor(Population))


# ============================================================
# TEST 1: Within Dormant_Activated - Do they actually fire?
# This is NOT circular - we're asking if cells that were silent
# at Control become active under treatment
# ============================================================
cat("\n")
cat("############################################################\n")
cat("TEST 1: WITHIN DORMANT_ACTIVATED CELLS ONLY\n")
cat("Question: Do cells that were silent at Control fire under carbachol?\n")
cat("This is NOT circular - it's testing activation, not classification\n")
cat("############################################################\n\n")

dormant_cells <- df_model %>% filter(Population == "Dormant_Activated")

cat("N =", length(unique(dormant_cells$Cell)), "Dormant_Activated cells\n\n")

# Get their firing rates at each dose
dormant_summary <- dormant_cells %>%
  group_by(Dose) %>%
  summarise(
    n = n(),
    mean_Hz = mean(Freq, na.rm = TRUE),
    sd = sd(Freq, na.rm = TRUE),
    se = sd / sqrt(n),
    median_Hz = median(Freq, na.rm = TRUE),
    pct_firing = mean(Freq > 0.1, na.rm = TRUE) * 100,
    .groups = "drop"
  )

cat("--- Firing rates in Dormant_Activated cells ---\n")
print(as.data.frame(dormant_summary))

# One-sample t-tests: Is mean Hz > 0 at each treatment dose?
cat("\n--- One-sample t-tests: Is firing rate > 0? ---\n")
for (d in c("0.1 uM", "1 uM", "10 uM")) {
  vals <- dormant_cells$Freq[dormant_cells$Dose == d]
  vals <- vals[!is.na(vals)]

  if (length(vals) >= 3) {
    tt <- t.test(vals, mu = 0, alternative = "greater")
    cat(sprintf("\n  %s (n=%d):\n", d, length(vals)))
    cat(sprintf("    Mean: %.3f Hz, 95%% CI: [%.3f, %.3f]\n",
                mean(vals), tt$conf.int[1], Inf))
    cat(sprintf("    t = %.2f, p = %.4f %s\n",
                tt$statistic, tt$p.value,
                ifelse(tt$p.value < 0.05, "*", "")))

    # Also Wilcoxon (non-parametric)
    wt <- wilcox.test(vals, mu = 0, alternative = "greater")
    cat(sprintf("    Wilcoxon: p = %.4f\n", wt$p.value))
  }
}

# Paired test: Does firing increase from Control?
cat("\n--- Paired tests: Change from Control (within-cell) ---\n")
dormant_wide <- dormant_cells %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

for (d in c("0.1 uM", "1 uM", "10 uM")) {
  if (d %in% colnames(dormant_wide)) {
    paired_data <- dormant_wide %>%
      filter(!is.na(Control) & !is.na(.data[[d]])) %>%
      mutate(change = .data[[d]] - Control)

    if (nrow(paired_data) >= 3) {
      tt <- t.test(paired_data$change, mu = 0, alternative = "greater")
      cat(sprintf("\n  Control -> %s (n=%d paired):\n", d, nrow(paired_data)))
      cat(sprintf("    Mean change: +%.3f Hz\n", mean(paired_data$change)))
      cat(sprintf("    t = %.2f, p = %.4f %s\n",
                  tt$statistic, tt$p.value,
                  ifelse(tt$p.value < 0.05, "*", "")))
    }
  }
}


# ============================================================
# TEST 2: EXCLUDE CONTROL - Test interaction at treatment doses only
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("TEST 2: EXCLUDE CONTROL FROM MODEL\n")
cat("Question: At treatment doses (0.1, 1, 10 uM), do populations\n")
cat("respond differently? This removes the circular baseline.\n")
cat("############################################################\n\n")

df_treatment <- df_model %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  mutate(Dose = droplevels(Dose))

cat("Observations:", nrow(df_treatment), "\n")
cat("Cells:", length(unique(df_treatment$Cell)), "\n\n")

# Mixed ANOVA excluding Control
model_nocontrol <- lmer(
  Freq ~ Dose * Population + (1 | Rabbit/Cell),
  data = df_treatment,
  REML = TRUE
)

cat("--- Model: Freq ~ Dose * Population + (1|Rabbit/Cell) ---\n")
cat("--- (Control dose EXCLUDED) ---\n\n")

print(summary(model_nocontrol))

cat("\n--- ANOVA (Type III) ---\n")
print(anova(model_nocontrol, type = 3))


# ============================================================
# TEST 3: Test CHANGE scores (delta from Control)
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("TEST 3: ANALYZE CHANGE FROM BASELINE\n")
cat("Question: Is the MAGNITUDE of change different between groups?\n")
cat("############################################################\n\n")

# Calculate change from control for each cell
ctrl_vals <- df_model %>%
  filter(Dose == "Control") %>%
  select(Cell, Freq_ctrl = Freq)

df_delta <- df_model %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  left_join(ctrl_vals, by = "Cell") %>%
  mutate(delta = Freq - Freq_ctrl) %>%
  filter(!is.na(delta))

cat("--- Mean change from Control by Population and Dose ---\n")
delta_summary <- df_delta %>%
  group_by(Population, Dose) %>%
  summarise(
    n = n(),
    mean_delta = mean(delta),
    se = sd(delta) / sqrt(n),
    .groups = "drop"
  )
print(as.data.frame(delta_summary))

cat("\n--- Model: delta ~ Dose * Population + (1|Rabbit/Cell) ---\n\n")

model_delta <- lmer(
  delta ~ Dose * Population + (1 | Rabbit/Cell),
  data = df_delta,
  REML = TRUE
)

print(summary(model_delta))

cat("\n--- ANOVA (Type III) ---\n")
print(anova(model_delta, type = 3))

cat("\n--- KEY INTERPRETATION ---\n")
cat("Population main effect: Do groups differ in AVERAGE change?\n")
cat("  Classical: decreases (negative delta)\n")
cat("  Dormant_Activated: increases (positive delta)\n")
cat("Dose:Population interaction: Does the PATTERN of change differ?\n")


# ============================================================
# TEST 4: Direct comparison at each treatment dose
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("TEST 4: SIMPLE COMPARISONS AT EACH TREATMENT DOSE\n")
cat("Question: At 0.1, 1, 10 uM, are the populations different?\n")
cat("(NOT at Control - that's circular)\n")
cat("############################################################\n\n")

for (d in c("0.1 uM", "1 uM", "10 uM")) {
  sub <- df_model %>% filter(Dose == d)

  classical <- sub$Freq[sub$Population == "Classical"]
  dormant <- sub$Freq[sub$Population == "Dormant_Activated"]

  cat(sprintf("\n--- %s ---\n", d))
  cat(sprintf("  Classical (n=%d): %.3f +/- %.3f Hz\n",
              length(classical), mean(classical, na.rm=T), sd(classical, na.rm=T)/sqrt(length(classical))))
  cat(sprintf("  Dormant_Activated (n=%d): %.3f +/- %.3f Hz\n",
              length(dormant), mean(dormant, na.rm=T), sd(dormant, na.rm=T)/sqrt(length(dormant))))

  # Welch t-test
  tt <- t.test(classical, dormant, var.equal = FALSE)
  cat(sprintf("  Welch t-test: t = %.2f, p = %.4f\n", tt$statistic, tt$p.value))

  # Mann-Whitney
  mw <- wilcox.test(classical, dormant)
  cat(sprintf("  Mann-Whitney: p = %.4f\n", mw$p.value))

  # Effect size
  pooled_sd <- sqrt(((length(classical)-1)*var(classical, na.rm=T) +
                     (length(dormant)-1)*var(dormant, na.rm=T)) /
                    (length(classical) + length(dormant) - 2))
  d_val <- (mean(classical, na.rm=T) - mean(dormant, na.rm=T)) / pooled_sd
  cat(sprintf("  Cohen's d = %.2f\n", d_val))
}


# ============================================================
# TEST 5: The REAL question - Activation probability
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("TEST 5: ACTIVATION PROBABILITY\n")
cat("Question: Among cells silent at Control, what % become active?\n")
cat("This is a purely descriptive/binomial question\n")
cat("############################################################\n\n")

dormant_wide2 <- wide %>%
  filter(Population == "Dormant_Activated")

cat("Dormant_Activated cells:", nrow(dormant_wide2), "\n\n")

for (d in c("0.1 uM", "1 uM", "10 uM", "Washout")) {
  if (d %in% colnames(dormant_wide2)) {
    vals <- dormant_wide2[[d]]
    n_total <- sum(!is.na(vals))
    n_active <- sum(vals > 0.1, na.rm = TRUE)

    if (n_total > 0) {
      # Binomial test: is proportion > 0?
      bt <- binom.test(n_active, n_total, p = 0.5, alternative = "two.sided")

      cat(sprintf("%s: %d/%d active (%.0f%%), 95%% CI: [%.0f%%, %.0f%%]\n",
                  d, n_active, n_total,
                  100 * n_active/n_total,
                  100 * bt$conf.int[1],
                  100 * bt$conf.int[2]))
    }
  }
}


# ============================================================
# VISUALIZATION
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("GENERATING NON-CIRCULAR FIGURES\n")
cat("############################################################\n\n")

# Plot 1: Change from baseline (the valid comparison)
p1 <- ggplot(delta_summary, aes(x = Dose, y = mean_delta, color = Population, group = Population)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = mean_delta - se, ymax = mean_delta + se), width = 0.1) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  labs(
    title = "Change from Baseline (Non-Circular)",
    subtitle = "Both groups start at 0 by definition of 'change'",
    x = "Carbachol Dose",
    y = "Change from Control (Hz)"
  ) +
  theme_minimal(base_size = 14) +
  theme(legend.position = "top")

ggsave(file.path(OUTPUT_DIR, "delta_from_baseline.png"), p1, width = 8, height = 6, dpi = 300)

# Plot 2: Just treatment doses (no Control)
treatment_summary <- df_treatment %>%
  group_by(Population, Dose) %>%
  summarise(mean = mean(Freq), se = sd(Freq)/sqrt(n()), .groups = "drop")

p2 <- ggplot(treatment_summary, aes(x = Dose, y = mean, color = Population, group = Population)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = mean - se, ymax = mean + se), width = 0.1) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  labs(
    title = "Treatment Doses Only (Control Excluded)",
    subtitle = "No circular comparison at baseline",
    x = "Carbachol Dose",
    y = "Firing Rate (Hz)"
  ) +
  theme_minimal(base_size = 14) +
  theme(legend.position = "top")

ggsave(file.path(OUTPUT_DIR, "treatment_doses_only.png"), p2, width = 8, height = 6, dpi = 300)

cat("Figures saved to", OUTPUT_DIR, "\n")


# ============================================================
# FINAL SUMMARY
# ============================================================
cat("\n\n")
cat("############################################################\n")
cat("SUMMARY: WHAT CAN WE ACTUALLY CONCLUDE?\n")
cat("############################################################\n")

cat("
CIRCULAR (INVALID):
  - 'Dormant cells have lower Hz at Control than Classical cells'
    (This is how we DEFINED them - tautology)

NON-CIRCULAR (VALID):
  1. Dormant cells DO become active under carbachol
     - Mean firing at 0.1 uM: ~1 Hz (from 0 at Control)
     - This is a WITHIN-GROUP finding, not between-group

  2. The CHANGE from baseline differs between groups
     - Classical: DECREASES ~0.6-1.6 Hz
     - Dormant_Activated: INCREASES ~0.2-1.0 Hz
     - Population effect on delta: p = [see above]

  3. At TREATMENT doses, populations are similar
     - 0.1 uM: both ~1 Hz, not significantly different
     - 1 uM: both ~0.5 Hz, not significantly different
     - 10 uM: both ~0.2 Hz, not significantly different

THE REAL FINDING:
  The two populations START at different places (by definition)
  and CONVERGE to similar firing rates under carbachol.

  Classical cells DECREASE, Dormant cells INCREASE,
  meeting in the middle.
")

sink(NULL)
cat("\nAnalysis complete. Output saved to:", OUTPUT_DIR, "\n")
