# ============================================================
# FlexMix Analysis: Three Approaches to Accounting for
# Starting State in Unsupervised Clustering
# ============================================================
#
# Option A: Concomitant variable (Control predicts cluster membership)
# Option B: Control as regression covariate (within-cluster adjustment)
# Option C: Cluster on raw Hz (Control in the outcome directly)
#
# All three avoid the circularity problem because FlexMix receives
# NO population labels. It discovers clusters from the data alone.
# ============================================================

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(ggplot2)
library(gridExtra)

# ============================================================
# 1. LOAD AND PREPARE DATA
# ============================================================
DATA_PATH <- "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx"

# Read with explicit sheet name (like the working analysis_absolute_change.R)
df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]  # Only use first 4 columns
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

# Convert Freq to numeric (in case it was read as character)
df$Freq <- as.numeric(as.character(df$Freq))

df$Rabbit <- as.factor(df$Rabbit)
df$Cell   <- as.factor(df$Cell)
df$Dose   <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Pivot wide for classification
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

# Biological classification (for validation only — NOT fed to FlexMix)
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

cat("=== BIOLOGICAL LABELS (for validation) ===\n")
print(table(wide$Bio_Label))

# Get Control frequency for each cell
ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)

# Merge Control_Freq into long format
df <- df %>% left_join(ctrl_vals, by = "Cell")

# Merge bio labels
df <- df %>% left_join(wide %>% select(Cell, Bio_Label), by = "Cell")


# ============================================================
# 2. PREPARE DATASETS FOR EACH APPROACH
# ============================================================

# --- Dataset for Options A & B: ΔHz at drug doses ---
df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)  # CRITICAL: Drop unused factor levels
  )

cat("\nΔHz dataset:", nrow(df_delta), "observations,",
    length(unique(df_delta$Cell)), "cells\n")

# --- Dataset for Option C: Raw Hz at all 4 doses ---
df_raw <- df %>%
  filter(!is.na(Freq)) %>%
  filter(Dose %in% c("Control", "0.1 uM", "1 uM", "10 uM")) %>%
  mutate(
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)  # CRITICAL: Drop unused factor levels
  )

cat("Raw Hz dataset:", nrow(df_raw), "observations,",
    length(unique(df_raw$Cell)), "cells\n")

# Data diagnostics
cat("\n--- DATA DIAGNOSTICS ---\n")
cat("Freq range:", range(df_raw$Freq, na.rm = TRUE), "\n")
cat("delta_freq range:", range(df_delta$delta_freq, na.rm = TRUE), "\n")
cat("Any NA in Freq:", sum(is.na(df_raw$Freq)), "\n")
cat("Any NA in delta_freq:", sum(is.na(df_delta$delta_freq)), "\n")
cat("Dose levels in df_delta:", levels(df_delta$Dose), "\n")
cat("Dose levels in df_raw:", levels(df_raw$Dose), "\n")


# ============================================================
# 2b. FIX: Transform Control_Freq for numerical stability
# ============================================================
# Problem: Many cells have Control_Freq = exactly 0, causing
# convergence failure in multinomial logit (Option A) and
# numerical instability in regression (Option B).

df_delta <- df_delta %>%
  mutate(
    # TRANSFORM 1: Binary (recommended — cleanest, most interpretable)
    Was_Firing = as.numeric(Control_Freq > 0),

    # TRANSFORM 2: Log with small constant
    Log_Control = log(Control_Freq + 0.01),

    # TRANSFORM 3: Rank-based (nonparametric)
    Rank_Control = rank(Control_Freq, ties.method = "average") / n()
  )

# Same for df_raw
df_raw <- df_raw %>%
  left_join(
    df_delta %>% select(Cell, Was_Firing, Log_Control, Rank_Control) %>% distinct(),
    by = "Cell"
  )

# Verify
cat("\nTransformed Control_Freq:\n")
cat("  Was_Firing distribution:", table(df_delta$Was_Firing[!duplicated(df_delta$Cell)]), "\n")
cat("  Log_Control range:", range(df_delta$Log_Control), "\n")
cat("  Rank_Control range:", range(df_delta$Rank_Control), "\n\n")


