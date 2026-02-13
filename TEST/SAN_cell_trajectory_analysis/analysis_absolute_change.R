# =============================================================================
# SAN Cell Trajectory Analysis - ABSOLUTE CHANGE FROM CONTROL
# This method is OPTIMAL for detecting dormant-to-active cells because:
# - Percent change fails when control = 0 (division by zero)
# - Absolute change shows clear positive values for dormant cells that activate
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
output_dir <- "outputs_absolute_change"
dir.create(output_dir, showWarnings = FALSE)

cat("=== SAN Cell Trajectory Analysis - ABSOLUTE CHANGE ===\n")
cat("This analysis is optimal for detecting dormant-to-active cells!\n")
cat("Start time:", format(Sys.time(), "%H:%M:%S"), "\n\n")

# Read Data (using raw Hz data file)
df <- read_xlsx("UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx",
                sheet = "calcium_analysis_long_format")

df <- df %>% mutate(
  `Average (Hz)` = as.numeric(as.character(`Average (Hz)`))
)

# Arrange and set factor levels (exclude Washout for trajectory analysis)
df <- df %>%
  arrange(`Rabbit Number`, `Cell Name`) %>%
  mutate(Dose = fct_relevel(Dose, "Control", "0.1 uM", "1 uM", "10 uM"))

# Calculate ABSOLUTE CHANGE from control for each cell
# This is the key transformation that preserves dormant-to-active information
df_with_control <- df %>%
  filter(Dose != "Washout") %>%
  group_by(`Rabbit Number`, `Cell Name`) %>%
  mutate(
    control_hz = `Average (Hz)`[Dose == "Control"],
    `Absolute Change (Hz)` = `Average (Hz)` - control_hz
  ) %>%
  ungroup()

# Filter out NA values AND Control (which is always 0 for absolute change)
temp <- df_with_control %>%
  filter(!is.na(`Absolute Change (Hz)`), Dose != "Control") %>%
  mutate(Dose = droplevels(Dose))  # Remove unused Control level

cat("Number of observations:", nrow(temp), "\n")
cat("Number of unique cells:", n_distinct(temp$`Cell Name`), "\n")
cat("Number of rabbits:", n_distinct(temp$`Rabbit Number`), "\n\n")

# Quick check - identify dormant cells that become active
dormant_to_active <- temp %>%
  group_by(`Cell Name`) %>%
  summarize(
    control_hz = first(control_hz),
    max_hz = max(`Average (Hz)`, na.rm = TRUE),
    max_change = max(`Absolute Change (Hz)`, na.rm = TRUE)
  ) %>%
  filter(control_hz < 0.5, max_hz > 1.0)  # Dormant (<0.5 Hz) that become active (>1 Hz)

cat("CRITICAL: Dormant cells that become active:", nrow(dormant_to_active), "\n")
cat("(These would be LOST with percent change due to division by zero!)\n\n")

# Plot raw data
p_raw <- ggplot(temp) +
  aes(x = Dose, y = `Absolute Change (Hz)`) +
  geom_point(alpha = 0.5, size = 2) +
  geom_line(aes(group = interaction(`Rabbit Number`, `Cell Name`)), alpha = 0.3) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red", linewidth = 1) +
  labs(title = "Raw Cell Trajectories - Absolute Change from Control",
       subtitle = "Each line = one cell | Red dashed = no change from control",
       x = "Carbachol Concentration",
       y = "Absolute Change (Hz from Control)") +
  theme_bw() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave(file.path(output_dir, "01_raw_trajectories.png"), p_raw, width = 10, height = 7, dpi = 150)
cat("Saved: 01_raw_trajectories.png\n")

# Highlight dormant-to-active cells in a separate plot
temp_with_type <- temp %>%
  left_join(
    temp %>%
      group_by(`Cell Name`) %>%
      summarize(
        control_hz = first(control_hz),
        max_hz = max(`Average (Hz)`, na.rm = TRUE)
      ) %>%
      mutate(cell_type = case_when(
        control_hz < 0.5 & max_hz > 1.0 ~ "Dormant-to-Active (NOVEL)",
        control_hz < 0.5 ~ "Dormant (stays dormant)",
        TRUE ~ "Active (classical response)"
      )),
    by = "Cell Name"
  )

p_colored <- ggplot(temp_with_type) +
  aes(x = Dose, y = `Absolute Change (Hz)`, color = cell_type) +
  geom_line(aes(group = interaction(`Rabbit Number`, `Cell Name`)), alpha = 0.6, linewidth = 0.8) +
  geom_point(alpha = 0.7, size = 2) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50", linewidth = 1) +
  scale_color_manual(values = c(
    "Dormant-to-Active (NOVEL)" = "red",
    "Dormant (stays dormant)" = "orange",
    "Active (classical response)" = "blue"
  )) +
  labs(title = "Cell Trajectories by Response Type",
       subtitle = "RED = Novel dormant-to-active population (focus of study)",
       x = "Carbachol Concentration",
       y = "Absolute Change (Hz from Control)",
       color = "Cell Type") +
  theme_bw(base_size = 12) +
  theme(
    axis.text.x = element_text(angle = 45, hjust = 1),
    legend.position = "top"
  )

ggsave(file.path(output_dir, "01b_trajectories_by_type.png"), p_colored, width = 12, height = 8, dpi = 150)
cat("Saved: 01b_trajectories_by_type.png\n")

# Run FlexMix clustering - REDUCED for speed
cat("\nRunning mixture model (k=1:10, nrep=5)...\n")
set.seed(100)
start_time <- Sys.time()

