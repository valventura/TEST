# FlexMix Analysis with Updated Exclusion Criteria
# - Excludes 5 additional cells with Control but NO treatment data
# - seed=100, nrep=50

library(readxl)
library(tidyverse)
library(flexmix)
library(ggplot2)

set.seed(100)

cat(strrep("=", 70), "\n")
cat("FLEXMIX ANALYSIS WITH UPDATED EXCLUSION CRITERIA\n")
cat(strrep("=", 70), "\n")
cat("Settings: seed=100, nrep=50\n\n")

#==============================================================================
# CONFIGURATION
#==============================================================================
BASE_DIR <- "C:/Users/venturasubirav2/claude/TEST/SAN_cell_trajectory_analysis"
DATA_PATH <- file.path(BASE_DIR, "UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx")
OUTPUT_DIR <- file.path(BASE_DIR, "outputs_FINAL_CONSOLIDATED")
setwd(OUTPUT_DIR)

# FlexMix parameters
K_RANGE <- 2:8
N_REP <- 50
MAX_ITER <- 500

# The 7 Functionally DA cells
FUNCTIONALLY_DA_CELLS <- c(
  "2025_09_17_1", "2025_06_04_13", "2025_12_03_1", "2024_10_24_1",
  "2024_12_12_19", "2025_05_28_4", "2024_10_24_7"
)

#==============================================================================
# LOAD DATA
#==============================================================================
cat("Loading data...\n")
df <- read_excel(DATA_PATH)
df <- df[, 1:4]
colnames(df) <- c("Rabbit", "Cell", "Dose", "Freq")

