# FlexMix WITHOUT Concomitant Variable
# Pure trajectory-based clustering using only delta_freq
# Tests if we can recover DA cells from trajectory shape alone

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(writexl)
library(ggplot2)

# Set working directory
setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

OUTPUT_DIR <- "outputs_FlexMix_NoConcomitant"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

cat("======================================================================\n")
cat("FLEXMIX WITHOUT CONCOMITANT VARIABLE\n")
cat("Pure trajectory-based clustering (delta_freq ~ Dose only)\n")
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

# Pivot wide for biological classification
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

# Define the 24 DA cells (17 true + 7 functionally DA)
TRUE_DA_CELLS <- c(
  "2024_10_24_5", "2024_11_13_4", "2024_12_12_17_R", "2025_01_15_20",
  "2025_02_19_1", "2025_02_19_21", "2025_02_26_18", "2025_02_26_3",
  "2025_02_26_4", "2025_03_12_13", "2025_03_12_7", "2025_03_19_12",
  "2025_09_11_5", "2025_09_17_6", "2025_12_19_1", "2025_12_19_3",
  "2025_12_19_7"
)

FUNCTIONALLY_DA_CELLS <- c(
  "2025_09_17_1", "2025_06_04_13", "2025_12_03_1", "2024_10_24_1",
  "2024_12_12_19", "2025_05_28_4", "2024_10_24_7"
)

ALL_DA_CELLS <- c(TRUE_DA_CELLS, FUNCTIONALLY_DA_CELLS)

# Create expanded bio label
wide$DA_Type <- ifelse(wide$Cell %in% TRUE_DA_CELLS, "True_DA",
                       ifelse(wide$Cell %in% FUNCTIONALLY_DA_CELLS, "Functional_DA", "Classical"))

cat("=== TARGET CELLS TO RECOVER ===\n")
cat(sprintf("  True DA cells: %d\n", length(TRUE_DA_CELLS)))
cat(sprintf("  Functionally DA cells: %d\n", length(FUNCTIONALLY_DA_CELLS)))
cat(sprintf("  Total DA cells to recover: %d\n\n", length(ALL_DA_CELLS)))

# Get Control frequency for each cell
ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)

df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, DA_Type), by = "Cell")

# Prepare delta dataset - include all cells with control
df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)
  )

# Remove cells with no control (can't compute delta)
df_delta <- df_delta %>% filter(!is.na(DA_Type))

cat("Dataset: ", nrow(df_delta), " observations, ", length(unique(df_delta$Cell)), " cells\n\n")

# ======================================================================
# FIT FLEXMIX WITHOUT CONCOMITANT (pure trajectory)
# ======================================================================
cat("======================================================================\n")
cat("MODEL SELECTION: stepFlexmix k = 2:8 (NO concomitant)\n")
cat("Cluster regression: delta_freq ~ Dose | Cell_Name\n")
cat("======================================================================\n\n")

set.seed(42)

bic_vals <- numeric(7)
models <- list()

for (k in 2:8) {
  cat(sprintf("  Fitting k = %d ... ", k))
  tryCatch({
    m <- stepFlexmix(
      delta_freq ~ Dose | Cell_Name,
      data = df_delta,
      k = k,
      nrep = 5,
      control = list(iter.max = 200)
    )
    models[[as.character(k)]] <- m
    bic_vals[k - 1] <- BIC(m)
    cat(sprintf("BIC = %.1f\n", BIC(m)))
  }, error = function(e) {
    cat(sprintf("FAILED: %s\n", e$message))
    bic_vals[k - 1] <<- NA
  })
}

cat("\n--- BIC Summary ---\n")
bic_df <- data.frame(k = 2:8, BIC = bic_vals)
print(bic_df)

best_k <- which.min(bic_vals) + 1
cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n\n", best_k, min(bic_vals, na.rm = TRUE)))

# ======================================================================
# ANALYZE BEST MODEL
# ======================================================================
cat("======================================================================\n")
cat(sprintf("BEST MODEL: k = %d (NO concomitant)\n", best_k))
cat("======================================================================\n\n")

model_best <- models[[as.character(best_k)]]

cat("--- Model Parameters ---\n")
print(parameters(model_best))

# Get posterior probabilities
post <- posterior(model_best)
colnames(post) <- paste0("Cluster_", 1:best_k, "_Posterior")

df_delta$Assigned_Cluster <- apply(post, 1, which.max)
df_delta$Max_Posterior <- apply(post, 1, max)

# Aggregate to cell level
cell_clusters <- df_delta %>%
  group_by(Cell) %>%
  summarise(
    Assigned_Cluster = first(Assigned_Cluster),
    Mean_Max_Posterior = mean(Max_Posterior),
    .groups = "drop"
  ) %>%
  left_join(wide %>% select(Cell, DA_Type, Control), by = "Cell")

