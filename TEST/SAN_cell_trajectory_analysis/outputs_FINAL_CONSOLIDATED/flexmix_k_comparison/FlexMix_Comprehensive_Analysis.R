# ============================================================================
# COMPREHENSIVE FLEXMIX K-COMPARISON ANALYSIS
# ============================================================================
# This script systematically tests k=2 through k=8, generates diagnostics,
# and determines the optimal number of clusters based on multiple criteria.
# ============================================================================

# Install missing packages
required_packages <- c("flexmix", "readxl", "ggplot2", "dplyr", "tidyr",
                       "patchwork", "viridis", "writexl", "gridExtra")
for (pkg in required_packages) {
  if (!require(pkg, character.only = TRUE, quietly = TRUE)) {
    install.packages(pkg, repos = "https://cloud.r-project.org")
    library(pkg, character.only = TRUE)
  }
}

set.seed(123)

# ============================================================================
# CONFIGURATION
# ============================================================================
BASE_DIR <- "C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis"
DATA_PATH <- file.path(BASE_DIR, "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
OUTPUT_DIR <- file.path(BASE_DIR, "outputs_FINAL_CONSOLIDATED/flexmix_k_comparison")

setwd(BASE_DIR)

# The 7 Functionally DA cells (identified by prior FlexMix with >97% posterior)
FUNCTIONALLY_DA_CELLS <- c(
  "2025_09_17_1", "2025_06_04_13", "2025_12_03_1", "2024_10_24_1",
  "2024_12_12_19", "2025_05_28_4", "2024_10_24_7"
)

# FlexMix parameters
K_RANGE <- 2:8
N_REP <- 20  # Number of random initializations
MAX_ITER <- 300

cat(strrep("=", 70), "\n")
cat("COMPREHENSIVE FLEXMIX K-COMPARISON ANALYSIS\n")
cat(strrep("=", 70), "\n\n")

# ============================================================================
# 1. LOAD AND PREPARE DATA
# ============================================================================
cat("Loading and preparing data...\n")

df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell <- as.factor(df$Cell)
df$Dose <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

# Pivot to wide format for classification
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

# Create DA_Category
wide$DA_Category <- case_when(
  wide$Bio_Label == "Dormant_Activated" ~ "True_DA",
  wide$Cell %in% FUNCTIONALLY_DA_CELLS ~ "Functional_DA",
  wide$Bio_Label == "Permanently_Dormant" ~ "Permanently_Dormant",
  wide$Bio_Label == "No_Control" ~ "No_Control",
  TRUE ~ "Classical"
)

# Get control values and prepare delta dataset
ctrl_vals <- df %>% filter(Dose == "Control") %>% select(Cell, Control_Freq = Freq)
df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Bio_Label, DA_Category), by = "Cell")

# Prepare analysis dataset - exclude cells without trajectories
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

n_cells <- length(unique(df_delta$Cell))
n_obs <- nrow(df_delta)
n_true_da <- sum(wide$DA_Category == "True_DA")
n_func_da <- sum(wide$DA_Category == "Functional_DA")

cat(sprintf("Dataset: %d observations, %d cells\n", n_obs, n_cells))
cat(sprintf("  True DA: %d, Functional DA: %d, Total DA: %d\n", n_true_da, n_func_da, n_true_da + n_func_da))
cat(sprintf("  Classical: %d\n\n", n_cells - n_true_da - n_func_da))

# Create cell info table for tracking
cell_info <- df_delta %>%
  group_by(Cell) %>%
  summarise(
    DA_Category = first(DA_Category),
    Control_Freq = first(Control_Freq),
    .groups = "drop"
  )

# ============================================================================
# 2. FIT MODELS FOR k=2 TO k=8
# ============================================================================
cat(strrep("=", 70), "\n")
cat("FITTING MODELS (k=2 to k=8)\n")
cat(strrep("=", 70), "\n\n")

models <- list()
model_stats <- data.frame()

