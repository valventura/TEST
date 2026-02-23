# FlexMix WITHOUT Concomitant Variable - CORRECTED Classification
# Pure trajectory-based clustering using only delta_freq
# Proper biological classification for validation

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(writexl)
library(ggplot2)

setwd("C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis")

OUTPUT_DIR <- "outputs_FlexMix_NoConcomitant"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

cat("======================================================================\n")
cat("FLEXMIX WITHOUT CONCOMITANT - CORRECTED CLASSIFICATION\n")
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

# CORRECT biological classification
DORMANT_THRESHOLD <- 0.1
dose_cols <- c("0.1 uM", "1 uM", "10 uM", "Washout")

classify_bio <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")

  if (ctrl < DORMANT_THRESHOLD) {
    # Check if cell ever activates
    doses <- as.numeric(c(row[["0.1 uM"]], row[["1 uM"]], row[["10 uM"]], row[["Washout"]]))
    if (any(!is.na(doses) & doses > DORMANT_THRESHOLD)) {
      return("Dormant_Activated")
    } else {
      return("Permanently_Dormant")
    }
  }
  return("Classical")
}

wide$Bio_Label <- apply(wide, 1, classify_bio)

# The 7 functionally DA cells we identified
FUNCTIONALLY_DA_CELLS <- c(
  "2025_09_17_1", "2025_06_04_13", "2025_12_03_1", "2024_10_24_1",
  "2024_12_12_19", "2025_05_28_4", "2024_10_24_7"
)

# Create detailed classification
wide$DA_Category <- case_when(
  wide$Bio_Label == "Dormant_Activated" ~ "True_DA",
  wide$Cell %in% FUNCTIONALLY_DA_CELLS ~ "Functional_DA",
  wide$Bio_Label == "Permanently_Dormant" ~ "Permanently_Dormant",
  wide$Bio_Label == "No_Control" ~ "No_Control",
  TRUE ~ "Classical"
)

cat("=== BIOLOGICAL CLASSIFICATION ===\n")
print(table(wide$DA_Category))

# Get Control frequency for each cell
ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)

df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Bio_Label, DA_Category), by = "Cell")

# Prepare delta dataset - EXCLUDE Permanently Dormant (no trajectory info)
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

cat("\nDataset: ", nrow(df_delta), " observations, ", length(unique(df_delta$Cell)), " cells\n")
cat("  Classical: ", sum(df_delta$DA_Category[!duplicated(df_delta$Cell)] == "Classical"), "\n")
cat("  True DA: ", sum(df_delta$DA_Category[!duplicated(df_delta$Cell)] == "True_DA"), "\n")
cat("  Functional DA: ", sum(df_delta$DA_Category[!duplicated(df_delta$Cell)] == "Functional_DA"), "\n\n")

# ======================================================================
# FIT FLEXMIX WITHOUT CONCOMITANT
# ======================================================================
cat("======================================================================\n")
cat("FITTING FlexMix k=2:8 (NO concomitant)\n")
cat("======================================================================\n\n")

set.seed(42)
bic_vals <- numeric(7)
models <- list()

for (k in 2:8) {
  cat(sprintf("  k = %d ... ", k))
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
    cat(sprintf("FAILED\n"))
    bic_vals[k - 1] <<- NA
  })
}

best_k <- which.min(bic_vals) + 1
cat(sprintf("\nBest k: %d (BIC = %.1f)\n\n", best_k, min(bic_vals, na.rm = TRUE)))

model_best <- models[[as.character(best_k)]]

# Get posteriors
post <- posterior(model_best)
colnames(post) <- paste0("Cluster_", 1:best_k, "_Posterior")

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
  left_join(wide %>% select(Cell, `Control`, `0.1 uM`, `1 uM`, `10 uM`), by = "Cell")

cat("--- Cluster Sizes ---\n")
print(table(cell_clusters$Assigned_Cluster))

# ======================================================================
# DA RECOVERY ANALYSIS
# ======================================================================
cat("\n======================================================================\n")
cat("DA CELL RECOVERY\n")
cat("======================================================================\n\n")

ct <- table(cell_clusters$Assigned_Cluster, cell_clusters$DA_Category)
cat("--- Cross-tabulation ---\n")
print(ct)