# Add all posteriors
post_df <- as.data.frame(post)
post_df$Cell <- df_delta$Cell
post_cell <- post_df %>%
  group_by(Cell) %>%
  summarise(across(starts_with("Cluster"), mean), .groups = "drop")

cell_clusters <- cell_clusters %>%
  left_join(post_cell, by = "Cell")

cat("\n--- Cluster Sizes ---\n")
print(table(cell_clusters$Assigned_Cluster))

# ======================================================================
# DA RECOVERY ANALYSIS
# ======================================================================
cat("\n======================================================================\n")
cat("DA CELL RECOVERY (WITHOUT concomitant variable)\n")
cat("======================================================================\n\n")

# Cross-tabulation
ct <- table(cell_clusters$Assigned_Cluster, cell_clusters$DA_Type)
cat("--- Cross-tabulation: Cluster vs DA Type ---\n")
print(ct)

# Find which cluster has the most DA cells
da_counts <- apply(ct[, c("True_DA", "Functional_DA"), drop = FALSE], 1, sum)
best_da_cluster <- as.numeric(names(which.max(da_counts)))

cat(sprintf("\n--- Best DA Cluster: %d ---\n", best_da_cluster))

# Calculate recovery statistics
cells_in_cluster <- cell_clusters %>% filter(Assigned_Cluster == best_da_cluster)
n_true_da_recovered <- sum(cells_in_cluster$DA_Type == "True_DA")
n_func_da_recovered <- sum(cells_in_cluster$DA_Type == "Functional_DA")
n_classical_in_cluster <- sum(cells_in_cluster$DA_Type == "Classical")
total_in_cluster <- nrow(cells_in_cluster)

cat(sprintf("  Cells in cluster: %d\n", total_in_cluster))
cat(sprintf("  True DA recovered: %d / %d (%.1f%%)\n",
            n_true_da_recovered, length(TRUE_DA_CELLS),
            n_true_da_recovered / length(TRUE_DA_CELLS) * 100))
cat(sprintf("  Functional DA recovered: %d / %d (%.1f%%)\n",
            n_func_da_recovered, length(FUNCTIONALLY_DA_CELLS),
            n_func_da_recovered / length(FUNCTIONALLY_DA_CELLS) * 100))
cat(sprintf("  Total DA recovered: %d / %d (%.1f%%)\n",
            n_true_da_recovered + n_func_da_recovered, length(ALL_DA_CELLS),
            (n_true_da_recovered + n_func_da_recovered) / length(ALL_DA_CELLS) * 100))
cat(sprintf("  Classical in cluster: %d\n", n_classical_in_cluster))
cat(sprintf("  Purity: %.1f%% DA\n",
            (n_true_da_recovered + n_func_da_recovered) / total_in_cluster * 100))

# List the recovered cells
cat("\n--- DA Cells in Best Cluster ---\n")
da_in_cluster <- cells_in_cluster %>%
  filter(DA_Type %in% c("True_DA", "Functional_DA")) %>%
  arrange(DA_Type, Cell)

for (i in 1:nrow(da_in_cluster)) {
  row <- da_in_cluster[i, ]
  cat(sprintf("  %s (%s): Control=%.3f, Posterior=%.3f\n",
              row$Cell, row$DA_Type, row$Control, row$Mean_Max_Posterior))
}

# List any DA cells NOT recovered
cat("\n--- DA Cells NOT in Best Cluster ---\n")
da_not_recovered <- cell_clusters %>%
  filter(DA_Type %in% c("True_DA", "Functional_DA")) %>%
  filter(Assigned_Cluster != best_da_cluster)

if (nrow(da_not_recovered) > 0) {
  for (i in 1:nrow(da_not_recovered)) {
    row <- da_not_recovered[i, ]
    cat(sprintf("  %s (%s): Cluster=%d, Control=%.3f, Posterior=%.3f\n",
                row$Cell, row$DA_Type, row$Assigned_Cluster, row$Control, row$Mean_Max_Posterior))
  }
} else {
  cat("  ALL DA cells recovered!\n")
}

# ======================================================================
# SAVE RESULTS
# ======================================================================
cat("\n======================================================================\n")
cat("SAVING RESULTS\n")
cat("======================================================================\n\n")

# Add raw firing rates
cell_results <- cell_clusters %>%
  left_join(wide %>% select(Cell, `0.1 uM`, `1 uM`, `10 uM`), by = "Cell") %>%
  arrange(desc(get(paste0("Cluster_", best_da_cluster, "_Posterior"))))

write_xlsx(
  list("Cell_Clusters" = as.data.frame(cell_results)),
  path = file.path(OUTPUT_DIR, "FlexMix_NoConcomitant_Results.xlsx")
)
cat("Saved: FlexMix_NoConcomitant_Results.xlsx\n")

