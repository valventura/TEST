# ============================================================
# RECONCILIATION: FlexMix Clusters vs Mixed ANOVA Populations
# ============================================================
#
# FlexMix Option A found 32 cells in the "DA-like" cluster
# Mixed ANOVA classified 17 cells as Dormant_Activated
#
# This script reconciles the two approaches to determine:
#   1. Who are the 15 "extra" cells? Are they borderline?
#   2. What does ICL (penalizes fuzzy boundaries) say about k?
#   3. How stable are assignments across bootstrap resamples?
#   4. What is the consensus set — cells BOTH methods agree on?
# ============================================================

library(flexmix)
library(dplyr)
library(tidyr)
library(readxl)
library(ggplot2)
library(gridExtra)

OUTPUT_DIR <- "outputs_Reconciliation"
if (!dir.exists(OUTPUT_DIR)) dir.create(OUTPUT_DIR)

sink_file <- file.path(OUTPUT_DIR, "Reconciliation_output.txt")
sink(sink_file, split = TRUE)

cat(strrep("=", 70), "\n")
cat("RECONCILIATION: FlexMix vs Mixed ANOVA\n")
cat("How many DA cells are there really?\n")
cat(strrep("=", 70), "\n\n")


# ============================================================
# 1. LOAD AND PREPARE DATA (same as Option A)
# ============================================================
DATA_PATH <- "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx"

df <- read_excel(DATA_PATH, sheet = "calcium_analysis_long_format")
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")
df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell   <- as.factor(df$Cell)
df$Dose   <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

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

# 3-population classification (from the ANOVA)
SUSTAINED_THRESHOLD <- 0.50
classify_3pop <- function(row) {
  ctrl <- as.numeric(row[["Control"]])
  if (is.na(ctrl)) return("No_Control")
  if (ctrl < DORMANT_THRESHOLD) {
    doses_01 <- as.numeric(row[["0.1 uM"]])
    doses_1  <- as.numeric(row[["1 uM"]])
    doses_10 <- as.numeric(row[["10 uM"]])
    all_doses <- c(doses_01, doses_1, doses_10)
    all_doses_clean <- all_doses[!is.na(all_doses)]
    if (length(all_doses_clean) == 0 || max(all_doses_clean) <= DORMANT_THRESHOLD) {
      return("Permanently_Dormant")
    }
    peak_rate <- max(all_doses_clean)
    # Check highest available dose for sustained assessment
    highest <- ifelse(!is.na(doses_10), doses_10,
               ifelse(!is.na(doses_1), doses_1, NA))
    if (!is.na(highest) && highest >= SUSTAINED_THRESHOLD * peak_rate) {
      return("DA_Sustained")
    } else {
      return("DA_Transient")
    }
  }
  return("Classical")
}
wide$Pop_3 <- apply(wide, 1, classify_3pop)

ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)
df <- df %>% left_join(ctrl_vals, by = "Cell")
df <- df %>% left_join(wide %>% select(Cell, Bio_Label, Pop_3), by = "Cell")

df_delta <- df %>%
  filter(!is.na(Control_Freq)) %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose),
    Was_Firing = as.numeric(Control_Freq > 0)
  )

cat("Data loaded:", nrow(df_delta), "observations,",
    length(unique(df_delta$Cell)), "cells\n\n")


# ============================================================
# 2. RE-FIT BEST MODEL (k=5) AND EXTRACT POSTERIORS
# ============================================================
cat(strrep("=", 70), "\n")
cat("SECTION 1: Re-fitting Option A (k=5)\n")
cat(strrep("=", 70), "\n\n")

set.seed(42)
model_k5 <- stepFlexmix(
  delta_freq ~ Dose | Cell_Name,
  data = df_delta,
  k = 5,
  nrep = 10,
  concomitant = FLXPmultinom(~ Was_Firing),
  control = list(iter.max = 300)
)

post_k5 <- posterior(model_k5)
df_delta$Cluster <- apply(post_k5, 1, which.max)
df_delta$Max_Posterior <- apply(post_k5, 1, max)