df$Freq <- as.numeric(as.character(df$Freq))
df$Rabbit <- as.factor(df$Rabbit)
df$Cell <- as.character(df$Cell)
df$Dose <- factor(df$Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM", "Washout"))

cat("Raw data:", nrow(df), "rows,", length(unique(df$Cell)), "unique cells\n\n")

#==============================================================================
# PIVOT TO WIDE FORMAT
#==============================================================================
wide <- df %>%
  select(Rabbit, Cell, Dose, Freq) %>%
  pivot_wider(names_from = Dose, values_from = Freq)

#==============================================================================
# EXCLUSION CRITERIA
#==============================================================================
cat(strrep("=", 70), "\n")
cat("EXCLUSION CRITERIA\n")
cat(strrep("=", 70), "\n\n")

# Define dormant threshold
DORMANT_THRESHOLD <- 0.0  # Exactly 0 for DA classification

# 1. NO_CONTROL: Missing Control measurement
no_control <- wide %>% filter(is.na(Control)) %>% pull(Cell)
cat("1. NO_CONTROL (missing baseline):", length(no_control), "cells\n")

# 2. NO_TREATMENT: Has Control but ALL treatment doses are NA
no_treatment <- wide %>%
  filter(!is.na(Control)) %>%
  filter(is.na(`0.1 uM`) & is.na(`1 uM`) & is.na(`10 uM`)) %>%
  pull(Cell)

cat("2. NO_TREATMENT (Control exists but all treatment NA):", length(no_treatment), "cells\n")
cat("   Cells:\n")
for(cell in no_treatment) {
  ctrl_val <- wide %>% filter(Cell == cell) %>% pull(Control)
  cat("   -", cell, "(Control =", round(ctrl_val, 3), "Hz)\n")
}

# 3. PERMANENTLY_DORMANT: Control = 0 AND never activates
#    BUT only check cells that have treatment data
has_treatment_data <- wide %>%
  filter(!is.na(Control)) %>%
  filter(!Cell %in% no_treatment) %>%
  filter(Control == 0)

permanently_dormant <- c()
for(i in 1:nrow(has_treatment_data)) {
  row <- has_treatment_data[i,]
  doses <- c(row$`0.1 uM`, row$`1 uM`, row$`10 uM`)
  # Cell activates if any dose > 0
  if(all(is.na(doses) | doses <= 0)) {
    permanently_dormant <- c(permanently_dormant, row$Cell)
  }
}

cat("3. PERMANENTLY_DORMANT (Control=0, never activates):", length(permanently_dormant), "cells\n")

# Total exclusions
all_excluded <- unique(c(no_control, no_treatment, permanently_dormant))
cat("\nTOTAL EXCLUDED:", length(all_excluded), "cells\n")
cat("  - NO_CONTROL:", length(no_control), "\n")
cat("  - NO_TREATMENT:", length(no_treatment), "\n")
cat("  - PERMANENTLY_DORMANT:", length(permanently_dormant), "\n")

#==============================================================================
# CLASSIFY CELLS
#==============================================================================
classify_cell <- function(cell_name, wide_df) {
  row <- wide_df %>% filter(Cell == cell_name)
  if(nrow(row) == 0) return("Unknown")

  ctrl <- row$Control
  if(is.na(ctrl)) return("No_Control")

  # Check if all treatment is NA
  if(is.na(row$`0.1 uM`) && is.na(row$`1 uM`) && is.na(row$`10 uM`)) {
    return("No_Treatment")
  }

  if(ctrl == 0) {
    doses <- c(row$`0.1 uM`, row$`1 uM`, row$`10 uM`)
    if(any(!is.na(doses) & doses > 0)) return("True_DA")
    return("Permanently_Dormant")
  }

  if(cell_name %in% FUNCTIONALLY_DA_CELLS) return("Functional_DA")

  return("Classical")
}

wide$DA_Category <- sapply(wide$Cell, function(x) classify_cell(x, wide))

cat("\nCell classification:\n")
print(table(wide$DA_Category))

#==============================================================================
# PREPARE ANALYSIS DATASET
#==============================================================================
kept_cells <- setdiff(unique(df$Cell), all_excluded)
cat("\nCells for analysis:", length(kept_cells), "\n")

# Get control values
ctrl_vals <- df %>%
  filter(Dose == "Control") %>%
  select(Cell, Control_Freq = Freq)

# Join and prepare
df_analysis <- df %>%
  filter(Cell %in% kept_cells) %>%
  filter(Dose %in% c("0.1 uM", "1 uM", "10 uM")) %>%
  filter(!is.na(Freq)) %>%
  left_join(ctrl_vals, by = "Cell") %>%
  left_join(wide %>% select(Cell, DA_Category), by = "Cell") %>%
  filter(!is.na(Control_Freq)) %>%
  mutate(
    delta_freq = Freq - Control_Freq,
    Cell_Name = as.character(Cell),
    Dose = droplevels(Dose)
  )

cat("Analysis dataset:", nrow(df_analysis), "observations,",
    length(unique(df_analysis$Cell)), "cells\n")

# Cell type counts
cell_counts <- df_analysis %>%
  distinct(Cell, DA_Category) %>%
  count(DA_Category)
cat("\nCell types in analysis:\n")
print(cell_counts)

#==============================================================================
# FIT FLEXMIX MODELS
#==============================================================================
cat("\n", strrep("=", 70), "\n")
cat("FITTING FLEXMIX MODELS (k=2 to k=8, nrep=50)\n")
cat(strrep("=", 70), "\n\n")

models <- list()
model_stats <- data.frame()

for(k in K_RANGE) {
  cat(sprintf("Fitting k=%d... ", k))

  tryCatch({
    m <- stepFlexmix(
      delta_freq ~ Dose | Cell_Name,
      data = df_analysis,
      k = k,
      nrep = N_REP,
      control = list(iter.max = MAX_ITER)
    )

    models[[as.character(k)]] <- m

    # Get posteriors
    post <- posterior(m)
    max_post <- apply(post, 1, max)

    # Cell-level stats
    cell_stats <- df_analysis %>%
      mutate(max_posterior = max_post) %>%
      group_by(Cell) %>%
      summarise(mean_max_post = mean(max_posterior), .groups = 'drop')

    stats <- data.frame(
      k = k,
      BIC = BIC(m),
      ICL = ICL(m),
      LogLik = logLik(m),
      Mean_Posterior = mean(cell_stats$mean_max_post),
      Pct_Below_0.7 = 100 * mean(cell_stats$mean_max_post < 0.7)
    )

    model_stats <- rbind(model_stats, stats)
    cat(sprintf("BIC=%.1f, ICL=%.1f, Mean Post=%.3f\n",
                BIC(m), ICL(m), mean(cell_stats$mean_max_post)))

  }, error = function(e) {
    cat("ERROR:", e$message, "\n")
  })
}

#==============================================================================
# MODEL SELECTION TABLE
#==============================================================================
cat("\n", strrep("=", 70), "\n")
cat("MODEL SELECTION TABLE\n")
cat(strrep("=", 70), "\n\n")

print(model_stats)

cat("\nBest BIC: k =", model_stats$k[which.min(model_stats$BIC)],
    "(", round(min(model_stats$BIC), 1), ")\n")
cat("Best ICL: k =", model_stats$k[which.min(model_stats$ICL)],
    "(", round(min(model_stats$ICL), 1), ")\n")

write.csv(model_stats, "model_selection_table_UPDATED.csv", row.names = FALSE)

#==============================================================================
# COMPARE WITH PREVIOUS ANALYSIS (OLD BIC at k=3)
#==============================================================================
cat("\n", strrep("=", 70), "\n")
cat("COMPARISON WITH PREVIOUS ANALYSIS\n")
cat(strrep("=", 70), "\n\n")

old_bic_k3 <- 1204.7  # From previous analysis
new_bic_k3 <- model_stats$BIC[model_stats$k == 3]

cat("Previous BIC at k=3:", old_bic_k3, "\n")
cat("New BIC at k=3:     ", round(new_bic_k3, 1), "\n")
cat("Difference:         ", round(new_bic_k3 - old_bic_k3, 1), "\n")

#==============================================================================
# EXTRACT k=3 MODEL DETAILS
#==============================================================================
cat("\n", strrep("=", 70), "\n")
cat("k=3 MODEL ANALYSIS (RECOMMENDED)\n")
cat(strrep("=", 70), "\n\n")

model_k3 <- models[["3"]]

# Get cluster assignments
clusters_k3 <- clusters(model_k3)
posteriors_k3 <- posterior(model_k3)

# Create cell-level assignments
cell_assignments <- df_analysis %>%
  mutate(
    Cluster = clusters_k3,
    Post_1 = posteriors_k3[,1],
    Post_2 = posteriors_k3[,2],
    Post_3 = posteriors_k3[,3],
    Max_Posterior = pmax(Post_1, Post_2, Post_3)
  ) %>%
  group_by(Cell, Rabbit, Control_Freq, DA_Category) %>%
  summarise(
    Assigned_Cluster = names(which.max(table(Cluster))),
    Post_1 = mean(Post_1),
    Post_2 = mean(Post_2),
    Post_3 = mean(Post_3),
    Max_Posterior = mean(Max_Posterior),
    .groups = 'drop'
  )

cat("Cluster distribution:\n")
print(table(cell_assignments$Assigned_Cluster))

cat("\nCluster by DA Category:\n")
print(table(cell_assignments$DA_Category, cell_assignments$Assigned_Cluster))

#==============================================================================
# IDENTIFY DA CLUSTER
#==============================================================================
da_cluster_table <- cell_assignments %>%
  filter(DA_Category %in% c("True_DA", "Functional_DA")) %>%
  count(Assigned_Cluster) %>%
  arrange(desc(n))

da_cluster <- da_cluster_table$Assigned_Cluster[1]
cat("\nDA cells primarily in Cluster", da_cluster, "\n")

#==============================================================================
# CLUSTER DIAGNOSTICS
#==============================================================================
cluster_diag <- cell_assignments %>%
  group_by(Assigned_Cluster) %>%
  summarise(
    n = n(),
    pct = round(100 * n() / nrow(cell_assignments), 1),
    Mean_Max_Posterior = round(mean(Max_Posterior), 3),
    Pct_Below_0.7 = round(100 * mean(Max_Posterior < 0.7), 1),
    n_True_DA = sum(DA_Category == "True_DA"),
    n_Func_DA = sum(DA_Category == "Functional_DA"),
    n_Classical = sum(DA_Category == "Classical"),
    .groups = 'drop'
  )

cat("\nCluster Diagnostics:\n")
print(cluster_diag)

write.csv(cluster_diag, "cluster_diagnostics_k3_UPDATED.csv", row.names = FALSE)

#==============================================================================
# CREATE POPULATION LABELS
#==============================================================================
cell_assignments <- cell_assignments %>%
  mutate(
    Population = case_when(
      Assigned_Cluster == da_cluster ~ "DA",
      TRUE ~ paste0("Classical_", Assigned_Cluster)
    )
  )

# Simplify Classical labels
classical_clusters <- sort(unique(cell_assignments$Assigned_Cluster[cell_assignments$Population != "DA"]))
for(i in seq_along(classical_clusters)) {
  cell_assignments$Population[cell_assignments$Assigned_Cluster == classical_clusters[i] &
                               cell_assignments$Population != "DA"] <- paste0("Classical_", i)
}

cat("\nFinal Population distribution:\n")
print(table(cell_assignments$Population))

#==============================================================================
# SAVE CELL ASSIGNMENTS
#==============================================================================
write.csv(cell_assignments, "FlexMix_k3_Cell_Assignments_UPDATED.csv", row.names = FALSE)
cat("\nSaved: FlexMix_k3_Cell_Assignments_UPDATED.csv\n")

#==============================================================================
# CREATE TRAJECTORY PLOT
#==============================================================================
trajectory_data <- df_analysis %>%
  left_join(cell_assignments %>% select(Cell, Assigned_Cluster, Population), by = "Cell") %>%
  group_by(Population, Dose) %>%
  summarise(
    Mean_Delta = mean(delta_freq, na.rm = TRUE),
    SE_Delta = sd(delta_freq, na.rm = TRUE) / sqrt(n()),
    n = n(),
    .groups = 'drop'
  )

p <- ggplot(trajectory_data, aes(x = Dose, y = Mean_Delta, color = Population, group = Population)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50") +
  geom_line(linewidth = 1.2) +
  geom_point(size = 3) +
  geom_errorbar(aes(ymin = Mean_Delta - SE_Delta, ymax = Mean_Delta + SE_Delta),
                width = 0.1, linewidth = 0.8) +
  labs(
    title = "FlexMix k=3: Mean Trajectories by Population",
    subtitle = paste0("N = ", length(kept_cells), " cells (", length(all_excluded), " excluded)"),
    x = "Carbachol Dose",
    y = "Change from Baseline (Hz)"
  ) +
  theme_bw() +
  theme(
    plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5, size = 10)
  )

ggsave("mean_trajectories_k3_UPDATED.png", p, width = 8, height = 6, dpi = 300)
cat("Saved: mean_trajectories_k3_UPDATED.png\n")

#==============================================================================
# SAVE EXCLUDED CELLS
#==============================================================================
excluded_df <- data.frame(
  Cell = all_excluded,
  Reason = sapply(all_excluded, function(x) {
    if(x %in% no_control) return("NO_CONTROL")
    if(x %in% no_treatment) return("NO_TREATMENT")
    if(x %in% permanently_dormant) return("PERMANENTLY_DORMANT")
    return("Unknown")
  })
)
write.csv(excluded_df, "excluded_cells_UPDATED.csv", row.names = FALSE)
cat("Saved: excluded_cells_UPDATED.csv\n")

#==============================================================================
# SUMMARY
#==============================================================================
cat("\n", strrep("=", 70), "\n")
cat("ANALYSIS SUMMARY\n")
cat(strrep("=", 70), "\n\n")

cat("EXCLUSIONS:\n")
cat("  - NO_CONTROL:", length(no_control), "\n")
cat("  - NO_TREATMENT:", length(no_treatment), "\n")
cat("  - PERMANENTLY_DORMANT:", length(permanently_dormant), "\n")
cat("  - TOTAL:", length(all_excluded), "\n")
cat("  - CELLS ANALYZED:", length(kept_cells), "\n\n")

cat("k=3 BIC COMPARISON:\n")
cat("  - Previous:", old_bic_k3, "\n")
cat("  - New:     ", round(new_bic_k3, 1), "\n\n")

cat("POPULATION DISTRIBUTION:\n")
print(table(cell_assignments$Population))

cat("\n", strrep("=", 70), "\n")
cat("ANALYSIS COMPLETE\n")
cat(strrep("=", 70), "\n")