# ============================================================
# 3. OPTION A: Concomitant Variable
#    Control_Freq predicts CLUSTER MEMBERSHIP (not the outcome)
#    Clusters are defined by trajectory shape (ΔHz ~ Dose)
#    Control influences which cluster a cell is assigned to
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("OPTION A: Concomitant Variable\n")
cat("  Cluster regression: delta_freq ~ Dose\n")
cat("  Membership predictor: Was_Firing (binary, fixed for convergence)\n")
cat("  Meaning: 'Cluster on trajectory shape, but let starting\n")
cat("           state help sort cells into the right cluster.'\n")
cat(strrep("=", 70), "\n\n")

set.seed(42)

# Search k = 2 to 8
cat("--- Searching k = 2:8 ---\n")
bic_A <- numeric(7)
models_A <- list()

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
    models_A[[as.character(k)]] <- m
    bic_A[k - 1] <- BIC(m)
    cat(sprintf("BIC = %.1f\n", BIC(m)))
  }, error = function(e) {
    cat(sprintf("FAILED: %s\n", e$message))
    bic_A[k - 1] <<- NA
  })
}

# Check if any models converged
if (all(is.na(bic_A))) {
  cat("\nOption A: ALL MODELS FAILED TO CONVERGE\n")
  cat("This is likely due to numerical issues with the concomitant model.\n")
  cat("Skipping Option A analysis.\n")
  best_k_A <- NA
} else {
  best_k_A <- which.min(bic_A) + 1
  cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_k_A, min(bic_A, na.rm = TRUE)))
}

# Analyze best model
if (!is.na(best_k_A) && !is.null(models_A[[as.character(best_k_A)]])) {
  model_A <- models_A[[as.character(best_k_A)]]

  cat("\n--- Model Parameters ---\n")
  print(parameters(model_A))

  cat("\n--- Concomitant Model (how Control_Freq predicts membership) ---\n")
  print(model_A@concomitant)

  # Assign clusters
  post_A <- posterior(model_A)
  df_delta$Cluster_A <- apply(post_A, 1, which.max)

  # Cluster summary
  cluster_summary_A <- df_delta %>%
    group_by(Cluster_A, Dose) %>%
    summarise(
      n_cells = n_distinct(Cell),
      mean_delta = mean(delta_freq, na.rm = TRUE),
      mean_ctrl = mean(Control_Freq, na.rm = TRUE),
      .groups = "drop"
    )

  cat("\n--- Cluster Summary ---\n")
  print(cluster_summary_A)

  # Cross-tab with biological labels
  cell_cluster_A <- df_delta %>%
    group_by(Cell) %>%
    summarise(Cluster_A = first(Cluster_A), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

  cat("\n--- Cross-tab: Cluster vs Biological Label ---\n")
  print(table(cell_cluster_A$Cluster_A, cell_cluster_A$Bio_Label))
}


# ============================================================
# 4. OPTION B: Control as Regression Covariate
#    Control_Freq adjusts the ΔHz WITHIN each cluster
#    Clusters still discovered from data
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("OPTION B: Control as Regression Covariate\n")
cat("  Cluster regression: delta_freq ~ Dose + Log_Control (fixed for convergence)\n")
cat("  Meaning: 'Within each cluster, cells with higher Control\n")
cat("           may have different ΔHz. Adjust for that.'\n")
cat(strrep("=", 70), "\n\n")

set.seed(42)

bic_B <- numeric(7)
models_B <- list()

for (k in 2:8) {
  cat(sprintf("  Fitting k = %d ... ", k))
  tryCatch({
    m <- stepFlexmix(
      delta_freq ~ Dose + Log_Control | Cell_Name,
      data = df_delta,
      k = k,
      nrep = 5,
      control = list(iter.max = 200)
    )
    models_B[[as.character(k)]] <- m
    bic_B[k - 1] <- BIC(m)
    cat(sprintf("BIC = %.1f\n", BIC(m)))
  }, error = function(e) {
    cat(sprintf("FAILED: %s\n", e$message))
    bic_B[k - 1] <<- NA
  })
}

# Check if any models converged
if (all(is.na(bic_B))) {
  cat("\nOption B: ALL MODELS FAILED TO CONVERGE\n")
  cat("Skipping Option B analysis.\n")
  best_k_B <- NA
} else {
  best_k_B <- which.min(bic_B) + 1
  cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_k_B, min(bic_B, na.rm = TRUE)))
}