# Identify the DA-like cluster (one with lowest mean Control_Freq)
cluster_ctrl_means <- df_delta %>%
  group_by(Cluster) %>%
  summarise(mean_ctrl = mean(Control_Freq), .groups = "drop")
da_cluster <- cluster_ctrl_means$Cluster[which.min(cluster_ctrl_means$mean_ctrl)]
cat(sprintf("DA-like cluster identified: Cluster %d (mean Control = %.3f Hz)\n\n",
            da_cluster, min(cluster_ctrl_means$mean_ctrl)))

# Cell-level summary
cell_info <- df_delta %>%
  group_by(Cell) %>%
  summarise(
    Cluster = first(Cluster),
    Mean_Posterior = mean(Max_Posterior),
    Control_Freq = first(Control_Freq),
    Was_Firing = first(Was_Firing),
    .groups = "drop"
  ) %>%
  left_join(wide %>% select(Cell, Bio_Label, Pop_3,
                             `0.1 uM`, `1 uM`, `10 uM`, Washout),
            by = "Cell")


# ============================================================
# 3. THE 15 EXTRA CELLS: Who are they?
# ============================================================
cat(strrep("=", 70), "\n")
cat("SECTION 2: The 15 'Extra' Cells in the DA Cluster\n")
cat("(Cells FlexMix puts with DA but ANOVA doesn't call DA)\n")
cat(strrep("=", 70), "\n\n")

da_cluster_cells <- cell_info %>% filter(Cluster == da_cluster)
extra_cells <- da_cluster_cells %>%
  filter(Bio_Label != "Dormant_Activated") %>%
  arrange(Bio_Label, Control_Freq)

cat(sprintf("DA cluster (Cluster %d): %d cells total\n", da_cluster, nrow(da_cluster_cells)))
cat(sprintf("  Biologically DA: %d\n", sum(da_cluster_cells$Bio_Label == "Dormant_Activated")))
cat(sprintf("  Extra (not bio DA): %d\n", nrow(extra_cells)))
cat(sprintf("    - Classical: %d\n", sum(extra_cells$Bio_Label == "Classical")))
cat(sprintf("    - Permanently Dormant: %d\n", sum(extra_cells$Bio_Label == "Permanently_Dormant")))

cat("\n--- Detailed Profile of Extra Cells ---\n")
cat(sprintf("%-22s %-22s %8s %8s %8s %8s %8s %8s\n",
            "Cell", "Bio_Label", "Control", "0.1uM", "1uM", "10uM", "Wash", "Post.Prob"))
cat(strrep("-", 108), "\n")

for (i in 1:nrow(extra_cells)) {
  r <- extra_cells[i, ]
  cat(sprintf("%-22s %-22s %8.3f %8.3f %8.3f %8.3f %8s %8.3f\n",
              as.character(r$Cell), r$Bio_Label,
              r$Control_Freq,
              ifelse(is.na(r$`0.1 uM`), NA, r$`0.1 uM`),
              ifelse(is.na(r$`1 uM`), NA, r$`1 uM`),
              ifelse(is.na(r$`10 uM`), NA, r$`10 uM`),
              ifelse(is.na(r$Washout), "NA", sprintf("%.3f", r$Washout)),
              r$Mean_Posterior))
}

# Summary statistics for extra cells
cat("\n--- Summary of Extra Cells ---\n")
cat(sprintf("  Control freq range: %.3f - %.3f Hz\n",
            min(extra_cells$Control_Freq), max(extra_cells$Control_Freq)))
cat(sprintf("  Mean posterior prob: %.3f\n", mean(extra_cells$Mean_Posterior)))
cat(sprintf("  Compare to bio-DA cells: mean posterior = %.3f\n",
            mean(da_cluster_cells$Mean_Posterior[da_cluster_cells$Bio_Label == "Dormant_Activated"])))