for (k in K_RANGE) {
  cat(sprintf("Fitting k=%d (nrep=%d)... ", k, N_REP))

  tryCatch({
    m <- stepFlexmix(
      delta_freq ~ Dose | Cell_Name,
      data = df_delta,
      k = k,
      nrep = N_REP,
      control = list(iter.max = MAX_ITER)
    )

    models[[as.character(k)]] <- m

    # Get posteriors
    post <- posterior(m)
    max_post <- apply(post, 1, max)
    assigned <- apply(post, 1, which.max)

    # Calculate entropy (normalized)
    # E = -sum(p * log(p)) / (N * log(K))
    entropy_raw <- -sum(post * log(post + 1e-10))
    entropy_norm <- entropy_raw / (nrow(post) * log(k))

    # Calculate statistics
    bic_val <- BIC(m)
    icl_val <- ICL(m)
    aic_val <- AIC(m)
    loglik_val <- logLik(m)

    # Cluster sizes
    cluster_sizes <- table(assigned)
    smallest_n <- min(cluster_sizes)
    smallest_pct <- smallest_n / length(assigned) * 100

    # Posterior quality metrics
    mean_max_post <- mean(max_post)
    pct_below_07 <- sum(max_post < 0.7) / length(max_post) * 100
    pct_below_08 <- sum(max_post < 0.8) / length(max_post) * 100
    pct_below_09 <- sum(max_post < 0.9) / length(max_post) * 100

    stats_row <- data.frame(
      k = k,
      LogLik = as.numeric(loglik_val),
      BIC = bic_val,
      ICL = icl_val,
      AIC = aic_val,
      n_params = attr(loglik_val, "df"),
      Entropy = entropy_norm,
      Mean_Max_Posterior = mean_max_post,
      Pct_Below_0.7 = pct_below_07,
      Pct_Below_0.8 = pct_below_08,
      Pct_Below_0.9 = pct_below_09,
      Smallest_Cluster_N = smallest_n,
      Smallest_Cluster_Pct = smallest_pct
    )

    model_stats <- rbind(model_stats, stats_row)

    cat(sprintf("BIC=%.1f, ICL=%.1f, MeanPost=%.3f\n", bic_val, icl_val, mean_max_post))

  }, error = function(e) {
    cat(sprintf("FAILED: %s\n", e$message))
  })
}

# Add delta columns
model_stats$delta_BIC <- model_stats$BIC - min(model_stats$BIC)
model_stats$delta_ICL <- model_stats$ICL - min(model_stats$ICL)

cat("\n")

# ============================================================================
# 3. SAVE MODEL SELECTION TABLE
# ============================================================================
cat("Saving model selection table...\n")
write.csv(model_stats, file.path(OUTPUT_DIR, "model_selection_table.csv"), row.names = FALSE)
print(model_stats)
cat("\n")

# ============================================================================
# 4. PER-CLUSTER DIAGNOSTICS & POSTERIORS FOR EACH K
# ============================================================================
cat(strrep("=", 70), "\n")
cat("GENERATING PER-K DIAGNOSTICS\n")
cat(strrep("=", 70), "\n\n")

# Also prepare DA tracking data
da_tracking <- cell_info %>% filter(DA_Category %in% c("True_DA", "Functional_DA"))