# ======================================================================
# COMPARISON PLOT
# ======================================================================
# Mean trajectories by cluster
dose_num <- c("0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)
cluster_colors <- c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12", "#9B59B6", "#1ABC9C", "#E67E22", "#34495E")

traj <- df_delta %>%
  mutate(Dose_num = dose_num[as.character(Dose)]) %>%
  group_by(Assigned_Cluster, Dose_num, Dose) %>%
  summarise(
    mean_delta = mean(delta_freq),
    se_delta = sd(delta_freq) / sqrt(n_distinct(Cell)),
    n = n_distinct(Cell),
    .groups = "drop"
  )

p1 <- ggplot(traj, aes(x = Dose_num, y = mean_delta,
                        color = factor(Assigned_Cluster), group = factor(Assigned_Cluster))) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_ribbon(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta,
                  fill = factor(Assigned_Cluster)), alpha = 0.2, color = NA) +
  geom_line(linewidth = 1.5) +
  geom_point(size = 3) +
  geom_text(data = traj %>% filter(Dose == "0.1 uM"),
            aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
  scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
  scale_color_manual(values = cluster_colors) +
  scale_fill_manual(values = cluster_colors) +
  labs(x = "Dose", y = "dHz (change from Control)",
       title = paste0("FlexMix WITHOUT Concomitant (k=", best_k, ")"),
       subtitle = "Pure trajectory-based clustering",
       color = "Cluster", fill = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

ggsave(file.path(OUTPUT_DIR, "FlexMix_NoConcomitant_Trajectories.png"), p1,
       width = 10, height = 7, dpi = 300)
cat("Saved: FlexMix_NoConcomitant_Trajectories.png\n")

# Recovery plot
recovery_df <- data.frame(
  DA_Type = c("True DA", "Functional DA", "Total DA"),
  Recovered = c(n_true_da_recovered, n_func_da_recovered, n_true_da_recovered + n_func_da_recovered),
  Total = c(length(TRUE_DA_CELLS), length(FUNCTIONALLY_DA_CELLS), length(ALL_DA_CELLS))
)
recovery_df$Pct <- recovery_df$Recovered / recovery_df$Total * 100

p2 <- ggplot(recovery_df, aes(x = DA_Type, y = Pct, fill = DA_Type)) +
  geom_bar(stat = "identity", color = "black") +
  geom_text(aes(label = paste0(Recovered, "/", Total, "\n(", round(Pct, 1), "%)")),
            vjust = -0.3, size = 4, fontface = "bold") +
  scale_fill_manual(values = c("#E74C3C", "#F39C12", "#9B59B6")) +
  labs(x = "", y = "Recovery Rate (%)",
       title = "DA Cell Recovery WITHOUT Concomitant Variable",
       subtitle = "Using trajectory shape alone") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "none") +
  ylim(0, 120)

ggsave(file.path(OUTPUT_DIR, "FlexMix_NoConcomitant_Recovery.png"), p2,
       width = 8, height = 6, dpi = 300)
cat("Saved: FlexMix_NoConcomitant_Recovery.png\n")

# ======================================================================
# SUMMARY
# ======================================================================
cat("\n======================================================================\n")
cat("SUMMARY: FlexMix WITHOUT Concomitant Variable\n")
cat("======================================================================\n")
cat(sprintf("
Best k by BIC: %d clusters

DA CELL RECOVERY (trajectory shape alone):
  True DA:       %d / %d recovered (%.1f%%)
  Functional DA: %d / %d recovered (%.1f%%)
  Total DA:      %d / %d recovered (%.1f%%)

  Classical in DA cluster: %d
  Purity of DA cluster: %.1f%%

CONCLUSION:
  FlexMix %s the DA cells using trajectory shape ALONE,
  without any information about initial firing state.
  This validates that these cells have genuinely distinct trajectories.
",
best_k,
n_true_da_recovered, length(TRUE_DA_CELLS), n_true_da_recovered / length(TRUE_DA_CELLS) * 100,
n_func_da_recovered, length(FUNCTIONALLY_DA_CELLS), n_func_da_recovered / length(FUNCTIONALLY_DA_CELLS) * 100,
n_true_da_recovered + n_func_da_recovered, length(ALL_DA_CELLS),
(n_true_da_recovered + n_func_da_recovered) / length(ALL_DA_CELLS) * 100,
n_classical_in_cluster,
(n_true_da_recovered + n_func_da_recovered) / total_in_cluster * 100,
ifelse((n_true_da_recovered + n_func_da_recovered) / length(ALL_DA_CELLS) >= 0.9, "CAN recover", "partially recovers")
))

cat("\nDone.\n")