# ============================================================
# 4. ICL: INTEGRATED COMPLETE-DATA LIKELIHOOD
#    Unlike BIC, ICL penalizes fuzzy cluster boundaries.
#    Favors well-separated clusters.
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("SECTION 3: ICL vs BIC\n")
cat("ICL penalizes fuzzy assignments — favors cleaner clusters\n")
cat(strrep("=", 70), "\n\n")

# Compute ICL = BIC - 2 * mean(log(max_posterior))
# More precisely: ICL = BIC + entropy penalty
compute_icl <- function(model, data) {
  bic_val <- BIC(model)
  post <- posterior(model)
  # Entropy of posterior: -sum(p * log(p))
  entropy <- -sum(post * log(pmax(post, 1e-300)))
  icl_val <- bic_val + 2 * entropy
  return(list(BIC = bic_val, entropy = entropy, ICL = icl_val))
}

cat("--- Fitting models k=2:8 and computing ICL ---\n")
results_table <- data.frame(k = 2:8, BIC = NA, Entropy = NA, ICL = NA)

set.seed(42)
for (k in 2:8) {
  cat(sprintf("  k = %d ... ", k))
  tryCatch({
    m <- stepFlexmix(
      delta_freq ~ Dose | Cell_Name,
      data = df_delta,
      k = k,
      nrep = 5,
      concomitant = FLXPmultinom(~ Was_Firing),
      control = list(iter.max = 200)
    )
    icl_result <- compute_icl(m, df_delta)
    results_table$BIC[k - 1] <- icl_result$BIC
    results_table$Entropy[k - 1] <- icl_result$entropy
    results_table$ICL[k - 1] <- icl_result$ICL
    cat(sprintf("BIC = %.1f, Entropy = %.1f, ICL = %.1f\n",
                icl_result$BIC, icl_result$entropy, icl_result$ICL))
  }, error = function(e) {
    cat(sprintf("FAILED: %s\n", e$message))
  })
}

best_bic_k <- results_table$k[which.min(results_table$BIC)]
best_icl_k <- results_table$k[which.min(results_table$ICL)]

cat(sprintf("\nBest k by BIC: %d (BIC = %.1f)\n", best_bic_k, min(results_table$BIC, na.rm = TRUE)))
cat(sprintf("Best k by ICL: %d (ICL = %.1f)\n", best_icl_k, min(results_table$ICL, na.rm = TRUE)))

if (best_bic_k != best_icl_k) {
  cat("\n*** BIC and ICL DISAGREE ***\n")
  cat(sprintf("BIC prefers k=%d (more clusters, possibly fuzzy)\n", best_bic_k))
  cat(sprintf("ICL prefers k=%d (fewer clusters, better separated)\n", best_icl_k))
} else {
  cat(sprintf("\nBIC and ICL AGREE: k=%d\n", best_bic_k))
}

# Plot BIC vs ICL
png(file.path(OUTPUT_DIR, "BIC_vs_ICL.png"), width = 800, height = 500)
par(mar = c(5, 4, 4, 4))

plot(results_table$k, results_table$BIC, type = "b", col = "#E74C3C", lwd = 2.5,
     pch = 16, cex = 1.5, xlab = "Number of clusters (k)", ylab = "BIC",
     main = "BIC vs ICL: Finding the True Number of Clusters")
par(new = TRUE)
plot(results_table$k, results_table$ICL, type = "b", col = "#3498DB", lwd = 2.5,
     pch = 17, cex = 1.5, axes = FALSE, xlab = "", ylab = "")
axis(4, col = "#3498DB", col.axis = "#3498DB")
mtext("ICL", side = 4, line = 2.5, col = "#3498DB")

# Mark the best k for each
points(best_bic_k, results_table$BIC[best_bic_k - 1], col = "#E74C3C",
       pch = 1, cex = 3, lwd = 2)
points(best_icl_k, results_table$ICL[best_icl_k - 1], col = "#3498DB",
       pch = 1, cex = 3, lwd = 2)

legend("topright", legend = c(
  paste0("BIC (best k=", best_bic_k, ")"),
  paste0("ICL (best k=", best_icl_k, ")")
), col = c("#E74C3C", "#3498DB"), lwd = 2, pch = c(16, 17), cex = 1.1)
grid()
dev.off()
cat("\nSaved:", file.path(OUTPUT_DIR, "BIC_vs_ICL.png"), "\n")


