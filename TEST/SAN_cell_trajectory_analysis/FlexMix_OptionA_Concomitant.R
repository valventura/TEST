# ============================================================
# FlexMix Analysis: Option A — Concomitant Membership Model
# ============================================================
#
# Control_Freq predicts cluster MEMBERSHIP probability via
# multinomial logit (FLXPmultinom). Clusters are defined by
# trajectory shape (dHz ~ Dose). Starting state helps sort
# cells into the right cluster without affecting cluster shape.
#
# This is the recommended approach for the paper:
#   - Most interpretable for reviewers
#   - Clean separation of "what clusters look like" vs
#     "which cells belong where"
# ============================================================

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(ggplot2)
library(gridExtra)

# Output directory
OUTPUT_DIR <- "outputs_FlexMix_OptionA"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

# Redirect output to file AND console
sink_file <- file.path(OUTPUT_DIR, "FlexMix_OptionA_output.txt")
sink(sink_file, split = TRUE)

cat(strrep("=", 70), "\n")
cat("FLEXMIX OPTION A: CONCOMITANT MEMBERSHIP MODEL\n")
cat("Was_Firing (binary) predicts cluster membership\n")
cat("Cluster regression: delta_freq ~ Dose | Cell_Name\n")
cat(strrep("=", 70), "\n\n")


# ============================================================
# 1. LOAD AND PREPARE DATA
# ============================================================
DATA_PATH <- "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx"

df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell   <- as.factor(df$Cell)
df$Dose   <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Pivot wide for biological classification (validation only)
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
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
wide$Bio_Label <- apply(wide, 1, classify)

cat("=== BIOLOGICAL LABELS (for validation — NOT fed to FlexMix) ===\n")
print(table(wide$Bio_Label))

# Get Control frequency for each cell
ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)

df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Bio_Label), by = "Cell")


# ============================================================
# 2. PREPARE DATASET: dHz at drug doses only
# ============================================================
df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Bio_Label %in% c("Classical", "Dormant_Activated")) %>%  # Exclude Permanently_Dormant (match ANOVA)
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)  # Drop unused factor levels
  )

cat("\ndHz dataset:", nrow(df_delta), "observations,",
    length(unique(df_delta$Cell)), "cells\n")

# Binary transform for concomitant model
df_delta <- df_delta %>%
  mutate(
    Was_Firing = as.numeric(Control_Freq > 0)
  )

cat("\n--- DATA DIAGNOSTICS ---\n")
cat("delta_freq range:", range(df_delta$delta_freq, na.rm = TRUE), "\n")
cat("Any NA in delta_freq:", sum(is.na(df_delta$delta_freq)), "\n")
cat("Dose levels:", levels(df_delta$Dose), "\n")
cat("Was_Firing distribution:", table(df_delta$Was_Firing[!duplicated(df_delta$Cell)]), "\n\n")


# ============================================================
# 3. MODEL SELECTION: Search k = 2 to 8
# ============================================================
cat(strrep("=", 70), "\n")
cat("MODEL SELECTION: stepFlexmix k = 2:8\n")
cat("  Cluster regression: delta_freq ~ Dose | Cell_Name\n")
cat("  Membership predictor: FLXPmultinom(~ Was_Firing)\n")
cat(strrep("=", 70), "\n\n")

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
      concomitant = FLXPmultinom(~ Was_Firing),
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

# Report BIC table
cat("\n--- BIC Summary ---\n")
bic_df <- data.frame(k = 2:8, BIC = bic_vals)
print(bic_df)

if (all(is.na(bic_vals))) {
  cat("\nALL MODELS FAILED TO CONVERGE.\n")
  cat("This may be due to numerical issues with the concomitant model.\n")
  sink()
  stop("No models converged. Check data or try different transforms.")
}

best_k <- which.min(bic_vals) + 1
cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_k, min(bic_vals, na.rm = TRUE)))


# ============================================================
# 4. BIC PLOT
# ============================================================
png(file.path(OUTPUT_DIR, "FlexMix_OptionA_BIC.png"), width = 700, height = 500)
par(mar = c(5, 4, 4, 2))

plot(2:8, bic_vals, type = "b", col = "#E74C3C", lwd = 2.5, pch = 16, cex = 1.8,
     xlab = "Number of clusters (k)", ylab = "BIC",
     main = "Option A: Concomitant Model — BIC by k")
points(best_k, bic_vals[best_k - 1], col = "black", pch = 1, cex = 3, lwd = 2)
text(best_k, bic_vals[best_k - 1], labels = paste0("Best: k=", best_k),
     pos = 3, offset = 1, cex = 1.1, font = 2)
