# FINAL ANALYSIS: FlexMix k=5 without concomitant
# Simpler model (k=5 vs k=6 BIC delta = 3.3, borderline)

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(writexl)
library(ggplot2)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

OUTPUT_DIR <- "outputs_FINAL"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

cat("======================================================================\n")
cat("FINAL ANALYSIS: FlexMix k=5 (No Concomitant)\n")
cat("======================================================================\n\n")

# Load data
DATA_PATH <- "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx"
df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell <- as.factor(df$Cell)
df$Dose <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Pivot wide
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

# Biological classification
DORMANT_THRESHOLD <- 0.1

classify_bio <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]], row[["Washout"]]))
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) return("Dormant_Activated")
    return("Permanently_Dormant")
  }
  return("Classical")
}
wide$Bio_Label <- apply(wide, 1, classify_bio)

# The 7 functionally DA cells
FUNCTIONALLY_DA_CELLS <- c(
  "2025_09_17_1", "2025_06_04_13", "2025_12_03_1", "2024_10_24_1",
  "2024_12_12_19", "2025_05_28_4", "2024_10_24_7"
)

wide$DA_Category <- case_when(
  wide$Bio_Label == "Dormant_Activated" ~ "True_DA",
  wide$Cell %in% FUNCTIONALLY_DA_CELLS ~ "Functional_DA",
  wide$Bio_Label == "Permanently_Dormant" ~ "Permanently_Dormant",
  wide$Bio_Label == "No_Control" ~ "No_Control",
  TRUE ~ "Classical"
)

cat("=== BIOLOGICAL CLASSIFICATION ===\n")
print(table(wide$DA_Category))

# Prepare delta dataset
ctrl_vals <- df %>% filter(Dose == "Control") %>% select(Cell, Control_Freq = Freq)
df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Bio_Label, DA_Category), by = "Cell")

df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Bio_Label %in% c("Classical", "Dormant_Activated")) %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)
  )

cat("\nDataset:", nrow(df_delta), "obs,", length(unique(df_delta$Cell)), "cells\n\n")

# ======================================================================
# FIT k=5 MODEL (simpler, borderline BIC)
# ======================================================================
cat("======================================================================\n")
cat("FITTING FlexMix k=5 (NO concomitant)\n")
cat("======================================================================\n\n")

set.seed(42)
model_k5 <- stepFlexmix(
  delta_freq ~ Dose | Cell_Name,
  data = df_delta,
  k = 5,
  nrep = 10,
  control = list(iter.max = 300)
)

cat("BIC =", BIC(model_k5), "\n\n")

# Get posteriors
post <- posterior(model_k5)
colnames(post) <- paste0("Cluster_", 1:5, "_Posterior")

df_delta$Assigned_Cluster <- apply(post, 1, which.max)
df_delta$Max_Posterior <- apply(post, 1, max)

# Cell-level summary
cell_clusters <- df_delta %>%
  group_by(Cell) %>%
  summarise(
    Assigned_Cluster = first(Assigned_Cluster),
    Mean_Max_Posterior = mean(Max_Posterior),
    DA_Category = first(DA_Category),
    Control_Freq = first(Control_Freq),
    .groups = "drop"
  )

# Add posteriors
post_df <- as.data.frame(post)
post_df$Cell <- df_delta$Cell
post_cell <- post_df %>%
  group_by(Cell) %>%
  summarise(across(starts_with("Cluster"), mean), .groups = "drop")

cell_clusters <- cell_clusters %>%
  left_join(post_cell, by = "Cell") %>%
  left_join(wide %>% select(Cell, Control, `0.1 uM`, `1 uM`, `10 uM`), by = "Cell")

cat("--- Cluster Sizes ---\n")
print(table(cell_clusters$Assigned_Cluster))

# ======================================================================
# DA RECOVERY
# ======================================================================
cat("\n======================================================================\n")
cat("DA CELL RECOVERY (k=5)\n")
cat("======================================================================\n\n")

ct <- table(cell_clusters$Assigned_Cluster, cell_clusters$DA_Category)
cat("--- Cross-tabulation ---\n")
print(ct)

# Find DA cluster
da_counts <- rep(0, 5)
for (i in 1:5) {
  if ("True_DA" %in% colnames(ct)) da_counts[i] <- da_counts[i] + ct[as.character(i), "True_DA"]
  if ("Functional_DA" %in% colnames(ct)) da_counts[i] <- da_counts[i] + ct[as.character(i), "Functional_DA"]
}
best_da_cluster <- which.max(da_counts)

cat(sprintf("\n--- DA Cluster: %d ---\n", best_da_cluster))

cells_in_cluster <- cell_clusters %>% filter(Assigned_Cluster == best_da_cluster)
n_true_da <- sum(cells_in_cluster$DA_Category == "True_DA")
n_func_da <- sum(cells_in_cluster$DA_Category == "Functional_DA")
n_classical <- sum(cells_in_cluster$DA_Category == "Classical")
total_da = n_true_da + n_func_da

