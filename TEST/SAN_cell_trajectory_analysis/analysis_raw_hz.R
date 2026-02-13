# =============================================================================
# SAN Cell Trajectory Analysis - RAW AVERAGE Hz DATA
# Fast version: k=1:10, nrep=5 (estimated runtime: 2-5 minutes)
# =============================================================================

# Load libraries
library(readxl)
library(tidyverse)
library(flexmix)
library(ggplot2)
library(dplyr)

# Set working directory and output folder
setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")
output_dir <- "outputs_raw_hz"
dir.create(output_dir, showWarnings = FALSE)

cat("=== SAN Cell Trajectory Analysis - RAW AVERAGE Hz DATA ===\n")
cat("Start time:", format(Sys.time(), "%H:%M:%S"), "\n\n")

# Read Data
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx",
                sheet = "calcium_analysis_long_format")

df <- df %>% mutate(
  `Average (Hz)` = as.numeric(as.character(`Average (Hz)`))
)

# Arrange and set factor levels (exclude Washout for trajectory analysis)
df <- df %>%
  arrange(`Rabbit Number`, `Cell Name`) %>%
  mutate(Dose = fct_relevel(Dose, "Control", "0.1 uM", "1 uM", "10 uM"))

# Filter out NA values and Washout
# Also filter cells that have any positive Hz value (exclude always-zero cells)
cells_with_activity <- df %>%
  filter(!is.na(`Average (Hz)`), Dose != "Washout") %>%
  group_by(`Cell Name`) %>%
  filter(sum(`Average (Hz)` > 0) > 0) %>%  # At least one non-zero measurement
  ungroup()

temp <- cells_with_activity

cat("Number of observations:", nrow(temp), "\n")
cat("Number of unique cells:", n_distinct(temp$`Cell Name`), "\n")
cat("Number of rabbits:", n_distinct(temp$`Rabbit Number`), "\n\n")

# Plot raw data
p_raw <- ggplot(temp) +
  aes(x = Dose, y = `Average (Hz)`) +
  geom_point(alpha = 0.5, size = 2) +
  geom_line(aes(group = interaction(`Rabbit Number`, `Cell Name`)), alpha = 0.3) +
  labs(title = "Raw Cell Trajectories - Firing Rate (Hz)",
       subtitle = "Each line represents one cell",
       x = "Carbachol Concentration",
       y = "Average Firing Rate (Hz)") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave(file.path(output_dir, "01_raw_trajectories.png"), p_raw, width = 10, height = 7, dpi = 150)
cat("Saved: 01_raw_trajectories.png\n")

# Run FlexMix clustering - REDUCED for speed
cat("\nRunning mixture model (k=1:10, nrep=5)...\n")
set.seed(100)
start_time <- Sys.time()

linear_model <- stepFlexmix(
  `Average (Hz)` ~ Dose | `Cell Name`,
  data = temp,
  k = 1:10,      # Reduced from 1:40
  nrep = 5,      # Reduced from 50
  verbose = TRUE,
  control = list(verbose = 0)
)

end_time <- Sys.time()
cat("\nModel fitting completed in:", round(difftime(end_time, start_time, units = "mins"), 2), "minutes\n")

# Plot model selection criteria
png(file.path(output_dir, "02_AIC_plot.png"), width = 800, height = 600)
plot(AIC(linear_model), type = 'b', main = "AIC vs Number of Clusters",
     xlab = "Number of Clusters (k)", ylab = "AIC", pch = 19, col = "blue")
dev.off()

png(file.path(output_dir, "03_BIC_plot.png"), width = 800, height = 600)
plot(BIC(linear_model), type = 'b', main = "BIC vs Number of Clusters",
     xlab = "Number of Clusters (k)", ylab = "BIC", pch = 19, col = "red")
dev.off()

png(file.path(output_dir, "04_ICL_plot.png"), width = 800, height = 600)
plot(ICL(linear_model), type = 'b', main = "ICL vs Number of Clusters",
     xlab = "Number of Clusters (k)", ylab = "ICL", pch = 19, col = "darkgreen")
dev.off()

cat("Saved: model selection plots (AIC, BIC, ICL)\n")

# Print model summary
cat("\n=== MODEL SUMMARY ===\n")
print(linear_model)