if (!is.na(best_k_B) && !is.null(models_B[[as.character(best_k_B)]])) {
  model_B <- models_B[[as.character(best_k_B)]]

  cat("\n--- Model Parameters ---\n")
  cat("(Note: Control_Freq coefficient shows within-cluster effect of starting state)\n")
  print(parameters(model_B))

  post_B <- posterior(model_B)
  df_delta$Cluster_B <- apply(post_B, 1, which.max)

  cluster_summary_B <- df_delta %>%
    group_by(Cluster_B, Dose) %>%
    summarise(
      n_cells = n_distinct(Cell),
      mean_delta = mean(delta_freq, na.rm = TRUE),
      mean_ctrl = mean(Control_Freq, na.rm = TRUE),
      .groups = "drop"
    )

  cat("\n--- Cluster Summary ---\n")
  print(cluster_summary_B)

  cell_cluster_B <- df_delta %>%
    group_by(Cell) %>%
    summarise(Cluster_B = first(Cluster_B), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

  cat("\n--- Cross-tab: Cluster vs Biological Label ---\n")
  print(table(cell_cluster_B$Cluster_B, cell_cluster_B$Bio_Label))
}


# ============================================================
# 5. OPTION C: Cluster on Raw Hz (no subtraction)
#    FlexMix sees full trajectories including Control
#    A cell at 0, 1.03, 0.59 looks nothing like 1.74, 1.10, 0.46
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("OPTION C: Cluster on Raw Firing Rate\n")
cat("  Cluster regression: Freq ~ Dose\n")
cat("  Meaning: 'Cluster on the full trajectory including Control.\n")
cat("           No subtraction needed — Control is in the data.'\n")
cat(strrep("=", 70), "\n\n")

set.seed(100)  # Match working script seed

# Use stepFlexmix with k range like the working script
cat("--- Running stepFlexmix k = 1:8 (matching working script approach) ---\n")

tryCatch({
  models_C_all <- stepFlexmix(
    Freq ~ Dose | Cell_Name,
    data = df_raw,
    k = 1:8,
    nrep = 5,
    verbose = TRUE,
    control = list(verbose = 0)
  )

  bic_C <- BIC(models_C_all)
  best_k_C <- which.min(bic_C)
  cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_k_C, min(bic_C, na.rm = TRUE)))

  # Get the best model
  model_C <- getModel(models_C_all, which = best_k_C)

}, error = function(e) {
  cat(sprintf("Option C FAILED: %s\n", e$message))
  cat("Trying individual k values as fallback...\n")

  bic_C <<- numeric(7)
  models_C <<- list()

  for (k in 2:8) {
    cat(sprintf("  Fitting k = %d ... ", k))
    tryCatch({
      m <- stepFlexmix(
        Freq ~ Dose | Cell_Name,
        data = df_raw,
        k = k,
        nrep = 5,
        control = list(iter.max = 200)
      )
      models_C[[as.character(k)]] <<- m
      bic_C[k - 1] <<- BIC(m)
      cat(sprintf("BIC = %.1f\n", BIC(m)))
    }, error = function(e2) {
      cat(sprintf("FAILED: %s\n", e2$message))
      bic_C[k - 1] <<- NA
    })
  }

  if (all(is.na(bic_C))) {
    cat("\nOption C: ALL MODELS FAILED TO CONVERGE\n")
    best_k_C <<- NA
  } else {
    best_k_C <<- which.min(bic_C) + 1
    model_C <<- models_C[[as.character(best_k_C)]]
    cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_k_C, min(bic_C, na.rm = TRUE)))
  }
})