grid()

dev.off()
cat("\nSaved:", file.path(OUTPUT_DIR, "FlexMix_OptionA_BIC.png"), "\n")


# ============================================================
# 5. ANALYZE BEST MODEL
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat(sprintf("BEST MODEL: k = %d\n", best_k))
cat(strrep("=", 70), "\n\n")

model_best <- models[[as.character(best_k)]]

cat("--- Model Parameters (cluster-specific regression coefficients) ---\n")
print(parameters(model_best))

cat("\n--- Concomitant Model (how Was_Firing predicts membership) ---\n")
print(model_best@concomitant)

# Assign clusters via posterior probabilities
post <- posterior(model_best)
df_delta$Cluster <- apply(post, 1, which.max)

# Cluster sizes
cell_clusters <- df_delta %>%
  group_by(Cell) %>%
  summarise(Cluster = first(Cluster), .groups = "drop")
cat("\n--- Cluster Sizes ---\n")
print(table(cell_clusters$Cluster))

# Cluster summary by dose
cluster_summary <- df_delta %>%
  group_by(Cluster, Dose) %>%
  summarise(
    n_cells = n_distinct(Cell),
    mean_delta = mean(delta_freq, na.rm = TRUE),
    sd_delta = sd(delta_freq, na.rm = TRUE),
    mean_ctrl = mean(Control_Freq, na.rm = TRUE),
    .groups = "drop"
  )

cat("\n--- Cluster Summary (dHz by Dose) ---\n")
print(as.data.frame(cluster_summary))

# Raw Hz summary
df_raw_for_summary <- df %>%
  filter(Cell %in% df_delta$Cell) %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  left_join(cell_clusters, by = "Cell")

raw_summary <- df_raw_for_summary %>%
  group_by(Cluster, Dose) %>%
  summarise(
    n_cells = n_distinct(Cell),
    mean_Hz = mean(Freq, na.rm = TRUE),
    sd_Hz = sd(Freq, na.rm = TRUE),
    .groups = "drop"
  )

cat("\n--- Cluster Summary (Raw Hz by Dose) ---\n")
print(as.data.frame(raw_summary))


# ============================================================
# 6. CROSS-TAB: Cluster vs Biological Label
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("VALIDATION: Cluster vs Biological Label\n")
cat(strrep("=", 70), "\n\n")

cell_validation <- cell_clusters %>%
  left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

ct <- table(cell_validation$Cluster, cell_validation$Bio_Label)
cat("--- Cross-tabulation ---\n")
print(ct)

# DA recovery statistics
if ("Dormant_Activated" %in% colnames(ct)) {
  da_col <- ct[, "Dormant_Activated"]
  best_da_cluster <- which.max(da_col)
  total_in_cluster <- sum(ct[best_da_cluster, ])
  purity <- da_col[best_da_cluster] / total_in_cluster
  recall <- da_col[best_da_cluster] / sum(da_col)

  cat(sprintf("\n--- DA Recovery ---\n"))
  cat(sprintf("  Best DA cluster: %d\n", best_da_cluster))
  cat(sprintf("  Cells in cluster: %d\n", total_in_cluster))
  cat(sprintf("  DA cells found: %d / %d\n", da_col[best_da_cluster], sum(da_col)))
  cat(sprintf("  Purity: %.1f%% (fraction of cluster that is DA)\n", purity * 100))
  cat(sprintf("  Recall: %.1f%% (fraction of all DA cells captured)\n", recall * 100))
}


# ============================================================
# 7. TRAJECTORY PLOTS
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("GENERATING FIGURES\n")
cat(strrep("=", 70), "\n\n")

dose_num <- c("0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)
cluster_palette <- c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12",
                     "#9B59B6", "#1ABC9C", "#E67E22", "#34495E")

# --- Panel 1: Mean dHz trajectories ---
traj <- df_delta %>%
  mutate(Dose_num = dose_num[as.character(Dose)]) %>%
  group_by(Cluster, Dose_num, Dose) %>%
  summarise(
    mean_delta = mean(delta_freq),
    se_delta = sd(delta_freq) / sqrt(n_distinct(Cell)),
    n = n_distinct(Cell),
    .groups = "drop"
  )