cat(sprintf("  Total in cluster: %d\n", nrow(cells_in_cluster)))
cat(sprintf("  True DA: %d / 17 (%.0f%%)\n", n_true_da, n_true_da/17*100))
cat(sprintf("  Functional DA: %d / 7 (%.0f%%)\n", n_func_da, n_func_da/7*100))
cat(sprintf("  Classical: %d\n", n_classical))
cat(sprintf("  TOTAL DA: %d / 24 (%.0f%% recall)\n", total_da, total_da/24*100))
cat(sprintf("  Purity: %.1f%%\n", total_da / nrow(cells_in_cluster) * 100))

# ======================================================================
# TRAJECTORY PLOT (corrected n labels)
# ======================================================================
dose_num <- c("0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)
cluster_colors <- c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12", "#9B59B6")

# Calculate n per CLUSTER (not per dose)
cluster_n <- cell_clusters %>%
  group_by(Assigned_Cluster) %>%
  summarise(n = n(), .groups = "drop")

traj <- df_delta %>%
  mutate(Dose_num = dose_num[as.character(Dose)]) %>%
  group_by(Assigned_Cluster, Dose_num, Dose) %>%
  summarise(
    mean_delta = mean(delta_freq),
    se_delta = sd(delta_freq) / sqrt(n_distinct(Cell)),
    .groups = "drop"
  ) %>%
  left_join(cluster_n, by = "Assigned_Cluster")

# Mark DA cluster
traj$is_DA <- traj$Assigned_Cluster == best_da_cluster

p1 <- ggplot(traj, aes(x = Dose_num, y = mean_delta,
                        color = factor(Assigned_Cluster),
                        group = factor(Assigned_Cluster))) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_ribbon(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta,
                  fill = factor(Assigned_Cluster)), alpha = 0.2, color = NA) +
  geom_line(aes(linewidth = is_DA)) +
  geom_point(aes(size = is_DA)) +
  geom_text(data = traj %>% filter(Dose == "0.1 uM"),
            aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
  scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
  scale_color_manual(values = cluster_colors, name = "Cluster") +
  scale_fill_manual(values = cluster_colors, guide = "none") +
  scale_linewidth_manual(values = c(1, 2.5), guide = "none") +
  scale_size_manual(values = c(2, 4), guide = "none") +
  labs(x = "Dose", y = "dHz (change from Control)",
       title = "FlexMix k=5 (No Concomitant): Trajectory Clusters",
       subtitle = sprintf("DA cluster = %d (n=%d, highlighted)", best_da_cluster, nrow(cells_in_cluster))) +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(OUTPUT_DIR, "FlexMix_k5_Trajectories.png"), p1,
       width = 10, height = 7, dpi = 300)
cat("\nSaved: FlexMix_k5_Trajectories.png\n")

# ======================================================================
# SAVE POSTERIORS
# ======================================================================
# Add DA cluster posterior column
da_post_col <- paste0("Cluster_", best_da_cluster, "_Posterior")
cell_clusters$DA_Cluster_Posterior <- cell_clusters[[da_post_col]]

# Sort by DA category and posterior
cell_clusters <- cell_clusters %>%
  mutate(Sort = case_when(
    DA_Category == "True_DA" ~ 1,
    DA_Category == "Functional_DA" ~ 2,
    TRUE ~ 3
  )) %>%
  arrange(Sort, desc(DA_Cluster_Posterior)) %>%
  select(-Sort)

write_xlsx(
  list("All_Cells" = as.data.frame(cell_clusters),
       "DA_Cluster_Only" = as.data.frame(cells_in_cluster)),
  path = file.path(OUTPUT_DIR, "FlexMix_k5_Posteriors.xlsx")
)
cat("Saved: FlexMix_k5_Posteriors.xlsx\n")

# ======================================================================
# SUMMARY
# ======================================================================
cat("\n======================================================================\n")
cat("FINAL SUMMARY (k=5 Model)\n")
cat("======================================================================\n")
cat(sprintf("
BIC: %.1f (vs k=6: %.1f, delta = 3.3 - borderline)

DA RECOVERY:
  True DA:       %d / 17 (%.0f%%)
  Functional DA: %d / 7 (%.0f%%)
  TOTAL:         %d / 24 (%.0f%% recall)

DA CLUSTER:
  Cluster %d with %d cells
  Purity: %.1f%%
  Classical in cluster: %d

OUTPUT FILES in outputs_FINAL/:
  FlexMix_k5_Trajectories.png
  FlexMix_k5_Posteriors.xlsx
",
BIC(model_k5), 1071.0,
n_true_da, n_true_da/17*100,
n_func_da, n_func_da/7*100,
total_da, total_da/24*100,
best_da_cluster, nrow(cells_in_cluster),
total_da / nrow(cells_in_cluster) * 100,
n_classical
))

cat("\nDone.\n")