# ============================================================
# 5. BOOTSTRAP STABILITY ANALYSIS
#    Resample cells (with replacement), refit, measure how
#    often cell pairs co-cluster.
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("SECTION 4: Bootstrap Stability Analysis\n")
cat("How consistently do cells cluster together across resamples?\n")
cat(strrep("=", 70), "\n\n")

N_BOOT <- 100
cat(sprintf("Running %d bootstrap iterations...\n", N_BOOT))

all_cells <- unique(df_delta$Cell_Name)
n_cells <- length(all_cells)

# Co-clustering matrix: how often do cell i and j end up in the same cluster?
cocluster <- matrix(0, nrow = n_cells, ncol = n_cells)
both_present <- matrix(0, nrow = n_cells, ncol = n_cells)
rownames(cocluster) <- colnames(cocluster) <- all_cells
rownames(both_present) <- colnames(both_present) <- all_cells

# Also track individual cell stability
cell_cluster_counts <- matrix(0, nrow = n_cells, ncol = 8)
rownames(cell_cluster_counts) <- all_cells

set.seed(123)
n_converged <- 0

for (b in 1:N_BOOT) {
  if (b %% 10 == 0) cat(sprintf("  Iteration %d/%d\n", b, N_BOOT))

  # Resample cells with replacement
  boot_cells <- sample(all_cells, n_cells, replace = TRUE)
  boot_data <- df_delta %>% filter(Cell_Name %in% boot_cells)

  # Handle duplicated cells by creating unique IDs
  boot_data <- boot_data %>%
    mutate(Boot_Cell = paste0(Cell_Name, "_", match(Cell_Name, boot_cells)))

  tryCatch({
    m_boot <- stepFlexmix(
      delta_freq ~ Dose | Cell_Name,
      data = boot_data,
      k = best_bic_k,
      nrep = 3,
      concomitant = FLXPmultinom(~ Was_Firing),
      control = list(iter.max = 150)
    )

    post_boot <- posterior(m_boot)
    boot_data$Boot_Cluster <- apply(post_boot, 1, which.max)

    # Get cell-level cluster assignments
    cell_assign <- boot_data %>%
      group_by(Cell_Name) %>%
      summarise(Boot_Cluster = first(Boot_Cluster), .groups = "drop")

    # Update co-clustering matrix
    present_cells <- unique(cell_assign$Cell_Name)
    for (i in seq_along(present_cells)) {
      ci <- cell_assign$Boot_Cluster[cell_assign$Cell_Name == present_cells[i]]
      for (j in i:length(present_cells)) {
        cj <- cell_assign$Boot_Cluster[cell_assign$Cell_Name == present_cells[j]]
        both_present[present_cells[i], present_cells[j]] <-
          both_present[present_cells[i], present_cells[j]] + 1
        both_present[present_cells[j], present_cells[i]] <-
          both_present[present_cells[j], present_cells[i]] + 1
        if (ci == cj) {
          cocluster[present_cells[i], present_cells[j]] <-
            cocluster[present_cells[i], present_cells[j]] + 1
          cocluster[present_cells[j], present_cells[i]] <-
            cocluster[present_cells[j], present_cells[i]] + 1
        }
      }
    }

    n_converged <- n_converged + 1
  }, error = function(e) {
    # Skip failed iterations
  })
}

cat(sprintf("\nConverged: %d / %d iterations\n", n_converged, N_BOOT))

# Normalize co-clustering matrix
cocluster_prob <- cocluster / pmax(both_present, 1)