p1 <- ggplot(traj, aes(x = Dose_num, y = mean_delta,
                        color = factor(Cluster), group = factor(Cluster))) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_ribbon(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta,
                  fill = factor(Cluster)), alpha = 0.2, color = NA) +
  geom_line(linewidth = 1.5) +
  geom_point(size = 3) +
  geom_text(data = traj %>% filter(Dose == "0.1 uM"),
            aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
  scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
  scale_color_manual(values = cluster_palette) +
  scale_fill_manual(values = cluster_palette) +
  labs(x = "Dose", y = "dHz (change from Control)",
       title = paste0("Option A: Concomitant Model (k=", best_k, ")"),
       subtitle = "Mean cluster trajectories (+/- SEM)",
       color = "Cluster", fill = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# --- Panel 2: Individual cell trajectories ---
df_delta_plot <- df_delta %>%
  mutate(Dose_num = dose_num[as.character(Dose)])

p2 <- ggplot(df_delta_plot, aes(x = Dose_num, y = delta_freq,
                                 group = Cell, color = factor(Cluster))) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_line(alpha = 0.15, linewidth = 0.4) +
  geom_line(data = traj, aes(x = Dose_num, y = mean_delta,
                               group = factor(Cluster)),
            linewidth = 2, alpha = 0.9) +
  scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
  scale_color_manual(values = cluster_palette) +
  labs(x = "Dose", y = "dHz (change from Control)",
       title = "Individual Cell Trajectories",
       subtitle = "Thin lines = cells, thick = cluster means",
       color = "Cluster") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# --- Panel 3: Cross-tab heatmap ---
ct_df <- as.data.frame(ct)
colnames(ct_df) <- c("Cluster", "Bio_Label", "Count")

p3 <- ggplot(ct_df, aes(x = Bio_Label, y = factor(Cluster), fill = Count)) +
  geom_tile(color = "white", linewidth = 1) +
  geom_text(aes(label = Count), size = 5, fontface = "bold") +
  scale_fill_gradient(low = "white", high = "#E74C3C") +
  labs(x = "Biological Label", y = "FlexMix Cluster",
       title = "Cluster vs Bio Label",
       subtitle = "Validation: does unsupervised match supervised?") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        axis.text.x = element_text(angle = 30, hjust = 1))

# Save multi-panel figure
combined <- grid.arrange(
  p1, p2, p3, ncol = 3,
  top = grid::textGrob(
    "FlexMix Option A: Concomitant Membership Model",
    gp = grid::gpar(fontsize = 15, fontface = "bold")
  )
)

ggsave(file.path(OUTPUT_DIR, "FlexMix_OptionA_3panel.png"), combined,
       width = 20, height = 7, dpi = 300)
cat("Saved:", file.path(OUTPUT_DIR, "FlexMix_OptionA_3panel.png"), "\n")


# ============================================================
# 8. SENSITIVITY ANALYSIS: Force k=2 (Maltsev framework)
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("SENSITIVITY ANALYSIS: Force k=2\n")
cat("Does the concomitant model recover Classical vs Reserve at k=2?\n")
cat(strrep("=", 70), "\n\n")

set.seed(42)
tryCatch({
  m2 <- stepFlexmix(
    delta_freq ~ Dose | Cell_Name,
    data = df_delta,
    k = 2, nrep = 20,
    concomitant = FLXPmultinom(~ Was_Firing),
    control = list(iter.max = 500)
  )

  cat("--- k=2 Model Parameters ---\n")
  print(parameters(m2))

  cat("\n--- k=2 Concomitant Model ---\n")
  print(m2@concomitant)

  post2 <- posterior(m2)
  df_delta$Cluster_k2 <- apply(post2, 1, which.max)

  cell_k2 <- df_delta %>%
    group_by(Cell) %>%
    summarise(Cluster_k2 = first(Cluster_k2), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

  ct_k2 <- table(cell_k2$Cluster_k2, cell_k2$Bio_Label)
  cat("\n--- Cross-tab: k=2 Cluster vs Biological Label ---\n")
  print(ct_k2)

  # Trajectory for k=2
  traj_k2 <- df_delta %>%
    mutate(Dose_num = dose_num[as.character(Dose)]) %>%
    group_by(Cluster_k2, Dose_num, Dose) %>%
    summarise(
      mean_delta = mean(delta_freq),
      se_delta = sd(delta_freq) / sqrt(n_distinct(Cell)),
      n = n_distinct(Cell),
      .groups = "drop"
    )

  p_k2 <- ggplot(traj_k2, aes(x = Dose_num, y = mean_delta,
                                color = factor(Cluster_k2),
                                group = factor(Cluster_k2))) +
    geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    geom_ribbon(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta,
                    fill = factor(Cluster_k2)), alpha = 0.2, color = NA) +
    geom_line(linewidth = 1.5) +
    geom_point(size = 3) +
    geom_text(data = traj_k2 %>% filter(Dose == "0.1 uM"),
              aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
    scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
    scale_color_manual(values = cluster_palette[1:2]) +
    scale_fill_manual(values = cluster_palette[1:2]) +
    labs(x = "Dose", y = "dHz (change from Control)",
         title = "Sensitivity: k=2 (Maltsev Framework)",
         subtitle = "Does FlexMix recover Classical vs Reserve?",
         color = "Cluster", fill = "Cluster") +
    theme_minimal(base_size = 12) +
    theme(plot.title = element_text(face = "bold"))

  ggsave(file.path(OUTPUT_DIR, "FlexMix_OptionA_k2_sensitivity.png"), p_k2,
         width = 8, height = 6, dpi = 300)
  cat("\nSaved:", file.path(OUTPUT_DIR, "FlexMix_OptionA_k2_sensitivity.png"), "\n")

  # DA recovery for k=2
  if ("Dormant_Activated" %in% colnames(ct_k2)) {
    da2 <- ct_k2[, "Dormant_Activated"]
    best2 <- which.max(da2)
    cat(sprintf("\nk=2 DA Recovery:\n"))
    cat(sprintf("  DA cluster: %d (%d cells total)\n", best2, sum(ct_k2[best2, ])))
    cat(sprintf("  DA found: %d / %d\n", da2[best2], sum(da2)))
    cat(sprintf("  Purity: %.1f%%\n", da2[best2] / sum(ct_k2[best2, ]) * 100))
    cat(sprintf("  Recall: %.1f%%\n", da2[best2] / sum(da2) * 100))
  }

}, error = function(e) {
  cat("k=2 model FAILED:", e$message, "\n")
})


# ============================================================
# 9. POSTERIOR PROBABILITY ANALYSIS
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("POSTERIOR PROBABILITY ANALYSIS\n")
cat(strrep("=", 70), "\n\n")

# How confident is the model in its assignments?
max_post <- apply(post, 1, max)
cell_max_post <- df_delta %>%
  mutate(max_posterior = max_post) %>%
  group_by(Cell) %>%
  summarise(
    Cluster = first(Cluster),
    mean_max_post = mean(max_posterior),
    .groups = "drop"
  ) %>%
  left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

cat("--- Assignment Confidence by Cluster ---\n")
conf_summary <- cell_max_post %>%
  group_by(Cluster) %>%
  summarise(
    n = n(),
    mean_confidence = mean(mean_max_post),
    min_confidence = min(mean_max_post),
    pct_above_90 = mean(mean_max_post > 0.9) * 100,
    .groups = "drop"
  )
print(as.data.frame(conf_summary))

# Borderline cells (low confidence)
borderline <- cell_max_post %>%
  filter(mean_max_post < 0.8) %>%
  arrange(mean_max_post)

if (nrow(borderline) > 0) {
  cat(sprintf("\n--- Borderline Cells (posterior < 0.80): %d cells ---\n", nrow(borderline)))
  print(as.data.frame(borderline))
} else {
  cat("\nNo borderline cells (all assignments > 0.80 confidence)\n")
}


# ============================================================
# 10. SUMMARY
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("SUMMARY\n")
cat(strrep("=", 70), "\n")
cat("
OPTION A: CONCOMITANT MEMBERSHIP MODEL

  How it works:
    - FlexMix clusters cells by trajectory shape (dHz ~ Dose)
    - A multinomial logit uses Was_Firing (binary: did the cell
      fire at Control?) to predict cluster membership probability
    - Clusters are defined by dose-response shape, NOT by
      starting state — but starting state helps sort cells

  Why this is recommended for publication:
    - Clean separation of concerns: trajectory shape defines
      clusters, starting state informs assignment
    - Most interpretable: 'cells that were silent at baseline
      are more likely to belong to cluster X'
    - Avoids circularity: FlexMix receives NO population labels
    - Was_Firing is the most stable transform (binary avoids
      numerical issues with many exact zeros)

  Validation approach:
    - Compare FlexMix clusters against biological labels
    - Purity: what fraction of a cluster is truly DA?
    - Recall: what fraction of all DA cells are captured?
    - 100% purity + 100% recall = perfect unsupervised recovery
")

cat("\nOUTPUT FILES:\n")
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "FlexMix_OptionA_output.txt")))
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "FlexMix_OptionA_BIC.png")))
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "FlexMix_OptionA_3panel.png")))
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "FlexMix_OptionA_k2_sensitivity.png")))

cat("\nDone.\n")
sink()
