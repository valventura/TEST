# ============================================================
# VALIDATION: Compare FlexMix and GLMM Results
# Confirms that data-driven clustering aligns with biological classification
# ============================================================

library(readxl)
library(tidyverse)
library(ggplot2)
library(gridExtra)
library(knitr)

# Set working directory and output folder
setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
OUTPUT_DIR <- "outputs_validation"
dir.create(OUTPUT_DIR, showWarnings = FALSE)

# Start output capture
sink(file.path(OUTPUT_DIR, "validation_report.txt"), split = TRUE)

cat("============================================================\n")
cat("VALIDATION: FlexMix vs GLMM Results Comparison\n")
cat("============================================================\n")
cat("Date:", format(Sys.time()), "\n\n")

# ============================================================
# 1. LOAD DATA AND RECREATE CLASSIFICATIONS
# ============================================================

cat("--- LOADING DATA ---\n\n")

# Load raw data
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")
df$Freq <- as.numeric(df$Freq)

# Create wide format for classification
wide <- df %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  tidyr::pivot_wider(names_from = Dose, values_from = Freq)

# ============================================================
# 2. GLMM CLASSIFICATION (Biological)
# ============================================================

DORMANT_THRESHOLD <- 0.1  # Hz

glmm_classify <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]]))
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) return("Dormant_Activated")
    else return("Permanently_Dormant")
  }
  return("Classical")
}

wide$GLMM_Class <- apply(wide, 1, glmm_classify)

cat("GLMM Biological Classification:\n")
print(table(wide$GLMM_Class))
cat("\n")

# ============================================================
# 3. FLEXMIX CLASSIFICATION (Data-driven)
# ============================================================

# Load FlexMix posteriors
flexmix_posteriors <- read.csv("outputs_absolute_change/posteriors_absolute_change.csv")

# The FlexMix analysis identified Population 3 as containing dormant-to-active cells
# Let's verify and map FlexMix clusters to biological categories

# First, merge FlexMix assignments with the wide data
wide <- wide %>%
  left_join(
    flexmix_posteriors %>%
      select(Cell_Name, Assigned_Population, Max_Posterior),
    by = c("Cell" = "Cell_Name")
  )

cat("FlexMix Population Assignments:\n")
print(table(wide$Assigned_Population, useNA = "ifany"))
cat("\n")

# ============================================================
# 4. CROSS-TABULATION: GLMM vs FlexMix
# ============================================================

cat("============================================================\n")
cat("CROSS-TABULATION: GLMM Class vs FlexMix Population\n")
cat("============================================================\n\n")

# Filter to cells that have both classifications
comparison_df <- wide %>%
  filter(!is.na(Assigned_Population), GLMM_Class %in% c("Classical", "Dormant_Activated"))

cross_tab <- table(comparison_df$GLMM_Class, comparison_df$Assigned_Population)
cat("Contingency Table:\n")
print(cross_tab)
cat("\n")

# Calculate percentages
cat("Row Percentages (what % of each GLMM class is in each FlexMix cluster):\n")
print(round(prop.table(cross_tab, margin = 1) * 100, 1))
cat("\n")

# Chi-squared test of association
cat("Chi-squared Test of Association:\n")
chi_test <- chisq.test(cross_tab)
print(chi_test)
cat("\n")

# ============================================================
# 5. IDENTIFY WHICH FLEXMIX CLUSTER = DORMANT-ACTIVATED
# ============================================================

cat("============================================================\n")
cat("FLEXMIX CLUSTER COMPOSITION ANALYSIS\n")
cat("============================================================\n\n")

# For each FlexMix cluster, what % are Dormant_Activated?
cluster_composition <- comparison_df %>%
  group_by(Assigned_Population) %>%
  summarise(
    n_cells = n(),
    n_dormant_activated = sum(GLMM_Class == "Dormant_Activated"),
    n_classical = sum(GLMM_Class == "Classical"),
    pct_dormant_activated = round(100 * n_dormant_activated / n_cells, 1),
    mean_control_hz = round(mean(Control, na.rm = TRUE), 3),
    .groups = "drop"
  ) %>%
  arrange(desc(pct_dormant_activated))