# Stability score: mean co-clustering probability with same-cluster members
cell_info$Stability <- NA
for (i in 1:nrow(cell_info)) {
  cell_name <- as.character(cell_info$Cell[i])
  same_cluster <- as.character(cell_info$Cell[cell_info$Cluster == cell_info$Cluster[i]])
  same_cluster <- same_cluster[same_cluster != cell_name]
  if (length(same_cluster) > 0 && cell_name %in% rownames(cocluster_prob)) {
    valid_others <- same_cluster[same_cluster %in% colnames(cocluster_prob)]
    if (length(valid_others) > 0) {
      cell_info$Stability[i] <- mean(cocluster_prob[cell_name, valid_others])
    }
  }
}

# Report stability by cluster
cat("\n--- Cluster Stability (mean co-clustering probability) ---\n")
stab_summary <- cell_info %>%
  group_by(Cluster) %>%
  summarise(
    n = n(),
    mean_stability = mean(Stability, na.rm = TRUE),
    min_stability = min(Stability, na.rm = TRUE),
    pct_stable = mean(Stability > 0.75, na.rm = TRUE) * 100,
    .groups = "drop"
  )
print(as.data.frame(stab_summary))

# DA cluster stability
cat(sprintf("\n--- DA Cluster (Cluster %d) Stability by Bio Label ---\n", da_cluster))
da_stab <- cell_info %>%
  filter(Cluster == da_cluster) %>%
  group_by(Bio_Label) %>%
  summarise(
    n = n(),
    mean_stability = mean(Stability, na.rm = TRUE),
    min_stability = min(Stability, na.rm = TRUE),
    .groups = "drop"
  )
print(as.data.frame(da_stab))


# ============================================================
# 6. CONSENSUS CLASSIFICATION
#    Combine biological threshold + FlexMix + stability
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("SECTION 5: Consensus Classification\n")
cat("Combining biological criteria, FlexMix, and stability\n")
cat(strrep("=", 70), "\n\n")

cell_info$In_FlexMix_DA <- cell_info$Cluster == da_cluster
cell_info$Is_Bio_DA <- cell_info$Bio_Label == "Dormant_Activated"
cell_info$Is_Stable <- !is.na(cell_info$Stability) & cell_info$Stability > 0.75

# Consensus tiers
cell_info$Consensus <- case_when(
  cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA & cell_info$Is_Stable ~
    "Tier 1: Both methods + stable",
  cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA ~
    "Tier 2: Both methods, less stable",
  cell_info$Is_Bio_DA & !cell_info$In_FlexMix_DA ~
    "Tier 3: Bio DA only (FlexMix disagrees)",
  !cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA & cell_info$Is_Stable ~
    "Tier 4: FlexMix DA + stable (bio misses)",
  !cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA ~
    "Tier 5: FlexMix DA only, unstable",
  TRUE ~ "Not DA"
)

cat("--- Consensus Tiers ---\n")
tier_summary <- cell_info %>%
  group_by(Consensus) %>%
  summarise(n = n(), .groups = "drop") %>%
  arrange(Consensus)
for (i in 1:nrow(tier_summary)) {
  cat(sprintf("  %s: %d cells\n", tier_summary$Consensus[i], tier_summary$n[i]))
}

# Detailed view of each tier
cat("\n--- Tier 1: Highest confidence DA cells ---\n")
tier1 <- cell_info %>% filter(grepl("Tier 1", Consensus))
if (nrow(tier1) > 0) {
  cat(sprintf("%-22s %8s %8s %8s %8s %10s %8s\n",
              "Cell", "Control", "0.1uM", "1uM", "10uM", "Posterior", "Stab."))
  cat(strrep("-", 90), "\n")
  for (i in 1:nrow(tier1)) {
    r <- tier1[i, ]
    cat(sprintf("%-22s %8.3f %8.3f %8.3f %8.3f %10.3f %8.3f\n",
                as.character(r$Cell), r$Control_Freq,
                ifelse(is.na(r$`0.1 uM`), NA, r$`0.1 uM`),
                ifelse(is.na(r$`1 uM`), NA, r$`1 uM`),
                ifelse(is.na(r$`10 uM`), NA, r$`10 uM`),
                r$Mean_Posterior, r$Stability))
  }
}

