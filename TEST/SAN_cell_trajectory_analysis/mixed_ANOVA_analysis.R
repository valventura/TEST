# ============================================================
# Mixed ANOVA Analysis - Alternative to GLMM
# Between-subjects: Population (Classical vs Dormant_Activated)
# Within-subjects: Dose (repeated measures)
# ============================================================

# Install if needed
# install.packages(c("afex", "emmeans", "effectsize", "rstatix"))

library(readxl)
library(dplyr)
library(tidyr)
library(ggplot2)

# Try to load afex, fall back to base R if not available
has_afex <- require(afex, quietly = TRUE)
has_rstatix <- require(rstatix, quietly = TRUE)
library(emmeans)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
OUTPUT_DIR <- "outputs_mixed_ANOVA"
dir.create(OUTPUT_DIR, showWarnings = FALSE)

sink(file.path(OUTPUT_DIR, "mixed_ANOVA_output.txt"), split = TRUE)

cat("============================================================\n")
cat("MIXED ANOVA ANALYSIS\n")
cat("Between-subjects: Population (Classical vs Dormant_Activated)\n")
cat("Within-subjects: Dose (Control, 0.1uM, 1uM, 10uM)\n")
cat("============================================================\n\n")

# ============================================================
# 1. LOAD AND PREPARE DATA
# ============================================================
df <- read_excel("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Rabbit <- as.factor(df$Rabbit)
df$Cell <- as.factor(df$Cell)
df$Dose <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Classify cells
wide <- df %>%
  pivot_wider(names_from = Dose, values_from = Freq)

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

# Merge classification back
df <- df %>%
  left_join(wide %>% select(Cell, Population), by = "Cell")

# Filter for analysis
df_anova <- df %>%
  filter(Population %in% c("Classical", "Dormant_Activated")) %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    Population = factor(Population, levels = c("Classical", "Dormant_Activated")),
    Dose = droplevels(Dose)
  )

cat("DATA SUMMARY:\n")
cat("  Total observations:", nrow(df_anova), "\n")
cat("  Unique cells:", length(unique(df_anova$Cell)), "\n")
cat("  Unique rabbits:", length(unique(df_anova$Rabbit)), "\n\n")

# Check balance
cat("--- Cell counts by Population ---\n")
cell_counts <- df_anova %>%
  distinct(Cell, Population) %>%
  count(Population)
print(cell_counts)

cat("\n--- Observations per Dose x Population ---\n")
print(table(df_anova$Population, df_anova$Dose))


# ============================================================
# 2. CHECK FOR COMPLETE CASES (needed for RM ANOVA)
# ============================================================
cat("\n\n============================================================\n")
cat("CHECKING DATA COMPLETENESS\n")
cat("============================================================\n\n")

# For repeated measures, each cell needs all 4 doses
complete_cells <- df_anova %>%
  group_by(Cell) %>%
  summarise(
    n_doses = n(),
    has_all = n_doses == 4,
    Population = first(Population)
  ) %>%
  filter(has_all)

cat("Cells with complete data (all 4 doses):", nrow(complete_cells), "\n")
cat("  Classical:", sum(complete_cells$Population == "Classical"), "\n")
cat("  Dormant_Activated:", sum(complete_cells$Population == "Dormant_Activated"), "\n")

# Filter to complete cases only
df_complete <- df_anova %>%
  filter(Cell %in% complete_cells$Cell)

cat("\nUsing", nrow(df_complete), "observations from",
    length(unique(df_complete$Cell)), "cells\n")


# ============================================================
# 3. TRADITIONAL REPEATED MEASURES ANOVA (base R)
# ============================================================
cat("\n\n============================================================\n")
cat("METHOD 1: Base R aov() with Error() term\n")
cat("============================================================\n\n")

# Model: Freq ~ Population * Dose + Error(Cell/Dose)
# This specifies Cell as the subject and Dose as within-subject factor

aov_model <- aov(Freq ~ Population * Dose + Error(Cell/Dose), data = df_complete)
cat("--- ANOVA Summary ---\n")
print(summary(aov_model))