for (k in K_RANGE) {
  if (!as.character(k) %in% names(models)) next

  cat(sprintf("Processing k=%d...\n", k))
  m <- models[[as.character(k)]]

  # Get posteriors
  post <- posterior(m)
  colnames(post) <- paste0("Cluster_", 1:k, "_Posterior")

  # Cell-level assignments
  cell_assignments <- df_delta %>%
    group_by(Cell) %>%
    summarise(
      DA_Category = first(DA_Category),
      Control_Freq = first(Control_Freq),
      .groups = "drop"
    )

  # Average posteriors per cell (they should be the same across observations)
  post_df <- as.data.frame(post)
  post_df$Cell <- df_delta$Cell
  post_cell <- post_df %>%
    group_by(Cell) %>%
    summarise(across(starts_with("Cluster"), mean), .groups = "drop")

  cell_assignments <- cell_assignments %>%
    left_join(post_cell, by = "Cell")

  # Compute assigned cluster and max posterior
  post_cols <- paste0("Cluster_", 1:k, "_Posterior")
  cell_assignments$Assigned_Cluster <- apply(cell_assignments[, post_cols], 1, which.max)
  cell_assignments$Max_Posterior <- apply(cell_assignments[, post_cols], 1, max)

  # Save posteriors
  write.csv(cell_assignments, file.path(OUTPUT_DIR, sprintf("posteriors_k%d.csv", k)), row.names = FALSE)

  # Per-cluster diagnostics
  cluster_diag <- cell_assignments %>%
    group_by(Assigned_Cluster) %>%
    summarise(
      n = n(),
      pct = n() / nrow(cell_assignments) * 100,
      Mean_Max_Posterior = mean(Max_Posterior),
      Pct_Below_0.7 = sum(Max_Posterior < 0.7) / n() * 100,
      n_True_DA = sum(DA_Category == "True_DA"),
      n_Func_DA = sum(DA_Category == "Functional_DA"),
      n_Classical = sum(DA_Category == "Classical"),
      .groups = "drop"
    )

  # Add mean trajectories per cluster
  df_delta$Assigned_Cluster <- cell_assignments$Assigned_Cluster[match(df_delta$Cell, cell_assignments$Cell)]

  traj_means <- df_delta %>%
    group_by(Assigned_Cluster, Dose) %>%
    summarise(Mean_Freq = mean(Freq), SD_Freq = sd(Freq), .groups = "drop") %>%
    pivot_wider(names_from = Dose, values_from = c(Mean_Freq, SD_Freq))

  cluster_diag <- cluster_diag %>% left_join(traj_means, by = "Assigned_Cluster")

  write.csv(cluster_diag, file.path(OUTPUT_DIR, sprintf("cluster_diagnostics_k%d.csv", k)), row.names = FALSE)

  # Add to DA tracking
  da_cells_k <- cell_assignments %>%
    filter(DA_Category %in% c("True_DA", "Functional_DA")) %>%
    select(Cell, Assigned_Cluster, Max_Posterior)

  colnames(da_cells_k)[2:3] <- c(paste0("Cluster_k", k), paste0("Posterior_k", k))
  da_tracking <- da_tracking %>% left_join(da_cells_k, by = "Cell")
}

# Save DA tracking
write.csv(da_tracking, file.path(OUTPUT_DIR, "da_cell_tracking.csv"), row.names = FALSE)

# ============================================================================
# 5. GENERATE FIGURES
# ============================================================================
cat("\n")
cat(strrep("=", 70), "\n")
cat("GENERATING FIGURES\n")
cat(strrep("=", 70), "\n\n")

# Figure A: BIC/ICL/Mean Posterior vs k
cat("Figure A: Model selection plot...\n")

p1 <- ggplot(model_stats, aes(x = k, y = BIC)) +
  geom_line(color = "blue", size = 1.2) +
  geom_point(color = "blue", size = 3) +
  geom_point(data = model_stats[which.min(model_stats$BIC), ], color = "red", size = 5) +
  labs(title = "BIC vs k", x = "Number of clusters (k)", y = "BIC") +
  theme_minimal(base_size = 12)

p2 <- ggplot(model_stats, aes(x = k, y = ICL)) +
  geom_line(color = "darkgreen", size = 1.2) +
  geom_point(color = "darkgreen", size = 3) +
  geom_point(data = model_stats[which.min(model_stats$ICL), ], color = "red", size = 5) +
  labs(title = "ICL vs k", x = "Number of clusters (k)", y = "ICL") +
  theme_minimal(base_size = 12)

p3 <- ggplot(model_stats, aes(x = k, y = Mean_Max_Posterior)) +
  geom_line(color = "purple", size = 1.2) +
  geom_point(color = "purple", size = 3) +
  geom_hline(yintercept = 0.9, linetype = "dashed", color = "gray50") +
  labs(title = "Mean Max Posterior vs k", x = "Number of clusters (k)", y = "Mean Max Posterior") +
  theme_minimal(base_size = 12)