cat("\n--- Tier 4: Potential DA cells missed by bio threshold ---\n")
tier4 <- cell_info %>% filter(grepl("Tier 4", Consensus))
if (nrow(tier4) > 0) {
  cat(sprintf("%-22s %-22s %8s %8s %8s %8s %10s %8s\n",
              "Cell", "Bio_Label", "Control", "0.1uM", "1uM", "10uM", "Posterior", "Stab."))
  cat(strrep("-", 110), "\n")
  for (i in 1:nrow(tier4)) {
    r <- tier4[i, ]
    cat(sprintf("%-22s %-22s %8.3f %8.3f %8.3f %8.3f %10.3f %8.3f\n",
                as.character(r$Cell), r$Bio_Label, r$Control_Freq,
                ifelse(is.na(r$`0.1 uM`), NA, r$`0.1 uM`),
                ifelse(is.na(r$`1 uM`), NA, r$`1 uM`),
                ifelse(is.na(r$`10 uM`), NA, r$`10 uM`),
                r$Mean_Posterior, r$Stability))
  }
  cat("\nThese cells have DA-like trajectories and stable FlexMix assignment\n")
  cat("but don't meet the strict biological threshold (Control < 0.1 Hz + activates > 0.1 Hz)\n")
} else {
  cat("No Tier 4 cells found.\n")
}

cat("\n--- Tier 5: Weak FlexMix-only DA (unstable) ---\n")
tier5 <- cell_info %>% filter(grepl("Tier 5", Consensus))
if (nrow(tier5) > 0) {
  cat(sprintf("%-22s %-22s %8s %8s %8s %8s %10s %8s\n",
              "Cell", "Bio_Label", "Control", "0.1uM", "1uM", "10uM", "Posterior", "Stab."))
  cat(strrep("-", 110), "\n")
  for (i in 1:nrow(tier5)) {
    r <- tier5[i, ]
    cat(sprintf("%-22s %-22s %8.3f %8.3f %8.3f %8.3f %10.3f %8.3f\n",
                as.character(r$Cell), r$Bio_Label, r$Control_Freq,
                ifelse(is.na(r$`0.1 uM`), NA, r$`0.1 uM`),
                ifelse(is.na(r$`1 uM`), NA, r$`1 uM`),
                ifelse(is.na(r$`10 uM`), NA, r$`10 uM`),
                r$Mean_Posterior, r$Stability))
  }
  cat("\nThese cells are borderline — FlexMix groups them with DA\n")
  cat("but they are not stable across bootstrap resamples.\n")
} else {
  cat("No Tier 5 cells found.\n")
}


# ============================================================
# 7. COUNT SUMMARY: How many DA cells?
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("SECTION 6: How Many DA Cells Are There?\n")
cat(strrep("=", 70), "\n\n")

n_bio <- sum(cell_info$Is_Bio_DA)
n_flex <- sum(cell_info$In_FlexMix_DA)
n_both <- sum(cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA)
n_bio_only <- sum(cell_info$Is_Bio_DA & !cell_info$In_FlexMix_DA)
n_flex_only <- sum(!cell_info$Is_Bio_DA & cell_info$In_FlexMix_DA)
n_consensus_strict <- sum(grepl("Tier 1|Tier 2", cell_info$Consensus))
n_consensus_broad <- sum(grepl("Tier 1|Tier 2|Tier 4", cell_info$Consensus))

cat(sprintf("  Biological classification (threshold): %d DA cells\n", n_bio))
cat(sprintf("  FlexMix Cluster %d:                     %d cells\n", da_cluster, n_flex))
cat(sprintf("  Overlap (both methods agree):           %d cells\n", n_both))
cat(sprintf("  Bio DA only (FlexMix disagrees):        %d cells\n", n_bio_only))
cat(sprintf("  FlexMix DA only (bio disagrees):        %d cells\n", n_flex_only))
cat(sprintf("\n  CONSENSUS (strict: both methods):        %d cells\n", n_consensus_strict))
cat(sprintf("  CONSENSUS (broad: + stable FlexMix):    %d cells\n", n_consensus_broad))