cat("FlexMix Cluster Composition:\n")
print(as.data.frame(cluster_composition))
cat("\n")

# Identify the cluster with highest % dormant-activated
da_cluster <- cluster_composition$Assigned_Population[1]
cat(sprintf("FlexMix Cluster %d has the highest concentration of Dormant-Activated cells (%.1f%%)\n\n",
            da_cluster, cluster_composition$pct_dormant_activated[1]))

# ============================================================
# 6. TRAJECTORY COMPARISON BY CLASSIFICATION METHOD
# ============================================================

cat("============================================================\n")
cat("TRAJECTORY STATISTICS BY CLASSIFICATION\n")
cat("============================================================\n\n")

# Calculate trajectories for both classifications
trajectory_data <- df %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  left_join(wide %>% select(Cell, GLMM_Class, Assigned_Population), by = "Cell") %>%
  filter(GLMM_Class %in% c("Classical", "Dormant_Activated"))

# Add absolute change
ctrl_vals <- trajectory_data %>%
  filter(Dose == "Control") %>%
  select(Cell, Freq_ctrl = Freq)

trajectory_data <- trajectory_data %>%
  left_join(ctrl_vals, by = "Cell") %>%
  mutate(delta_freq = Freq - Freq_ctrl)

# Summary by GLMM classification
cat("Mean Firing Rate by GLMM Classification:\n")
glmm_summary <- trajectory_data %>%
  group_by(GLMM_Class, Dose) %>%
  summarise(
    n = n(),
    mean_hz = round(mean(Freq, na.rm = TRUE), 3),
    sd_hz = round(sd(Freq, na.rm = TRUE), 3),
    mean_delta = round(mean(delta_freq, na.rm = TRUE), 3),
    .groups = "drop"
  )
print(as.data.frame(glmm_summary))
cat("\n")

# Summary by FlexMix cluster (for the DA cluster vs others)
cat(sprintf("Mean Firing Rate: FlexMix Cluster %d vs Others:\n", da_cluster))
trajectory_data <- trajectory_data %>%
  mutate(FlexMix_Group = ifelse(Assigned_Population == da_cluster,
                                 paste0("Cluster_", da_cluster, "_DA"),
                                 "Other_Clusters"))

flexmix_summary <- trajectory_data %>%
  group_by(FlexMix_Group, Dose) %>%
  summarise(
    n = n(),
    mean_hz = round(mean(Freq, na.rm = TRUE), 3),
    sd_hz = round(sd(Freq, na.rm = TRUE), 3),
    mean_delta = round(mean(delta_freq, na.rm = TRUE), 3),
    .groups = "drop"
  )
print(as.data.frame(flexmix_summary))
cat("\n")

# ============================================================
# 7. AGREEMENT METRICS
# ============================================================

cat("============================================================\n")
cat("CLASSIFICATION AGREEMENT METRICS\n")
cat("============================================================\n\n")

# Create binary classification: Is cell in the "dormant-activated" group?
comparison_df <- comparison_df %>%
  mutate(
    GLMM_is_DA = GLMM_Class == "Dormant_Activated",
    FlexMix_is_DA = Assigned_Population == da_cluster
  )

# Confusion matrix
conf_matrix <- table(
  GLMM = comparison_df$GLMM_is_DA,
  FlexMix = comparison_df$FlexMix_is_DA
)
cat("Confusion Matrix (Is Dormant-Activated?):\n")
cat("                    FlexMix\n")
cat("                FALSE    TRUE\n")
print(conf_matrix)
cat("\n")

# Calculate metrics
TP <- conf_matrix["TRUE", "TRUE"]
TN <- conf_matrix["FALSE", "FALSE"]
FP <- conf_matrix["FALSE", "TRUE"]
FN <- conf_matrix["TRUE", "FALSE"]

accuracy <- (TP + TN) / sum(conf_matrix)
sensitivity <- TP / (TP + FN)  # True positive rate
specificity <- TN / (TN + FP)  # True negative rate
precision <- TP / (TP + FP)    # Positive predictive value