linear_model <- stepFlexmix(
  `Absolute Change (Hz)` ~ Dose | `Cell Name`,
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
write.csv(posterior_df, file.path(output_dir, "posteriors_absolute_change.csv"), row.names = FALSE)
cat("\nSaved: posteriors_absolute_change.csv\n")

# Get fitted values and create trajectory plot
fitted_values <- fitted(final_model)
predictions_df <- as.data.frame(fitted_values)
colnames(predictions_df) <- paste0("Prediction_Class_", 1:k_best)
plotting_df <- cbind(temp, predictions_df)

trajectory_summary <- plotting_df %>%
  tidyr::pivot_longer(
    cols = starts_with("Prediction_Class_"),
    names_to = "predicted_class_name",
    values_to = "predicted_change"
  ) %>%
  dplyr::mutate(cluster = as.numeric(gsub("Prediction_Class_", "", predicted_class_name))) %>%
  dplyr::group_by(cluster, Dose) %>%
  dplyr::summarise(mean_predicted_change = mean(predicted_change), .groups = 'drop')

# Calculate population sizes for legend
pop_sizes <- table(clusters(final_model)[!duplicated(final_model@group)])
pop_labels <- paste0("Pop ", 1:k_best, " (n=", pop_sizes, ")")

# Create clean trajectory plot
p_trajectories <- ggplot(trajectory_summary,
       aes(x = Dose, y = mean_predicted_change,
           group = cluster, color = factor(cluster))) +
  geom_line(linewidth = 2) +
  geom_point(size = 4) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  scale_color_brewer(palette = "Set1", labels = pop_labels) +
  labs(title = "Cell Population Trajectories - Absolute Change Analysis",
       subtitle = paste("Optimal k =", k_best, "populations identified by BIC"),
       x = "Carbachol Concentration",
       y = "Absolute Change (Hz from Control)",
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

# Identify which cluster contains the dormant-to-active cells
dormant_cells <- temp_with_type %>%
  filter(cell_type == "Dormant-to-Active (NOVEL)") %>%
  pull(`Cell Name`) %>%
  unique()

cluster_assignments <- data.frame(
  Cell_Name = final_model@group,
  cluster = clusters(final_model)
) %>% distinct()

dormant_cluster_distribution <- cluster_assignments %>%
  mutate(is_dormant_to_active = Cell_Name %in% dormant_cells) %>%
  group_by(cluster) %>%
  summarize(
    total_cells = n(),
    dormant_to_active = sum(is_dormant_to_active),
    pct_dormant_to_active = round(100 * dormant_to_active / total_cells, 1)
  )

cat("\n=== DORMANT-TO-ACTIVE CELLS BY CLUSTER ===\n")
print(dormant_cluster_distribution)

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
       subtitle = "Absolute Change Analysis",
       x = "Rabbit Number",
       y = "Proportion of Cells",
       fill = "Population") +
  theme_bw(base_size = 14) +
  theme(plot.title = element_text(hjust = 0.5, face = "bold"))

ggsave(file.path(output_dir, "06_population_by_rabbit.png"), p_rabbit,
       width = 10, height = 7, dpi = 150)
cat("Saved: 06_population_by_rabbit.png\n")

# Save detailed cell-level analysis with dormant/active classification
cell_summary <- temp_with_type %>%
  group_by(`Rabbit Number`, `Cell Name`) %>%
  summarize(
    control_hz = first(control_hz.x),
    max_hz = first(max_hz),
    cell_type = first(cell_type),
    .groups = 'drop'
  ) %>%
  left_join(cluster_assignments, by = c("Cell Name" = "Cell_Name"))

write.csv(cell_summary, file.path(output_dir, "cell_classification_summary.csv"), row.names = FALSE)
cat("Saved: cell_classification_summary.csv\n")

# Save summary statistics
sink(file.path(output_dir, "analysis_summary.txt"))
cat("=== SAN Cell Trajectory Analysis Summary - ABSOLUTE CHANGE ===\n\n")
cat("This method is OPTIMAL for detecting dormant-to-active cells!\n")
cat("Unlike percent change, absolute change handles cells with control Hz = 0\n\n")
cat("Data file: UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx\n")
cat("Analysis date:", format(Sys.time()), "\n\n")
cat("Number of observations:", nrow(temp), "\n")
cat("Number of unique cells:", n_distinct(temp$`Cell Name`), "\n")
cat("Number of rabbits:", n_distinct(temp$`Rabbit Number`), "\n\n")
cat("=== CRITICAL: DORMANT-TO-ACTIVE POPULATION ===\n")
cat("Number of dormant-to-active cells identified:", nrow(dormant_to_active), "\n")
cat("(Control Hz < 0.5, becomes > 1.0 Hz with carbachol)\n\n")
cat("Optimal number of populations (k):", k_best, "\n\n")
cat("Population assignments:\n")
print(table(posterior_df$Assigned_Population))
cat("\n\nDormant-to-active cells by cluster:\n")
print(dormant_cluster_distribution)
cat("\n\nModel parameters:\n")
print(parameters(final_model))
cat("\n\nContingency table (Population x Rabbit):\n")
print(contingency_table)
cat("\n\nChi-squared test p-value:", chi_result$p.value, "\n")
sink()

cat("\nSaved: analysis_summary.txt\n")
cat("\n=== ANALYSIS COMPLETE ===\n")
cat("End time:", format(Sys.time(), "%H:%M:%S"), "\n")
cat("All outputs saved to:", output_dir, "\n")