combined_plot <- p1 + p2 + p3 + plot_layout(ncol = 3)
ggsave(file.path(OUTPUT_DIR, "model_selection_plot.png"), combined_plot, width = 15, height = 5, dpi = 300)

# Figure B: Mean trajectories for each k
cat("Figure B: Mean trajectory plots...\n")

dose_order <- c("0.1 uM", "1 uM", "10 uM")
dose_num <- setNames(1:3, dose_order)

for (k in K_RANGE) {
  if (!as.character(k) %in% names(models)) next

  m <- models[[as.character(k)]]
  post <- posterior(m)
  df_delta$Assigned_Cluster <- apply(post[match(paste(df_delta$Cell, df_delta$Dose),
                                                 paste(df_delta$Cell, df_delta$Dose)), ], 1, which.max)

  # Recalculate per cell
  cell_clusters <- df_delta %>%
    group_by(Cell) %>%
    summarise(Assigned_Cluster = first(Assigned_Cluster), .groups = "drop")

  df_delta <- df_delta %>%
    select(-Assigned_Cluster) %>%
    left_join(cell_clusters, by = "Cell")

  cluster_n <- df_delta %>%
    group_by(Assigned_Cluster) %>%
    summarise(n = n_distinct(Cell), .groups = "drop")

  traj <- df_delta %>%
    mutate(Dose_num = dose_num[as.character(Dose)]) %>%
    group_by(Assigned_Cluster, Dose_num, Dose) %>%
    summarise(
      mean_delta = mean(delta_freq),
      se_delta = sd(delta_freq) / sqrt(n_distinct(Cell)),
      .groups = "drop"
    ) %>%
    left_join(cluster_n, by = "Assigned_Cluster")

  p <- ggplot(traj, aes(x = Dose_num, y = mean_delta, color = factor(Assigned_Cluster),
                        group = factor(Assigned_Cluster))) +
    geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
    geom_ribbon(aes(ymin = mean_delta - se_delta, ymax = mean_delta + se_delta,
                    fill = factor(Assigned_Cluster)), alpha = 0.2, color = NA) +
    geom_line(size = 1.2) +
    geom_point(size = 3) +
    geom_text(data = traj %>% filter(Dose == "0.1 uM"),
              aes(label = paste0("n=", n)), vjust = -1.5, size = 3.5, show.legend = FALSE) +
    scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
    scale_color_viridis_d(name = "Cluster") +
    scale_fill_viridis_d(guide = "none") +
    labs(x = "Dose", y = "dHz (change from Control)",
         title = sprintf("k=%d Cluster Trajectories (BIC=%.1f)", k, model_stats$BIC[model_stats$k == k])) +
    theme_minimal(base_size = 12)

  ggsave(file.path(OUTPUT_DIR, sprintf("mean_trajectories_k%d.png", k)), p, width = 10, height = 7, dpi = 300)
}

# Figure F: Posterior distribution violins for k=3, k=4, k=5
cat("Figure F: Posterior violin plots...\n")

violin_data <- data.frame()
for (k in c(3, 4, 5)) {
  if (!as.character(k) %in% names(models)) next

  post_file <- file.path(OUTPUT_DIR, sprintf("posteriors_k%d.csv", k))
  if (file.exists(post_file)) {
    post_df <- read.csv(post_file)
    violin_data <- rbind(violin_data, data.frame(
      k = paste0("k=", k),
      Cluster = factor(post_df$Assigned_Cluster),
      Max_Posterior = post_df$Max_Posterior
    ))
  }
}