# Cohen's Kappa
n <- sum(conf_matrix)
p_o <- accuracy  # Observed agreement
p_e <- ((TP + FN) * (TP + FP) + (TN + FP) * (TN + FN)) / n^2  # Expected agreement
kappa <- (p_o - p_e) / (1 - p_e)

cat("Agreement Metrics:\n")
cat(sprintf("  Accuracy:    %.1f%% (%d/%d cells classified same way)\n",
            accuracy * 100, TP + TN, sum(conf_matrix)))
cat(sprintf("  Sensitivity: %.1f%% (of GLMM DA cells, %.0f%% also in FlexMix DA cluster)\n",
            sensitivity * 100, sensitivity * 100))
cat(sprintf("  Specificity: %.1f%% (of GLMM Classical, %.0f%% NOT in FlexMix DA cluster)\n",
            specificity * 100, specificity * 100))
cat(sprintf("  Precision:   %.1f%% (of FlexMix DA cluster, %.0f%% are GLMM DA)\n",
            precision * 100, precision * 100))
cat(sprintf("  Cohen's Kappa: %.3f\n", kappa))
cat("\n")

# Interpret Kappa
kappa_interp <- case_when(
  kappa < 0 ~ "Poor (less than chance)",
  kappa < 0.20 ~ "Slight agreement",
  kappa < 0.40 ~ "Fair agreement",
  kappa < 0.60 ~ "Moderate agreement",
  kappa < 0.80 ~ "Substantial agreement",
  TRUE ~ "Almost perfect agreement"
)
cat(sprintf("  Kappa interpretation: %s\n\n", kappa_interp))

# ============================================================
# 8. STATISTICAL TEST: Do methods identify same effect?
# ============================================================

cat("============================================================\n")
cat("EFFECT SIZE COMPARISON\n")
cat("============================================================\n\n")

# Compare the effect (DA vs Classical difference) using both classifications
cat("At 1 uM (peak activation):\n\n")

dose_1um <- trajectory_data %>% filter(Dose == "1 uM")

# GLMM classification effect
glmm_effect <- t.test(delta_freq ~ GLMM_Class, data = dose_1um)
cat("GLMM Classification:\n")
cat(sprintf("  Classical mean ΔHz:        %+.3f\n",
            mean(dose_1um$delta_freq[dose_1um$GLMM_Class == "Classical"], na.rm = TRUE)))
cat(sprintf("  Dormant_Activated mean ΔHz: %+.3f\n",
            mean(dose_1um$delta_freq[dose_1um$GLMM_Class == "Dormant_Activated"], na.rm = TRUE)))
cat(sprintf("  Difference: %.3f Hz (p = %.2e)\n\n",
            diff(glmm_effect$estimate), glmm_effect$p.value))

# FlexMix classification effect
flexmix_effect <- t.test(delta_freq ~ FlexMix_Group, data = dose_1um)
cat("FlexMix Classification:\n")
cat(sprintf("  Other clusters mean ΔHz:   %+.3f\n",
            mean(dose_1um$delta_freq[dose_1um$FlexMix_Group != paste0("Cluster_", da_cluster, "_DA")], na.rm = TRUE)))
cat(sprintf("  Cluster %d (DA) mean ΔHz:   %+.3f\n", da_cluster,
            mean(dose_1um$delta_freq[dose_1um$FlexMix_Group == paste0("Cluster_", da_cluster, "_DA")], na.rm = TRUE)))
cat(sprintf("  Difference: %.3f Hz (p = %.2e)\n\n",
            -diff(flexmix_effect$estimate), flexmix_effect$p.value))

# ============================================================
# 9. GENERATE VALIDATION PLOTS
# ============================================================

sink()  # Temporarily close sink for plotting

cat("Generating validation plots...\n")

# Plot 1: Cross-tabulation heatmap
cross_tab_df <- as.data.frame(cross_tab)
colnames(cross_tab_df) <- c("GLMM_Class", "FlexMix_Population", "Count")
cross_tab_df$FlexMix_Population <- factor(cross_tab_df$FlexMix_Population)