cat("\n--- Answer ---\n")
cat(sprintf("  Minimum estimate (strict consensus):    %d cells\n", n_consensus_strict))
cat(sprintf("  Best estimate (bio threshold):          %d cells\n", n_bio))
cat(sprintf("  Maximum estimate (FlexMix cluster):     %d cells\n", n_flex))
cat(sprintf("  Recommended (consensus + stable):       %d cells\n", n_consensus_broad))


# ============================================================
# 8. VISUALIZATION
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("GENERATING FIGURES\n")
cat(strrep("=", 70), "\n\n")

# Prepare data for Venn-style bar chart
venn_data <- data.frame(
  Category = c("Bio DA only", "Both methods", "FlexMix only\n(stable)", "FlexMix only\n(unstable)"),
  Count = c(
    n_bio_only,
    n_both,
    sum(grepl("Tier 4", cell_info$Consensus)),
    sum(grepl("Tier 5", cell_info$Consensus))
  ),
  Fill = c("#3498DB", "#2ECC71", "#F39C12", "#E74C3C")
)
venn_data$Category <- factor(venn_data$Category, levels = venn_data$Category)

p_venn <- ggplot(venn_data, aes(x = Category, y = Count, fill = Category)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = Count), vjust = -0.5, size = 5, fontface = "bold") +
  scale_fill_manual(values = c("#3498DB", "#2ECC71", "#F39C12", "#E74C3C")) +
  labs(x = "", y = "Number of cells",
       title = "Reconciliation: Who is DA?",
       subtitle = sprintf("Bio threshold: %d | FlexMix: %d | Both agree: %d",
                           n_bio, n_flex, n_both)) +
  theme_minimal(base_size = 13) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "none") +
  ylim(0, max(venn_data$Count) * 1.2)

# Trajectory plot colored by consensus tier
dose_num <- c("0.1 uM" = 1, "1 uM" = 2, "10 uM" = 3)
tier_colors <- c(
  "Tier 1: Both methods + stable" = "#2ECC71",
  "Tier 2: Both methods, less stable" = "#82E0AA",
  "Tier 4: FlexMix DA + stable (bio misses)" = "#F39C12",
  "Tier 5: FlexMix DA only, unstable" = "#E74C3C",
  "Not DA" = "grey80"
)

df_plot <- df_delta %>%
  left_join(cell_info %>% select(Cell, Consensus), by = "Cell") %>%
  filter(Consensus != "Not DA") %>%
  mutate(Dose_num = dose_num[as.character(Dose)])

# Also add the "Tier 3" if any exist
tier_colors <- c(tier_colors, "Tier 3: Bio DA only (FlexMix disagrees)" = "#3498DB")

p_traj <- ggplot(df_plot, aes(x = Dose_num, y = delta_freq,
                               group = Cell, color = Consensus)) +
  geom_hline(yintercept = 0, linetype = "dashed", alpha = 0.5) +
  geom_line(linewidth = 0.8, alpha = 0.7) +
  geom_point(size = 1.5, alpha = 0.7) +
  scale_x_continuous(breaks = 1:3, labels = c("0.1uM", "1uM", "10uM")) +
  scale_color_manual(values = tier_colors, drop = TRUE) +
  labs(x = "Dose", y = "dHz (change from Control)",
       title = "DA Cell Trajectories by Consensus Tier",
       color = "Classification") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"),
        legend.position = "bottom",
        legend.text = element_text(size = 8)) +
  guides(color = guide_legend(ncol = 2))

# Stability histogram for DA cluster
stab_data <- cell_info %>%
  filter(Cluster == da_cluster) %>%
  mutate(Source = ifelse(Is_Bio_DA, "Bio DA (17)", "Extra (FlexMix only)"))