if (exists("model_C") && !is.null(model_C)) {
  cat("\n--- Model Parameters ---\n")
  print(parameters(model_C))

  post_C <- posterior(model_C)

  # Assign clusters — need to match back to cells
  df_raw$Cluster_C <- apply(post_C, 1, which.max)

  cluster_summary_C <- df_raw %>%
    group_by(Cluster_C, Dose) %>%
    summarise(
      n_cells = n_distinct(Cell),
      mean_freq = mean(Freq, na.rm = TRUE),
      .groups = "drop"
    )

  cat("\n--- Cluster Summary ---\n")
  print(cluster_summary_C)

  cell_cluster_C <- df_raw %>%
    group_by(Cell) %>%
    summarise(Cluster_C = first(Cluster_C), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")

  cat("\n--- Cross-tab: Cluster vs Biological Label ---\n")
  print(table(cell_cluster_C$Cluster_C, cell_cluster_C$Bio_Label))
}


# ============================================================
# 6. BIC COMPARISON ACROSS ALL THREE APPROACHES
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("BIC COMPARISON\n")
cat(strrep("=", 70), "\n\n")

# Handle different k ranges: A and B use k=2:8, C uses k=1:8
# Extract k=2:8 from bic_C for comparison
bic_C_2to8 <- if (length(bic_C) == 8) bic_C[2:8] else bic_C

bic_compare <- data.frame(
  k = 2:8,
  A_Concomitant = bic_A,
  B_Covariate = bic_B,
  C_RawHz = bic_C_2to8
)

cat("--- BIC by k and approach ---\n")
print(bic_compare)

cat(sprintf("\nBest k: A=%s, B=%s, C=%s\n",
    ifelse(is.na(best_k_A), "FAILED", best_k_A),
    ifelse(is.na(best_k_B), "FAILED", best_k_B),
    ifelse(is.na(best_k_C), "FAILED", best_k_C)))

# BIC plot - only if at least one approach worked
valid_bics <- c(bic_A, bic_B, bic_C_2to8)
if (any(!is.na(valid_bics))) {
  png("FlexMix_BIC_comparison.png", width = 900, height = 500)
  par(mar = c(5, 4, 4, 2))

  ylim_range <- range(valid_bics, na.rm = TRUE)

  plot(2:8, bic_C_2to8, type = "b", col = "#2ECC71", lwd = 2, pch = 15, cex = 1.5,
       ylim = ylim_range,
       xlab = "Number of clusters (k)", ylab = "BIC",
       main = "FlexMix: BIC Comparison Across Three Approaches")
  if (any(!is.na(bic_A))) lines(2:8, bic_A, type = "b", col = "#E74C3C", lwd = 2, pch = 16, cex = 1.5)
  if (any(!is.na(bic_B))) lines(2:8, bic_B, type = "b", col = "#3498DB", lwd = 2, pch = 17, cex = 1.5)

  legend("topright",
         legend = c(
           paste0("A: Concomitant (", ifelse(is.na(best_k_A), "FAILED", paste0("k=", best_k_A)), ")"),
           paste0("B: Covariate (", ifelse(is.na(best_k_B), "FAILED", paste0("k=", best_k_B)), ")"),
           paste0("C: Raw Hz (", ifelse(is.na(best_k_C), "FAILED", paste0("k=", best_k_C)), ")")
         ),
         col = c("#E74C3C", "#3498DB", "#2ECC71"),
         lwd = 2, pch = c(16, 17, 15), cex = 1.1)
  dev.off()
  cat("Saved: FlexMix_BIC_comparison.png\n")
} else {
  cat("No BIC plot generated - all approaches failed.\n")
}


# ============================================================
# 7. TRAJECTORY PLOTS FOR ALL THREE APPROACHES
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("GENERATING TRAJECTORY PLOTS\n")
cat(strrep("=", 70), "\n\n")

dose_num_delta <- c("0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)
dose_num_raw   <- c("Control" = 0, "0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)

cluster_palette <- c("#3498DB", "#E74C3C", "#2ECC71", "#F39C12",
                     "#9B59B6", "#1ABC9C", "#E67E22", "#34495E")

# --- Plot A: Concomitant ---
if (exists("model_A")) {
  traj_A <- df_delta %>%
    mutate(Dose_num = dose_num_delta[as.character(Dose)]) %>%
    group_by(Cluster_A, Dose_num, Dose) %>%
    summarise(mean_delta = mean(delta_freq), n = n_distinct(Cell), .groups = "drop")

  pA <- ggplot(traj_A, aes(x = Dose_num, y = mean_delta,
                            color = factor(Cluster_A), group = factor(Cluster_A))) +
    geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    geom_line(linewidth = 1.5) +
    geom_point(size = 3) +
    geom_text(data = traj_A %>% filter(Dose == "0.1 uM"),
              aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
    scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
    scale_color_manual(values = cluster_palette) +
    labs(x = "Dose", y = expression(Delta*"Hz"),
         title = paste0("A: Concomitant (k=", best_k_A, ")"),
         subtitle = "Control_Freq predicts cluster membership",
         color = "Cluster") +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold"))
}

# --- Plot B: Covariate ---
if (exists("model_B")) {
  traj_B <- df_delta %>%
    mutate(Dose_num = dose_num_delta[as.character(Dose)]) %>%
    group_by(Cluster_B, Dose_num, Dose) %>%
    summarise(mean_delta = mean(delta_freq), n = n_distinct(Cell), .groups = "drop")

  pB <- ggplot(traj_B, aes(x = Dose_num, y = mean_delta,
                            color = factor(Cluster_B), group = factor(Cluster_B))) +
    geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    geom_line(linewidth = 1.5) +
    geom_point(size = 3) +
    geom_text(data = traj_B %>% filter(Dose == "0.1 uM"),
              aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
    scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
    scale_color_manual(values = cluster_palette) +
    labs(x = "Dose", y = expression(Delta*"Hz"),
         title = paste0("B: Covariate (k=", best_k_B, ")"),
         subtitle = "Control_Freq adjusts ΔHz within clusters",
         color = "Cluster") +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold"))
}

# --- Plot C: Raw Hz ---
if (exists("model_C")) {
  traj_C <- df_raw %>%
    mutate(Dose_num = dose_num_raw[as.character(Dose)]) %>%
    group_by(Cluster_C, Dose_num, Dose) %>%
    summarise(mean_freq = mean(Freq), n = n_distinct(Cell), .groups = "drop")

  pC <- ggplot(traj_C, aes(x = Dose_num, y = mean_freq,
                            color = factor(Cluster_C), group = factor(Cluster_C))) +
    geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    geom_line(linewidth = 1.5) +
    geom_point(size = 3) +
    geom_text(data = traj_C %>% filter(Dose == "Control"),
              aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5) +
    scale_x_continuous(breaks = 0:3, labels = c("Ctrl", "0.1uM", "1uM", "10uM")) +
    scale_color_manual(values = cluster_palette) +
    labs(x = "Dose", y = "Firing Rate (Hz)",
         title = paste0("C: Raw Hz (k=", best_k_C, ")"),
         subtitle = "Full trajectories including Control",
         color = "Cluster") +
    theme_minimal(base_size = 11) +
    theme(plot.title = element_text(face = "bold"))
}

# Combine all three
combined_traj <- grid.arrange(
  pA, pB, pC, ncol = 3,
  top = grid::textGrob(
    "FlexMix: Three Approaches to Accounting for Starting State",
    gp = grid::gpar(fontsize = 14, fontface = "bold")
  )
)

ggsave("FlexMix_3approaches_trajectories.png", combined_traj,
       width = 18, height = 6, dpi = 300)
cat("Saved: FlexMix_3approaches_trajectories.png\n")


# ============================================================
# 8. CROSS-TAB COMPARISON: Which approach recovers DA best?
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("RECOVERY OF DORMANT-ACTIVATED CELLS\n")
cat("Which approach best separates the 17 reserve cells?\n")
cat(strrep("=", 70), "\n\n")

# For each approach, find which cluster contains the most DA cells
find_da_cluster <- function(ct) {
  # ct is a table: rows = clusters, cols = bio labels
  if (!"Dormant_Activated" %in% colnames(ct)) return(list(cluster = NA, purity = NA, recall = NA))
  da_col <- ct[, "Dormant_Activated"]
  best <- which.max(da_col)
  total_in_cluster <- sum(ct[best, ])
  purity <- da_col[best] / total_in_cluster  # what fraction of cluster is DA
  recall <- da_col[best] / sum(da_col)       # what fraction of DA is in this cluster
  return(list(cluster = best, n_cluster = total_in_cluster,
              n_da = da_col[best], purity = purity, recall = recall))
}

results <- list()

if (exists("cell_cluster_A")) {
  ct_A <- table(cell_cluster_A$Cluster_A, cell_cluster_A$Bio_Label)
  results$A <- find_da_cluster(ct_A)
}
if (exists("cell_cluster_B")) {
  ct_B <- table(cell_cluster_B$Cluster_B, cell_cluster_B$Bio_Label)
  results$B <- find_da_cluster(ct_B)
}
if (exists("cell_cluster_C")) {
  ct_C <- table(cell_cluster_C$Cluster_C, cell_cluster_C$Bio_Label)
  results$C <- find_da_cluster(ct_C)
}

cat(sprintf("%-15s %8s %10s %8s %8s %8s\n",
            "Approach", "Cluster", "Size", "DA_found", "Purity", "Recall"))
cat(strrep("-", 60), "\n")
for (name in names(results)) {
  r <- results[[name]]
  label <- switch(name,
                  A = "A: Concomitant",
                  B = "B: Covariate",
                  C = "C: Raw Hz")
  cat(sprintf("%-15s %8d %10d %8d %7.1f%% %7.1f%%\n",
              label, r$cluster, r$n_cluster, r$n_da,
              r$purity * 100, r$recall * 100))
}

cat("\nPurity = fraction of the DA cluster that is actually DA\n")
cat("Recall = fraction of all 17 DA cells captured by that cluster\n")
cat("Ideal: 100% purity AND 100% recall\n")


# ============================================================
# 9. SENSITIVITY: Force k=2 for all approaches
#    Victor's framework: just Classical vs Reserve
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("SENSITIVITY ANALYSIS: k=2 (Maltsev framework)\n")
cat(strrep("=", 70), "\n\n")

# k=2 Option A
cat("--- Option A: Concomitant, k=2 ---\n")
tryCatch({
  m2_A <- stepFlexmix(
    delta_freq ~ Dose | Cell_Name,
    data = df_delta,
    k = 2, nrep = 20,
    concomitant = FLXPmultinom(~ Was_Firing),
    control = list(iter.max = 500)
  )
  print(parameters(m2_A))

  post <- posterior(m2_A)
  df_delta$k2_A <- apply(post, 1, which.max)
  cell_k2_A <- df_delta %>%
    group_by(Cell) %>% summarise(k2_A = first(k2_A), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")
  cat("\nCross-tab:\n")
  print(table(cell_k2_A$k2_A, cell_k2_A$Bio_Label))
}, error = function(e) cat("Failed:", e$message, "\n"))

# k=2 Option B
cat("\n--- Option B: Covariate, k=2 ---\n")
tryCatch({
  m2_B <- stepFlexmix(
    delta_freq ~ Dose + Log_Control | Cell_Name,
    data = df_delta,
    k = 2, nrep = 20,
    control = list(iter.max = 500)
  )
  print(parameters(m2_B))

  post <- posterior(m2_B)
  df_delta$k2_B <- apply(post, 1, which.max)
  cell_k2_B <- df_delta %>%
    group_by(Cell) %>% summarise(k2_B = first(k2_B), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")
  cat("\nCross-tab:\n")
  print(table(cell_k2_B$k2_B, cell_k2_B$Bio_Label))
}, error = function(e) cat("Failed:", e$message, "\n"))

# k=2 Option C
cat("\n--- Option C: Raw Hz, k=2 ---\n")
tryCatch({
  m2_C <- stepFlexmix(
    Freq ~ Dose | Cell_Name,
    data = df_raw,
    k = 2, nrep = 20,
    control = list(iter.max = 500)
  )
  print(parameters(m2_C))

  post <- posterior(m2_C)
  df_raw$k2_C <- apply(post, 1, which.max)
  cell_k2_C <- df_raw %>%
    group_by(Cell) %>% summarise(k2_C = first(k2_C), .groups = "drop") %>%
    left_join(wide %>% select(Cell, Bio_Label), by = "Cell")
  cat("\nCross-tab:\n")
  print(table(cell_k2_C$k2_C, cell_k2_C$Bio_Label))
}, error = function(e) cat("Failed:", e$message, "\n"))


# ============================================================
# 10. SUMMARY
# ============================================================
cat("\n", strrep("=", 70), "\n")
cat("SUMMARY\n")
cat(strrep("=", 70), "\n")
cat("
THREE APPROACHES TO HANDLING STARTING STATE IN FLEXMIX:

  A. CONCOMITANT VARIABLE (recommended for paper)
     - Control_Freq predicts cluster MEMBERSHIP probability
     - Trajectories (ΔHz ~ Dose) define what clusters look like
     - Best of both worlds: starting state informs assignment,
       but clusters are still defined by response shape
     - Most interpretable for reviewers

  B. REGRESSION COVARIATE
     - Control_Freq adjusts ΔHz WITHIN each cluster
     - Harder to interpret: 'given your starting state, how much
       did you change?' conflates trajectory shape with baseline
     - More parameters, may overfit with small clusters

  C. RAW Hz (simplest, most independent)
     - No subtraction. FlexMix sees full trajectories.
     - Control is in the data as the first timepoint.
     - A cell at 0→1→0.5→0.2 looks nothing like 1.7→1.1→0.5→0.2
     - Most independent from biological classification
     - Best for 'the algorithm found it without any help' argument

  RECOMMENDATION:
     Use Option C as the primary validation (most independent).
     Use Option A as sensitivity analysis (shows Control matters).
     Report Option B only if reviewers ask.

  KEY QUESTION FOR EACH:
     Does the approach recover all 17 DA cells in one cluster?
     With what purity (% of cluster that is DA)?
     With what recall (% of 17 DA cells captured)?
")