p1 <- ggplot(cross_tab_df, aes(x = FlexMix_Population, y = GLMM_Class, fill = Count)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = Count), size = 6, fontface = "bold") +
  scale_fill_gradient(low = "white", high = "steelblue") +
  labs(title = "A. Cross-Tabulation: GLMM vs FlexMix Classification",
       x = "FlexMix Population (Data-Driven)",
       y = "GLMM Class (Biological)",
       fill = "N Cells") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# Plot 2: Trajectory comparison - GLMM
traj_glmm <- trajectory_data %>%
  filter(Dose != "Control") %>%  # Exclude control (always 0 for delta)
  group_by(GLMM_Class, Dose) %>%
  summarise(
    mean_delta = mean(delta_freq, na.rm = TRUE),
    se_delta = sd(delta_freq, na.rm = TRUE) / sqrt(n()),
    .groups = "drop"
  )

p2 <- ggplot(traj_glmm, aes(x = Dose, y = mean_delta, color = GLMM_Class, group = GLMM_Class)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_line(linewidth = 1.5) +
  geom_point(size = 4) +
  geom_errorbar(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta),
                width = 0.1, linewidth = 1) +
  scale_color_manual(values = c("Classical" = "#3498DB", "Dormant_Activated" = "#E74C3C")) +
  labs(title = "B. Trajectories by GLMM Classification",
       subtitle = "Biological classification (Control Hz threshold)",
       x = "Carbachol Dose", y = "ΔHz from Control (±SEM)",
       color = "GLMM Class") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "top",
        axis.text.x = element_text(angle = 45, hjust = 1))

# Plot 3: Trajectory comparison - FlexMix DA cluster
traj_flex <- trajectory_data %>%
  filter(Dose != "Control") %>%
  mutate(FlexMix_DA = ifelse(Assigned_Population == da_cluster,
                              "FlexMix DA Cluster", "Other Clusters")) %>%
  group_by(FlexMix_DA, Dose) %>%
  summarise(
    mean_delta = mean(delta_freq, na.rm = TRUE),
    se_delta = sd(delta_freq, na.rm = TRUE) / sqrt(n()),
    .groups = "drop"
  )

p3 <- ggplot(traj_flex, aes(x = Dose, y = mean_delta, color = FlexMix_DA, group = FlexMix_DA)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_line(linewidth = 1.5) +
  geom_point(size = 4) +
  geom_errorbar(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta),
                width = 0.1, linewidth = 1) +
  scale_color_manual(values = c("FlexMix DA Cluster" = "#E74C3C", "Other Clusters" = "#3498DB")) +
  labs(title = "C. Trajectories by FlexMix Classification",
       subtitle = "Data-driven clustering (mixture model)",
       x = "Carbachol Dose", y = "ΔHz from Control (±SEM)",
       color = "FlexMix Group") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "top",
        axis.text.x = element_text(angle = 45, hjust = 1))

# Plot 4: Agreement visualization
comparison_df$Agreement <- ifelse(comparison_df$GLMM_is_DA == comparison_df$FlexMix_is_DA,
                                   "Agree", "Disagree")

p4 <- ggplot(comparison_df, aes(x = Control, y = `0.1 uM`, color = Agreement, shape = GLMM_Class)) +
  geom_point(size = 3, alpha = 0.7) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed", color = "gray50") +
  scale_color_manual(values = c("Agree" = "darkgreen", "Disagree" = "red")) +
  labs(title = "D. Classification Agreement by Cell",
       subtitle = "Each point = one cell",
       x = "Control Firing Rate (Hz)",
       y = "0.1 µM Firing Rate (Hz)",
       color = "Methods",
       shape = "GLMM Class") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "right")

# Combine plots
combined_plot <- grid.arrange(p1, p2, p3, p4, ncol = 2, nrow = 2)

# Save combined plot
ggsave(file.path(OUTPUT_DIR, "validation_comparison_plots.png"),
       combined_plot, width = 14, height = 12, dpi = 300)