if (nrow(violin_data) > 0) {
  p_violin <- ggplot(violin_data, aes(x = Cluster, y = Max_Posterior, fill = Cluster)) +
    geom_violin(alpha = 0.7) +
    geom_boxplot(width = 0.1, fill = "white", alpha = 0.8) +
    geom_hline(yintercept = 0.7, linetype = "dashed", color = "red", size = 1) +
    facet_wrap(~k, scales = "free_x") +
    scale_fill_viridis_d() +
    labs(x = "Cluster", y = "Max Posterior Probability",
         title = "Posterior Probability Distribution by Cluster (k=3, k=4, k=5)",
         subtitle = "Red dashed line = 0.7 threshold") +
    theme_minimal(base_size = 12) +
    theme(legend.position = "none")

  ggsave(file.path(OUTPUT_DIR, "posterior_violins_k3_k4_k5.png"), p_violin, width = 14, height = 6, dpi = 300)
}

# Figure D: Individual trajectories for k=3 and k=4
cat("Figure D: Individual trajectory plots for k=3 and k=4...\n")

for (k in c(3, 4)) {
  if (!as.character(k) %in% names(models)) next

  post_file <- file.path(OUTPUT_DIR, sprintf("posteriors_k%d.csv", k))
  if (!file.exists(post_file)) next

  post_df <- read.csv(post_file)

  # Merge with trajectory data
  df_plot <- df_delta %>%
    left_join(post_df %>% select(Cell, Assigned_Cluster, DA_Category), by = c("Cell", "DA_Category"))

  # Add wide data for control
  df_plot <- df_plot %>%
    left_join(wide %>% select(Cell, Control), by = "Cell")

  # Create full trajectory data (including Control)
  ctrl_data <- df_plot %>%
    group_by(Cell, Assigned_Cluster, DA_Category) %>%
    summarise(Control = first(Control), .groups = "drop") %>%
    mutate(Dose = "Control", Freq = Control, Dose_num = 0)

  dose_data <- df_plot %>%
    mutate(Dose_num = dose_num[as.character(Dose)]) %>%
    select(Cell, Assigned_Cluster, DA_Category, Dose, Freq, Dose_num)

  full_traj <- bind_rows(
    ctrl_data %>% select(Cell, Assigned_Cluster, DA_Category, Dose, Freq, Dose_num),
    dose_data
  ) %>%
    arrange(Cell, Dose_num)

  # Calculate means
  mean_traj <- full_traj %>%
    group_by(Assigned_Cluster, Dose_num) %>%
    summarise(Mean_Freq = mean(Freq, na.rm = TRUE), .groups = "drop")

  # Plot
  p <- ggplot(full_traj, aes(x = Dose_num, y = Freq, group = Cell)) +
    geom_line(aes(color = DA_Category), alpha = 0.3, size = 0.5) +
    geom_line(data = mean_traj, aes(x = Dose_num, y = Mean_Freq, group = 1),
              color = "black", size = 2, inherit.aes = FALSE) +
    facet_wrap(~Assigned_Cluster, labeller = labeller(Assigned_Cluster = function(x) paste("Cluster", x))) +
    scale_x_continuous(breaks = 0:3, labels = c("Ctrl", "0.1uM", "1uM", "10uM")) +
    scale_color_manual(values = c("Classical" = "gray50", "True_DA" = "red", "Functional_DA" = "orange")) +
    labs(x = "Dose", y = "Firing Rate (Hz)",
         title = sprintf("Individual Trajectories (k=%d)", k),
         subtitle = "Bold line = cluster mean; Red/Orange = DA cells") +
    theme_minimal(base_size = 12) +
    theme(legend.position = "bottom")

  ggsave(file.path(OUTPUT_DIR, sprintf("individual_trajectories_k%d.png", k)), p, width = 12, height = 8, dpi = 300)
}

# ============================================================================
# 6. DA CELL ANALYSIS
# ============================================================================
cat("\nAnalyzing DA cell clustering across k values...\n")