# ============================================================
# 4. AFEX MIXED ANOVA (if available)
# ============================================================
if (has_afex) {
  cat("\n\n============================================================\n")
  cat("METHOD 2: afex::aov_ez() - Mixed ANOVA\n")
  cat("============================================================\n\n")

  # aov_ez wants: dv, id (subject), between, within
  afex_model <- aov_ez(
    id = "Cell",
    dv = "Freq",
    data = df_complete,
    between = "Population",
    within = "Dose",
    type = 3
  )

  cat("--- ANOVA Table ---\n")
  print(afex_model)

  cat("\n--- Detailed ANOVA ---\n")
  print(summary(afex_model))

  # Effect sizes
  cat("\n--- Effect Sizes (Generalized Eta-Squared) ---\n")
  anova_table <- as.data.frame(afex_model$anova_table)
  print(anova_table)

  # Sphericity test
  cat("\n--- Mauchly's Test for Sphericity ---\n")
  if (!is.null(afex_model$Mauchly)) {
    print(afex_model$Mauchly)
  } else {
    cat("(Sphericity corrections shown in ANOVA table if needed)\n")
  }

} else {
  cat("\n\nafex package not installed. Skipping Method 2.\n")
  cat("Install with: install.packages('afex')\n")
}


# ============================================================
# 5. RSTATIX ANOVA (if available)
# ============================================================
if (has_rstatix) {
  cat("\n\n============================================================\n")
  cat("METHOD 3: rstatix::anova_test() - Mixed ANOVA\n")
  cat("============================================================\n\n")

  rstatix_result <- df_complete %>%
    anova_test(
      dv = Freq,
      wid = Cell,
      between = Population,
      within = Dose,
      type = 3
    )

  cat("--- ANOVA Results ---\n")
  print(rstatix_result)

  # Sphericity corrections
  cat("\n--- With Sphericity Corrections ---\n")
  print(get_anova_table(rstatix_result))

} else {
  cat("\n\nrstatix package not installed. Skipping Method 3.\n")
  cat("Install with: install.packages('rstatix')\n")
}


# ============================================================
# 6. POST-HOC: Simple effects at each dose
# ============================================================
cat("\n\n============================================================\n")
cat("POST-HOC: Population effect at each Dose\n")
cat("============================================================\n\n")

for (d in levels(df_complete$Dose)) {
  sub <- df_complete %>% filter(Dose == d)

  cat(sprintf("\n--- %s ---\n", d))

  # Welch t-test (doesn't assume equal variances)
  tt <- t.test(Freq ~ Population, data = sub, var.equal = FALSE)

  # Group means
  means <- sub %>%
    group_by(Population) %>%
    summarise(
      n = n(),
      mean = mean(Freq, na.rm = TRUE),
      sd = sd(Freq, na.rm = TRUE),
      se = sd / sqrt(n)
    )

  cat("  Classical:         ", sprintf("%.3f +/- %.3f Hz (n=%d)\n",
      means$mean[1], means$se[1], means$n[1]))
  cat("  Dormant_Activated: ", sprintf("%.3f +/- %.3f Hz (n=%d)\n",
      means$mean[2], means$se[2], means$n[2]))
  cat("  Difference:        ", sprintf("%.3f Hz\n", means$mean[1] - means$mean[2]))
  cat("  Welch t-test:       t = %.3f, df = %.1f, p = %.2e\n",
      tt$statistic, tt$parameter, tt$p.value)

  # Bonferroni correction note
  if (tt$p.value < 0.05/4) {
    cat("  Significant after Bonferroni correction (p < 0.0125)\n")
  }
}


# ============================================================
# 7. SIMPLE EFFECTS: Dose effect within each Population
# ============================================================
cat("\n\n============================================================\n")
cat("SIMPLE EFFECTS: Dose effect within each Population\n")
cat("============================================================\n\n")

for (pop in c("Classical", "Dormant_Activated")) {
  sub <- df_complete %>% filter(Population == pop)

  cat(sprintf("\n--- %s (n=%d cells) ---\n", pop, length(unique(sub$Cell))))

  # One-way RM ANOVA for Dose within this population
  aov_sub <- aov(Freq ~ Dose + Error(Cell/Dose), data = sub)
  print(summary(aov_sub))

  # Means at each dose
  dose_means <- sub %>%
    group_by(Dose) %>%
    summarise(mean = mean(Freq), sd = sd(Freq), .groups = "drop")
  cat("\n  Dose means:\n")
  print(as.data.frame(dose_means))
}


# ============================================================
# 8. NON-PARAMETRIC ALTERNATIVE: Aligned Rank Transform
# ============================================================
cat("\n\n============================================================\n")
cat("NON-PARAMETRIC: Friedman + Mann-Whitney at each dose\n")
cat("============================================================\n\n")