# Find optimal k based on BIC
bic_values <- BIC(linear_model)
k_best <- which.min(bic_values)
cat("\nOptimal k based on BIC:", k_best, "\n")

# Get the best model
final_model <- getModel(linear_model, which = k_best)

# Get actual number of components (may differ from k_best)
k_actual <- final_model@k
cat("Actual number of components in final model:", k_actual, "\n")
k_best <- k_actual  # Use actual number for downstream analysis

cat("\n=== FINAL MODEL PARAMETERS ===\n")
print(parameters(final_model))

cat("\n=== FINAL MODEL SUMMARY ===\n")
print(summary(final_model))

# Get posterior probabilities
post_probs_obs <- posterior(final_model)

temp_with_post <- data.frame(
  Rabbit_Number = temp$`Rabbit Number`,
  Cell_Name = temp$`Cell Name`,
  post_probs_obs
)

posterior_df <- temp_with_post %>%
  group_by(Rabbit_Number, Cell_Name) %>%
  slice(1) %>%
  ungroup()

pop_cols <- paste0("X", 1:k_best)
names(posterior_df)[3:(2+k_best)] <- paste0("Population_", 1:k_best)

post_matrix <- as.matrix(posterior_df[, paste0("Population_", 1:k_best)])
posterior_df$Assigned_Population <- apply(post_matrix, 1, which.max)
posterior_df$Max_Posterior <- apply(post_matrix, 1, max)

cat("\nCell assignments:\n")
print(table(posterior_df$Assigned_Population))

# Save posteriors
write.csv(posterior_df, file.path(output_dir, "posteriors_raw_hz.csv"), row.names = FALSE)
cat("\nSaved: posteriors_raw_hz.csv\n")

# Get fitted values and create trajectory plot
fitted_values <- fitted(final_model)
predictions_df <- as.data.frame(fitted_values)
colnames(predictions_df) <- paste0("Prediction_Class_", 1:k_best)
plotting_df <- cbind(temp, predictions_df)

trajectory_summary <- plotting_df %>%
  tidyr::pivot_longer(
    cols = starts_with("Prediction_Class_"),
    names_to = "predicted_class_name",
    values_to = "predicted_hz"
  ) %>%
  dplyr::mutate(cluster = as.numeric(gsub("Prediction_Class_", "", predicted_class_name))) %>%
  dplyr::group_by(cluster, Dose) %>%
  dplyr::summarise(mean_predicted_hz = mean(predicted_hz), .groups = 'drop')

# Calculate population sizes for legend
pop_sizes <- table(clusters(final_model)[!duplicated(final_model@group)])
pop_labels <- paste0("Pop ", 1:k_best, " (n=", pop_sizes, ")")

# Create clean trajectory plot
p_trajectories <- ggplot(trajectory_summary,
       aes(x = Dose, y = mean_predicted_hz,
           group = cluster, color = factor(cluster))) +
  geom_line(linewidth = 2) +
  geom_point(size = 4) +
  scale_color_brewer(palette = "Set1", labels = pop_labels) +
  labs(title = "Cell Population Trajectories - Raw Firing Rate Analysis",
       subtitle = paste("Optimal k =", k_best, "populations identified by BIC"),
       x = "Carbachol Concentration",
       y = "Average Firing Rate (Hz)",
       color = "Population") +
  theme_bw(base_size = 14) +
  theme(
    plot.title = element_text(hjust = 0.5, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5),
    legend.position = "right",
    axis.text.x = element_text(angle = 45, hjust = 1, size = 12),
    panel.grid.minor = element_blank()
  )

ggsave(file.path(output_dir, "05_population_trajectories.png"), p_trajectories,
       width = 12, height = 8, dpi = 150)
cat("Saved: 05_population_trajectories.png\n")

# Identify dormant-to-active cells (cells that start at 0 or near-zero Hz and increase)
# This is the key population from the email
control_rates <- temp %>%
  filter(Dose == "Control") %>%
  select(`Cell Name`, `Average (Hz)`) %>%
  rename(control_hz = `Average (Hz)`)

max_rates <- temp %>%
  group_by(`Cell Name`) %>%
  summarise(max_hz = max(`Average (Hz)`, na.rm = TRUE))