# Find DA cluster
if ("True_DA" %in% colnames(ct)) {
  da_counts <- ct[, "True_DA"]
  if ("Functional_DA" %in% colnames(ct)) {
    da_counts <- da_counts + ct[, "Functional_DA"]
  }
} else {
  da_counts <- rep(0, nrow(ct))
}
best_da_cluster <- as.numeric(names(which.max(da_counts)))

cat(sprintf("\n--- Best DA Cluster: %d ---\n", best_da_cluster))

cells_in_cluster <- cell_clusters %>% filter(Assigned_Cluster == best_da_cluster)
n_true_da <- sum(cells_in_cluster$DA_Category == "True_DA")
n_func_da <- sum(cells_in_cluster$DA_Category == "Functional_DA")
n_classical <- sum(cells_in_cluster$DA_Category == "Classical")
total_da_expected <- sum(cell_clusters$DA_Category %in% c("True_DA", "Functional_DA"))

cat(sprintf("  Total cells in cluster: %d\n", nrow(cells_in_cluster)))
cat(sprintf("  True DA: %d / %d\n", n_true_da, sum(cell_clusters$DA_Category == "True_DA")))
cat(sprintf("  Functional DA: %d / %d\n", n_func_da, sum(cell_clusters$DA_Category == "Functional_DA")))
cat(sprintf("  Classical (additional): %d\n", n_classical))
cat(sprintf("  DA Purity: %.1f%%\n", (n_true_da + n_func_da) / nrow(cells_in_cluster) * 100))
cat(sprintf("  DA Recall: %.1f%%\n", (n_true_da + n_func_da) / total_da_expected * 100))

# List classical cells in DA cluster
if (n_classical > 0) {
  cat("\n--- Additional Classical Cells in DA Cluster ---\n")
  classical_in_da <- cells_in_cluster %>%
    filter(DA_Category == "Classical") %>%
    arrange(desc(Mean_Max_Posterior))

  for (i in 1:nrow(classical_in_da)) {
    row <- classical_in_da[i, ]
    cat(sprintf("  %s: Control=%.3f, 0.1uM=%.3f, 1uM=%.3f, 10uM=%.3f, Posterior=%.3f\n",
                row$Cell, row$Control, row$`0.1 uM`, row$`1 uM`,
                ifelse(is.na(row$`10 uM`), NA, row$`10 uM`), row$Mean_Max_Posterior))
  }
}

# ======================================================================
# SAVE RESULTS
# ======================================================================
cat("\n======================================================================\n")
cat("SAVING RESULTS\n")
cat("======================================================================\n\n")

# Sort by DA cluster posterior
da_post_col <- paste0("Cluster_", best_da_cluster, "_Posterior")
cell_clusters <- cell_clusters %>%
  arrange(desc(get(da_post_col)))

write_xlsx(
  list("Cell_Posteriors" = as.data.frame(cell_clusters)),
  path = file.path(OUTPUT_DIR, "FlexMix_NoConcomitant_Posteriors.xlsx")
)
cat("Saved: FlexMix_NoConcomitant_Posteriors.xlsx\n")

# ======================================================================
# SUMMARY
# ======================================================================
cat("\n======================================================================\n")
cat("SUMMARY\n")
cat("======================================================================\n")
cat(sprintf("
FlexMix WITHOUT Concomitant Variable (pure trajectory clustering)

Best k: %d clusters

DA CLUSTER COMPOSITION:
  True DA cells:       %d / %d (%.0f%% recall)
  Functional DA cells: %d / %d (%.0f%% recall)
  Additional Classical: %d

  Total in DA cluster: %d
  Purity: %.1f%% DA

CONCLUSION:
  Using trajectory shape alone (no initial state info), FlexMix recovered
  %d / %d DA cells (%.0f%%) and identified %d additional Classical cells
  with DA-like trajectories.
",
best_k,
n_true_da, sum(cell_clusters$DA_Category == "True_DA"),
n_true_da / sum(cell_clusters$DA_Category == "True_DA") * 100,
n_func_da, sum(cell_clusters$DA_Category == "Functional_DA"),
n_func_da / sum(cell_clusters$DA_Category == "Functional_DA") * 100,
n_classical,
nrow(cells_in_cluster),
(n_true_da + n_func_da) / nrow(cells_in_cluster) * 100,
n_true_da + n_func_da, total_da_expected, (n_true_da + n_func_da) / total_da_expected * 100,
n_classical
))

cat("\nDone.\n")