da_summary <- data.frame()
for (k in K_RANGE) {
  cluster_col <- paste0("Cluster_k", k)
  post_col <- paste0("Posterior_k", k)

  if (!cluster_col %in% colnames(da_tracking)) next

  # Check if DA cells are in a single cluster
  da_clusters <- da_tracking[[cluster_col]]
  dominant_cluster <- as.numeric(names(sort(table(da_clusters), decreasing = TRUE)[1]))
  n_in_dominant <- sum(da_clusters == dominant_cluster)
  pct_in_dominant <- n_in_dominant / nrow(da_tracking) * 100
  mean_post <- mean(da_tracking[[post_col]], na.rm = TRUE)

  da_summary <- rbind(da_summary, data.frame(
    k = k,
    DA_Cluster = dominant_cluster,
    N_DA_in_Cluster = n_in_dominant,
    Pct_DA_in_Cluster = pct_in_dominant,
    Mean_DA_Posterior = mean_post,
    All_DA_Together = n_in_dominant == nrow(da_tracking)
  ))
}

cat("\nDA Cell Clustering Summary:\n")
print(da_summary)
write.csv(da_summary, file.path(OUTPUT_DIR, "da_cluster_summary.csv"), row.names = FALSE)

# ============================================================================
# 7. GENERATE RECOMMENDATION
# ============================================================================
cat("\n")
cat(strrep("=", 70), "\n")
cat("GENERATING RECOMMENDATION\n")
cat(strrep("=", 70), "\n\n")

# Criteria:
# 1. No cluster should have >15% of its cells with posterior < 0.7
# 2. DA cells must form a single, well-defined cluster with mean posterior > 0.99
# 3. Minimize BIC among models that pass criteria 1 and 2
# 4. No cluster smaller than 3% of total cells

recommendation_text <- "FLEXMIX K SELECTION RECOMMENDATION\n"
recommendation_text <- paste0(recommendation_text, strrep("=", 50), "\n\n")

# Check each k
pass_all <- c()
for (k in K_RANGE) {
  if (!as.character(k) %in% names(models)) next

  recommendation_text <- paste0(recommendation_text, sprintf("\n--- k=%d ---\n", k))

  # Criterion 1: Check per-cluster posterior quality
  diag_file <- file.path(OUTPUT_DIR, sprintf("cluster_diagnostics_k%d.csv", k))
  if (file.exists(diag_file)) {
    diag <- read.csv(diag_file)
    max_pct_below_07 <- max(diag$Pct_Below_0.7)
    crit1_pass <- max_pct_below_07 <= 15
    recommendation_text <- paste0(recommendation_text,
                                   sprintf("  Criterion 1 (max %%<0.7 per cluster <= 15%%): %.1f%% - %s\n",
                                           max_pct_below_07, ifelse(crit1_pass, "PASS", "FAIL")))
  } else {
    crit1_pass <- FALSE
    recommendation_text <- paste0(recommendation_text, "  Criterion 1: NO DATA\n")
  }

  # Criterion 2: DA cells in single cluster with high posterior
  da_row <- da_summary[da_summary$k == k, ]
  if (nrow(da_row) > 0) {
    crit2_pass <- da_row$All_DA_Together && da_row$Mean_DA_Posterior >= 0.99
    recommendation_text <- paste0(recommendation_text,
                                   sprintf("  Criterion 2 (DA together, post>0.99): Together=%s, MeanPost=%.3f - %s\n",
                                           da_row$All_DA_Together, da_row$Mean_DA_Posterior,
                                           ifelse(crit2_pass, "PASS", "FAIL")))
  } else {
    crit2_pass <- FALSE
    recommendation_text <- paste0(recommendation_text, "  Criterion 2: NO DATA\n")
  }

  # Criterion 3: BIC (will evaluate after identifying passing models)
  bic_val <- model_stats$BIC[model_stats$k == k]
  recommendation_text <- paste0(recommendation_text, sprintf("  BIC: %.1f\n", bic_val))

  # Criterion 4: No cluster < 3%
  if (file.exists(diag_file)) {
    min_pct <- min(diag$pct)
    crit4_pass <- min_pct >= 3
    recommendation_text <- paste0(recommendation_text,
                                   sprintf("  Criterion 4 (min cluster >= 3%%): %.1f%% - %s\n",
                                           min_pct, ifelse(crit4_pass, "PASS", "FAIL")))
  } else {
    crit4_pass <- FALSE
    recommendation_text <- paste0(recommendation_text, "  Criterion 4: NO DATA\n")
  }

  # Overall
  all_pass <- crit1_pass && crit2_pass && crit4_pass
  recommendation_text <- paste0(recommendation_text, sprintf("  OVERALL: %s\n", ifelse(all_pass, "PASS", "FAIL")))

  if (all_pass) pass_all <- c(pass_all, k)
}