# Save individual plots
ggsave(file.path(OUTPUT_DIR, "crosstab_heatmap.png"), p1, width = 8, height = 6, dpi = 300)
ggsave(file.path(OUTPUT_DIR, "trajectory_GLMM.png"), p2, width = 8, height = 6, dpi = 300)
ggsave(file.path(OUTPUT_DIR, "trajectory_FlexMix.png"), p3, width = 8, height = 6, dpi = 300)
ggsave(file.path(OUTPUT_DIR, "agreement_scatter.png"), p4, width = 8, height = 6, dpi = 300)

# ============================================================
# 10. CREATE SUMMARY TABLE
# ============================================================

# Resume sink
sink(file.path(OUTPUT_DIR, "validation_report.txt"), append = TRUE)

cat("\n============================================================\n")
cat("SUMMARY TABLE: Method Comparison\n")
cat("============================================================\n\n")

summary_table <- data.frame(
  Metric = c(
    "Total cells analyzed",
    "Dormant-Activated cells (GLMM)",
    "Dormant-Activated cells (FlexMix cluster)",
    "Classification agreement",
    "Cohen's Kappa",
    "Effect at 1µM: Classical ΔHz",
    "Effect at 1µM: DA ΔHz (GLMM)",
    "Effect at 1µM: DA ΔHz (FlexMix)",
    "GLMM p-value (DA vs Classical)",
    "FlexMix p-value (Cluster vs Others)"
  ),
  Value = c(
    nrow(comparison_df),
    sum(comparison_df$GLMM_is_DA),
    sum(comparison_df$FlexMix_is_DA),
    sprintf("%.1f%%", accuracy * 100),
    sprintf("%.3f (%s)", kappa, kappa_interp),
    sprintf("%+.3f Hz", mean(dose_1um$delta_freq[dose_1um$GLMM_Class == "Classical"], na.rm = TRUE)),
    sprintf("%+.3f Hz", mean(dose_1um$delta_freq[dose_1um$GLMM_Class == "Dormant_Activated"], na.rm = TRUE)),
    sprintf("%+.3f Hz", mean(dose_1um$delta_freq[dose_1um$FlexMix_Group == paste0("Cluster_", da_cluster, "_DA")], na.rm = TRUE)),
    sprintf("%.2e", glmm_effect$p.value),
    sprintf("%.2e", flexmix_effect$p.value)
  )
)

print(summary_table, row.names = FALSE)

cat("\n============================================================\n")
cat("CONCLUSION\n")
cat("============================================================\n\n")

if (kappa > 0.4 && accuracy > 0.8) {
  cat("VALIDATION PASSED: FlexMix and GLMM methods show substantial agreement.\n")
  cat("Both methods identify the same biological phenomenon:\n")
  cat("  - Dormant-activated cells respond in the OPPOSITE direction from classical cells\n")
  cat("  - Classical cells DECREASE firing with carbachol\n")
  cat("  - Dormant-activated cells INCREASE firing with carbachol\n")
} else if (kappa > 0.2) {
  cat("VALIDATION PARTIAL: Methods show fair to moderate agreement.\n")
  cat("The core finding is consistent but cell-level classifications differ.\n")
} else {
  cat("VALIDATION WARNING: Methods show limited agreement.\n")
  cat("Consider reviewing classification thresholds.\n")
}

cat("\n\nAll validation outputs saved to:", OUTPUT_DIR, "\n")

sink()

cat("Validation complete. Outputs saved to:", OUTPUT_DIR, "\n")

# ============================================================
# 11. EXPORT COMPARISON TABLE AS CSV
# ============================================================

# Export the cell-level comparison
export_df <- comparison_df %>%
  select(Rabbit, Cell, Control, `0.1 uM`, `1 uM`, `10 uM`,
         GLMM_Class, Assigned_Population, Max_Posterior,
         GLMM_is_DA, FlexMix_is_DA) %>%
  mutate(
    Methods_Agree = GLMM_is_DA == FlexMix_is_DA
  )

write.csv(export_df, file.path(OUTPUT_DIR, "cell_classification_comparison.csv"), row.names = FALSE)
write.csv(summary_table, file.path(OUTPUT_DIR, "validation_summary_table.csv"), row.names = FALSE)

cat("Exported: cell_classification_comparison.csv\n")
cat("Exported: validation_summary_table.csv\n")