cell_behavior <- left_join(control_rates, max_rates, by = "Cell Name") %>%
  mutate(
    dormant_threshold = 0.5,  # Hz - cells below this at control are "dormant"
    is_dormant_at_control = control_hz < dormant_threshold,
    becomes_active = max_hz > 1.0,  # Hz
    dormant_to_active = is_dormant_at_control & becomes_active
  )

cat("\n=== DORMANT-TO-ACTIVE CELL IDENTIFICATION ===\n")
cat("Cells dormant at control (<0.5 Hz):", sum(cell_behavior$is_dormant_at_control, na.rm = TRUE), "\n")
cat("Cells that become active (>1 Hz at any dose):", sum(cell_behavior$dormant_to_active, na.rm = TRUE), "\n")

# Save dormant-to-active analysis
write.csv(cell_behavior, file.path(output_dir, "dormant_to_active_analysis.csv"), row.names = FALSE)
cat("Saved: dormant_to_active_analysis.csv\n")

# Per-rabbit analysis
cell_clusters <- data.frame(
  Cell_Name = final_model@group,
  cluster = clusters(final_model)
) %>% dplyr::distinct()

rabbit_mapping <- temp %>%
  dplyr::select(`Cell Name`, `Rabbit Number`) %>%
  dplyr::distinct() %>%
  dplyr::rename(Cell_Name = `Cell Name`, Rabbit_Number = `Rabbit Number`)

per_rabbit_analysis_df <- dplyr::left_join(
  cell_clusters,
  rabbit_mapping,
  by = "Cell_Name"
)

contingency_table <- table(
  per_rabbit_analysis_df$cluster,
  per_rabbit_analysis_df$Rabbit_Number
)

cat("\n=== CONTINGENCY TABLE: Population vs Rabbit ===\n")
print(contingency_table)

# Chi-squared test
cat("\n=== CHI-SQUARED TEST ===\n")
chi_result <- chisq.test(contingency_table)
print(chi_result)

# Per-rabbit plot
p_rabbit <- ggplot(per_rabbit_analysis_df,
       aes(x = factor(Rabbit_Number), fill = factor(cluster))) +
  geom_bar(position = "fill") +
  scale_fill_brewer(palette = "Set1") +
  labs(title = "Distribution of Cell Populations Across Rabbits",
       subtitle = "Raw Firing Rate (Hz) Analysis",
       x = "Rabbit Number",
       y = "Proportion of Cells",
       fill = "Population") +
  theme_bw(base_size = 14) +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave(file.path(output_dir, "06_population_by_rabbit.png"), p_rabbit,
       width = 10, height = 7, dpi = 150)
cat("Saved: 06_population_by_rabbit.png\n")

# Save summary statistics
sink(file.path(output_dir, "analysis_summary.txt"))
cat("=== SAN Cell Trajectory Analysis Summary - RAW Hz ===\n\n")
cat("Data file: UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx\n")
cat("Analysis date:", format(Sys.time()), "\n\n")
cat("Number of observations:", nrow(temp), "\n")
cat("Number of unique cells:", n_distinct(temp$`Cell Name`), "\n")
cat("Number of rabbits:", n_distinct(temp$`Rabbit Number`), "\n\n")
cat("Optimal number of populations (k):", k_best, "\n\n")
cat("Population assignments:\n")
print(table(posterior_df$Assigned_Population))
cat("\n\nModel parameters:\n")
print(parameters(final_model))
cat("\n\nContingency table (Population x Rabbit):\n")
print(contingency_table)
cat("\n\nChi-squared test p-value:", chi_result$p.value, "\n")
cat("\n\n=== DORMANT-TO-ACTIVE ANALYSIS ===\n")
cat("Dormant cells at control (<0.5 Hz):", sum(cell_behavior$is_dormant_at_control, na.rm = TRUE), "\n")
cat("Dormant cells that become active:", sum(cell_behavior$dormant_to_active, na.rm = TRUE), "\n")
sink()

cat("\nSaved: analysis_summary.txt\n")
cat("\n=== ANALYSIS COMPLETE ===\n")
cat("End time:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("All outputs saved to:", output_dir, "\n")