p_stab <- ggplot(stab_data, aes(x = Stability, fill = Source)) +
  geom_histogram(bins = 15, alpha = 0.7, position = "identity") +
  geom_vline(xintercept = 0.75, linetype = "dashed", color = "red", linewidth = 1) +
  annotate("text", x = 0.75, y = Inf, label = "Stability\nthreshold", vjust = 2,
           hjust = -0.1, color = "red", size = 3.5) +
  scale_fill_manual(values = c("Bio DA (17)" = "#2ECC71", "Extra (FlexMix only)" = "#E74C3C")) +
  labs(x = "Bootstrap Stability Score", y = "Count",
       title = sprintf("Cluster %d Stability: Bio DA vs Extra Cells", da_cluster),
       fill = "") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# BIC vs ICL (already saved separately, but include in combined)
p_bic_icl <- ggplot(results_table, aes(x = k)) +
  geom_line(aes(y = BIC, color = "BIC"), linewidth = 1.5) +
  geom_point(aes(y = BIC, color = "BIC"), size = 3) +
  geom_line(aes(y = ICL, color = "ICL"), linewidth = 1.5) +
  geom_point(aes(y = ICL, color = "ICL"), size = 3) +
  scale_color_manual(values = c("BIC" = "#E74C3C", "ICL" = "#3498DB")) +
  labs(x = "Number of clusters (k)", y = "Information Criterion",
       title = "BIC vs ICL",
       subtitle = sprintf("BIC best: k=%d | ICL best: k=%d", best_bic_k, best_icl_k),
       color = "") +
  theme_minimal(base_size = 12) +
  theme(plot.title = element_text(face = "bold"))

# Combine 4-panel
combined <- grid.arrange(
  p_bic_icl, p_venn, p_traj, p_stab,
  ncol = 2, nrow = 2,
  top = grid::textGrob(
    "FlexMix vs Mixed ANOVA: Reconciliation Analysis",
    gp = grid::gpar(fontsize = 15, fontface = "bold")
  )
)

ggsave(file.path(OUTPUT_DIR, "Reconciliation_4panel.png"), combined,
       width = 16, height = 12, dpi = 300)
cat("Saved:", file.path(OUTPUT_DIR, "Reconciliation_4panel.png"), "\n")


# ============================================================
# 9. FINAL ANSWER
# ============================================================
cat("\n\n", strrep("=", 70), "\n")
cat("CONCLUSION\n")
cat(strrep("=", 70), "\n")
cat(sprintf("
THE TRUE NUMBER OF DA CELLS:

  Method                        n DA    Notes
  -------------------------------------------------------------------
  Biological threshold          %d      Strict: Control<0.1 & activates>0.1
  FlexMix unsupervised          %d      Trajectory shape clustering
  Both methods agree            %d      Highest confidence
  Consensus (+ stable FlexMix)  %d      Recommended for paper

  BIC optimal k:  %d clusters
  ICL optimal k:  %d clusters (penalizes fuzzy assignments)

INTERPRETATION:
  - The 'core' DA population is %d cells (both methods agree)
  - %d additional cells have DA-like trajectories (FlexMix only)
  - Of those, %d are bootstrap-stable (Tier 4 — likely real)
  - The remaining %d are borderline (Tier 5 — assignment uncertain)

  The biological threshold (0.1 Hz) is a reasonable but arbitrary
  cutoff. FlexMix suggests some cells just ABOVE the threshold
  behave more like DA cells than Classical cells.

  For the paper, we recommend reporting:
    '%d cells classified as DA by biological criteria,
     validated by unsupervised FlexMix clustering which
     independently groups %d/%d DA cells into a single cluster
     (100%% recall). The DA cluster also contains %d additional
     cells with DA-like trajectories.'
",
n_bio, n_flex, n_both, n_consensus_broad,
best_bic_k, best_icl_k,
n_both, n_flex_only,
sum(grepl("Tier 4", cell_info$Consensus)),
sum(grepl("Tier 5", cell_info$Consensus)),
n_bio, n_both, n_bio,
n_flex_only
))

cat("\nOUTPUT FILES:\n")
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "Reconciliation_output.txt")))
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "BIC_vs_ICL.png")))
cat(sprintf("  %s\n", file.path(OUTPUT_DIR, "Reconciliation_4panel.png")))

cat("\nDone.\n")
sink()