cat("--- Mann-Whitney U tests at each dose ---\n")
for (d in levels(df_complete$Dose)) {
  sub <- df_complete %>% filter(Dose == d)
  mw <- wilcox.test(Freq ~ Population, data = sub)
  cat(sprintf("  %s: W = %.0f, p = %.4f %s\n", d, mw$statistic, mw$p.value,
              ifelse(mw$p.value < 0.05/4, "***", "")))
}


# ============================================================
# 9. EFFECT SIZE: Cohen's d at each dose
# ============================================================
cat("\n\n============================================================\n")
cat("EFFECT SIZES: Cohen's d at each dose\n")
cat("============================================================\n\n")

for (d in levels(df_complete$Dose)) {
  sub <- df_complete %>% filter(Dose == d)

  classical <- sub$Freq[sub$Population == "Classical"]
  dormant <- sub$Freq[sub$Population == "Dormant_Activated"]

  # Pooled SD
  n1 <- length(classical)
  n2 <- length(dormant)
  sd_pooled <- sqrt(((n1-1)*sd(classical)^2 + (n2-1)*sd(dormant)^2) / (n1+n2-2))

  # Cohen's d
  d_val <- (mean(classical) - mean(dormant)) / sd_pooled

  cat(sprintf("  %s: d = %.2f", d, d_val))
  if (abs(d_val) >= 0.8) cat(" (large)")
  else if (abs(d_val) >= 0.5) cat(" (medium)")
  else if (abs(d_val) >= 0.2) cat(" (small)")
  cat("\n")
}


# ============================================================
# 10. VISUALIZATION
# ============================================================
cat("\n\n============================================================\n")
cat("GENERATING FIGURES\n")
cat("============================================================\n\n")

# Summary data
plot_summary <- df_complete %>%
  group_by(Population, Dose) %>%
  summarise(
    mean = mean(Freq),
    sd = sd(Freq),
    se = sd / sqrt(n()),
    n = n(),
    .groups = "drop"
  )

# Interaction plot
p1 <- ggplot(plot_summary, aes(x = Dose, y = mean, color = Population, group = Population)) +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = mean - se, ymax = mean + se), width = 0.1) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  labs(
    title = "Mixed ANOVA: Population x Dose Interaction",
    subtitle = "Mean +/- SEM",
    x = "Carbachol Dose",
    y = "Firing Rate (Hz)"
  ) +
  theme_minimal(base_size = 14) +
  theme(legend.position = "top")

ggsave(file.path(OUTPUT_DIR, "mixed_ANOVA_interaction_plot.png"), p1,
       width = 8, height = 6, dpi = 300)

# Individual trajectories
p2 <- ggplot(df_complete, aes(x = Dose, y = Freq, group = Cell, color = Population)) +
  geom_line(alpha = 0.3) +
  geom_point(alpha = 0.3, size = 1) +
  stat_summary(aes(group = Population), fun = mean, geom = "line", linewidth = 2) +
  stat_summary(aes(group = Population), fun = mean, geom = "point", size = 4) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  facet_wrap(~Population, scales = "free_y") +
  labs(
    title = "Individual Cell Trajectories by Population",
    subtitle = "Thin lines = individual cells, thick lines = population mean",
    x = "Carbachol Dose",
    y = "Firing Rate (Hz)"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "none")

ggsave(file.path(OUTPUT_DIR, "mixed_ANOVA_individual_trajectories.png"), p2,
       width = 12, height = 5, dpi = 300)

cat("Figures saved to", OUTPUT_DIR, "\n")


# ============================================================
# 11. SUMMARY
# ============================================================
cat("\n\n============================================================\n")
cat("SUMMARY\n")
cat("============================================================\n")

cat("
MIXED ANOVA DESIGN:
  - Between-subjects factor: Population (2 levels)
  - Within-subjects factor: Dose (4 levels)
  - Subject: Cell
  - N = ", length(unique(df_complete$Cell)), " cells with complete data

KEY QUESTION: Is there a Population x Dose interaction?
  - If YES: The two populations respond differently to carbachol
  - The interaction is the key test for 'different trajectories'

INTERPRETATION GUIDE:
  - Main effect of Population: Overall Hz differs between groups
  - Main effect of Dose: Hz changes across doses (averaged across groups)
  - Interaction: The PATTERN of dose response differs between groups
    (This is what you care about!)
")

sink(NULL)
cat("\nAnalysis complete. Output saved to:", OUTPUT_DIR, "\n")