# Final recommendation
recommendation_text <- paste0(recommendation_text, "\n\n", strrep("=", 50), "\n")
recommendation_text <- paste0(recommendation_text, "FINAL RECOMMENDATION\n")
recommendation_text <- paste0(recommendation_text, strrep("=", 50), "\n\n")

if (length(pass_all) > 0) {
  # Choose k with lowest BIC among passing
  passing_bic <- model_stats[model_stats$k %in% pass_all, ]
  best_k <- passing_bic$k[which.min(passing_bic$BIC)]
  recommendation_text <- paste0(recommendation_text,
                                 sprintf("K values passing all criteria: %s\n", paste(pass_all, collapse = ", ")))
  recommendation_text <- paste0(recommendation_text,
                                 sprintf("Recommended k: %d (lowest BIC among passing = %.1f)\n",
                                         best_k, min(passing_bic$BIC)))
} else {
  # No k passes all - recommend based on best compromise
  recommendation_text <- paste0(recommendation_text, "No k value passes all criteria.\n\n")
  recommendation_text <- paste0(recommendation_text, "Best compromises:\n")
  recommendation_text <- paste0(recommendation_text, sprintf("  Best BIC: k=%d (%.1f)\n",
                                                              model_stats$k[which.min(model_stats$BIC)],
                                                              min(model_stats$BIC)))
  recommendation_text <- paste0(recommendation_text, sprintf("  Best ICL: k=%d (%.1f)\n",
                                                              model_stats$k[which.min(model_stats$ICL)],
                                                              min(model_stats$ICL)))
  recommendation_text <- paste0(recommendation_text, sprintf("  Best Mean Posterior: k=%d (%.3f)\n",
                                                              model_stats$k[which.max(model_stats$Mean_Max_Posterior)],
                                                              max(model_stats$Mean_Max_Posterior)))
}

cat(recommendation_text)
writeLines(recommendation_text, file.path(OUTPUT_DIR, "recommendation.txt"))

# ============================================================================
# 8. SUMMARY COMPARISON TABLE
# ============================================================================
cat("\nGenerating summary comparison table...\n")

summary_table <- model_stats %>%
  select(k, BIC, ICL, Mean_Max_Posterior, Pct_Below_0.7, Pct_Below_0.9, Smallest_Cluster_N, Smallest_Cluster_Pct)

# Add DA info
summary_table <- summary_table %>%
  left_join(da_summary %>% select(k, All_DA_Together, Mean_DA_Posterior), by = "k")

# Add pass/fail
summary_table$Passes_All <- summary_table$k %in% pass_all

write.csv(summary_table, file.path(OUTPUT_DIR, "k_comparison_summary.csv"), row.names = FALSE)

cat("\nSummary table:\n")
print(summary_table)

# ============================================================================
# DONE
# ============================================================================
cat("\n")
cat(strrep("=", 70), "\n")
cat("ANALYSIS COMPLETE\n")
cat(strrep("=", 70), "\n")
cat(sprintf("\nAll outputs saved to: %s\n", OUTPUT_DIR))
cat("\nFiles generated:\n")
cat("  - model_selection_table.csv\n")
cat("  - model_selection_plot.png\n")
cat("  - posteriors_k{2-8}.csv\n")
cat("  - cluster_diagnostics_k{2-8}.csv\n")
cat("  - mean_trajectories_k{2-8}.png\n")
cat("  - posterior_violins_k3_k4_k5.png\n")
cat("  - individual_trajectories_k3.png, k4.png\n")
cat("  - da_cell_tracking.csv\n")
cat("  - da_cluster_summary.csv\n")
cat("  - k_comparison_summary.csv\n")
cat("  - recommendation.txt\n")
