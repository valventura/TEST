library(readxl)
library(tidyverse)
library(broom)
library(mosaic)
library(lmerTest)
library(emmeans)
library(car)
library(flexmix)
library(multcomp)
library(ggplot2)
library(dplyr)
library(dunn.test)  # For Dunn's post-hoc test

#==============================================================================
# READ DATA
#==============================================================================
df <- read_xlsx("C:\\Users\\eisenberges\\Desktop\\MOST UPDATED CODE OUTPUT Feb 6'26!\\ABSOLUTE CHANGE AND INITIAL RATE REARRANGED.xlsx", sheet = "LongForm")

#==============================================================================
# EXTRACT INITIAL FIRING RATE (Control) FOR EACH CELL + DEFINE STATE
#==============================================================================
initial_firing_rate <- df %>%
  filter(Dose == "Control") %>%
  transmute(
    `Cell Name`,
    `Initial Firing Rate` = `Initial Firing Rate Average - Hz`,
    
    # state definition (based ONLY on CONTROL):
    # 1 = silent at control (0 Hz) - DORMANT
    # 0 = active at control (> 0 Hz) - ACTIVE
    state = case_when(
      is.na(`Initial Firing Rate`) ~ NA_integer_,
      `Initial Firing Rate` == 0 ~ 1L,
      `Initial Firing Rate` > 0 ~ 0L
    )
  )

cat("\n--- Initial Firing Rate Extraction ---\n")
cat("Total cells extracted:", nrow(initial_firing_rate), "\n")
cat("Any missing values?", sum(is.na(initial_firing_rate$`Initial Firing Rate`)), "\n")
print(head(initial_firing_rate))

#==============================================================================
# EXCLUSION CRITERIA
#==============================================================================
cat("\n================================================================================\n")
cat("EXCLUSION CRITERIA\n")
cat("================================================================================\n")
cat("1. NO_CONTROL\n")
cat("   Reason: Missing baseline (Control) measurement\n")
cat("   Impact: Cannot calculate delta_freq (change from baseline)\n")
cat("2. PERMANENTLY_DORMANT\n")
cat("   Reason: Control = 0 Hz AND never activates at any dose\n")
cat("   Impact: No trajectory information (always silent)\n")
cat("================================================================================\n\n")

# Identify cells with NO_CONTROL
cells_with_control <- initial_firing_rate %>%
  filter(!is.na(`Initial Firing Rate`)) %>%
  pull(`Cell Name`)

no_control_cells <- df %>%
  distinct(`Cell Name`) %>%
  filter(!(`Cell Name` %in% cells_with_control)) %>%
  pull(`Cell Name`)

cat("NO_CONTROL: ", length(no_control_cells), "cells excluded\n")
if(length(no_control_cells) > 0) {
  cat("  Examples:", head(no_control_cells, 5), "\n")
}

# Identify PERMANENTLY_DORMANT cells
# These have Control = 0 Hz AND never activate at any dose
permanently_dormant <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0) %>%  # Start at 0 Hz
  group_by(`Cell Name`) %>%
  summarise(
    max_firing_all_doses = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE),
    .groups = 'drop'
  ) %>%
  filter(max_firing_all_doses == 0) %>%  # Never activates
  pull(`Cell Name`)

cat("PERMANENTLY_DORMANT: ", length(permanently_dormant), "cells excluded\n")
if(length(permanently_dormant) > 0) {
  cat("  Examples:", head(permanently_dormant, 5), "\n")
}

# Cells to EXCLUDE
excluded_cells <- unique(c(no_control_cells, permanently_dormant))
cat("\nTOTAL EXCLUDED: ", length(excluded_cells), "cells\n")

# Cells to KEEP
kept_cells <- setdiff(unique(df$`Cell Name`), excluded_cells)
cat("TOTAL KEPT: ", length(kept_cells), "cells\n\n")

# MERGE INITIAL FIRING RATE BACK TO ALL ROWS AND FILTER
df <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Cell Name` %in% kept_cells)  # Apply exclusions

cat("\n--- State Assignment Verification (After Exclusions) ---\n")

# Check state distribution
cat("\nState counts across ALL doses:\n")
print(table(df$state, useNA = "ifany"))

# Verify state is based on Control firing rate
state_check <- df %>%
  filter(Dose == "Control") %>%
  group_by(state) %>%
  summarise(
    n_cells = n(),
    mean_firing = mean(`Initial Firing Rate`, na.rm = TRUE),
    min_firing = min(`Initial Firing Rate`, na.rm = TRUE),
    max_firing = max(`Initial Firing Rate`, na.rm = TRUE),
    .groups = 'drop'
  )
print(state_check)

#==============================================================================
# PREPARE DATA
#==============================================================================

# Relevel Dose
df <- df %>% 
  arrange(`Rabbit Number`, `Cell Name`) %>% 
  mutate(Dose = fct_relevel(Dose, "Control", "0.1 uM", "1 uM", "10 uM"))

# Filter for analysis - KEEP ALL DOSES INCLUDING CONTROL
temp <- df %>% filter(!is.na(`Absolute Change from Control`))

# Plot
ggplot(temp) + 
  aes(x = Dose, y = `Absolute Change from Control`) + 
  geom_point(alpha = 0.5) +
  geom_line(aes(group = interaction(`Rabbit Number`, `Cell Name`)), alpha = 0.3) + 
  geom_hline(yintercept = 0, linetype = "dashed", color = "red", linewidth = 1) +
  labs(
    title = "Individual Cell Trajectories: Change from Baseline",
    x = "Carbachol Concentration",
    y = "Absolute Change from Control (Hz)"
  ) +
  theme_bw()

# Check Initial Firing Rate
summary(temp$`Initial Firing Rate`)
cat("Number of cells with missing Initial Firing Rate:", sum(is.na(temp$`Initial Firing Rate`)), "\n")

# Check total structure
dim(temp)
head(temp)

#==============================================================================
# FILTER TO CELLS WITH SUFFICIENT DATA (≥2 OBSERVATIONS INCLUDING CONTROL)
#==============================================================================

cat("\n--- Filtering to Cells with Sufficient Data ---\n")

# Count total observations per cell (including Control)
obs_per_cell <- temp %>%
  group_by(`Cell Name`) %>%
  summarise(
    n_total_obs = n(),
    n_non_control = sum(Dose != "Control"),
    doses_measured = paste(unique(Dose), collapse = ", "),
    .groups = 'drop'
  )

cat("Total cells before filtering:", nrow(obs_per_cell), "\n")
cat("\nObservations per cell distribution:\n")
print(table(obs_per_cell$n_total_obs))

# Filter: Keep cells with at least 2 total observations (including Control)
cells_sufficient <- obs_per_cell %>%
  filter(n_total_obs >= 2) %>%
  pull(`Cell Name`)

cat("\nCells with ≥2 observations (including Control):", length(cells_sufficient), "\n")
cat("Cells excluded (<2 obs):", nrow(obs_per_cell) - length(cells_sufficient), "\n")
cat("Retention rate:", round(100 * length(cells_sufficient) / nrow(obs_per_cell), 1), "%\n")

# Apply filter
temp_filtered <- temp %>%
  filter(`Cell Name` %in% cells_sufficient)

cat("\nFiltered dataset (with Control still included):\n")
cat("  Total observations:", nrow(temp_filtered), "\n")
cat("  Unique cells:", n_distinct(temp_filtered$`Cell Name`), "\n")
cat("  Observations per cell:\n")
print(table(temp_filtered %>% 
              group_by(`Cell Name`) %>% 
              summarise(n = n()) %>% 
              pull(n)))

#==============================================================================
# FIT MODEL ON FILTERED DATA (AFTER REMOVING CONTROL)
#==============================================================================

# Sets Random Seed to arbitrary 100 to ensure reproducible results 
set.seed(100)

temp_clean <- temp_filtered %>% 
  filter(Dose != "Control") %>%                        # NOW remove Control
  filter(!is.na(state)) %>%                            # Remove missing state
  filter(!is.na(`Absolute Change from Control`)) %>%  # Remove missing response
  mutate(
    Dose = factor(Dose, levels = c("0.1 uM", "1 uM", "10 uM")),
    state = factor(state, levels = c(0, 1), labels = c("Active", "Silent"))
  )

cat("\n--- Data for Modeling (Control removed) ---\n")
cat("Total observations:", nrow(temp_clean), "\n")
cat("Unique cells:", n_distinct(temp_clean$`Cell Name`), "\n")
cat("Observations per cell after Control removal:\n")
print(table(temp_clean %>% 
              group_by(`Cell Name`) %>% 
              summarise(n = n()) %>% 
              pull(n)))

# FIT THE MODEL
linear_model <- stepFlexmix(
  `Absolute Change from Control` ~ Dose | `Cell Name`,
  data = temp_clean, k = 1:40, nrep = 20,
  model = FLXMRglm()
)

plot(AIC(linear_model), type = 'b', main = "AIC Vs. Number of Clusters")
plot(BIC(linear_model), type = 'b', main = "BIC Vs. Number of Clusters")
plot(ICL(linear_model), type = 'b', main = "ICL Vs. Number of Clusters")

# Generate Table of AIC and BIC Values
print(linear_model)
linear_model

# Select k based on BIC
k_requested <- which.min(BIC(linear_model))
cat("\nOptimal k based on BIC:", k_requested, "\n")
cat("BIC value:", min(BIC(linear_model)), "\n")
linear_model

k_requested <- 5  # Override if needed
# Get final model
final_model <- getModel(linear_model, which = k_requested)
final_model
parameters(final_model)

# CRITICAL: Verify actual k from posteriors
post_probs_obs <- posterior(final_model)
actual_k <- ncol(post_probs_obs)

cat("\nConvergence check:\n")
cat("  Requested k:", k_requested, "\n")
cat("  Actual k (from posteriors):", actual_k, "\n")

if(actual_k < k_requested) {
  cat("  ⚠️ Model converged to fewer populations than requested\n")
}

# Use actual k for all downstream analysis
k_best <- actual_k

cat("\n--- Model Parameters for k =", k_best, "---\n")
parameters(final_model)
summary(final_model)

#==============================================================================
# FITTED TRAJECTORIES
#==============================================================================

# Get fitted values from the model
fitted_values <- fitted(final_model)

cat("\n--- Fitted Values Structure ---\n")
cat("Class:", class(fitted_values), "\n")
cat("Dimensions:", dim(fitted_values), "\n")

# Convert to dataframe with component labels
fitted_df <- as.data.frame(fitted_values)
colnames(fitted_df) <- paste0("Component_", 1:k_best)

# Cell assignments per population by initial state
cell_assignments <- temp_clean %>%
  mutate(cluster = clusters(final_model)) %>%
  distinct(`Cell Name`, state, cluster) %>%
  count(cluster, state)

cat("\n--- Cells per Population by Initial State ---\n")
print(cell_assignments)

# Total per population
pop_totals <- cell_assignments %>%
  group_by(cluster) %>%
  summarise(total_cells = sum(n))
print(pop_totals)

# Combine with original data
plotting_df <- cbind(temp_clean, fitted_df)

# Create trajectory summary - GROUPED BY COMPONENT AND DOSE ONLY (NO STATE)
trajectory_summary <- plotting_df %>%
  tidyr::pivot_longer(
    cols = starts_with("Component_"),
    names_to = "pop",
    values_to = "fitted"
  ) %>%
  dplyr::mutate(pop = gsub("Component_", "Pop ", pop)) %>%
  dplyr::group_by(pop, Dose) %>%
  dplyr::summarise(
    fitted = mean(fitted),
    .groups = 'drop'
  ) %>%
  arrange(pop, Dose)

# Define colors for populations
pop_colors <- scales::hue_pal()(k_best)
names(pop_colors) <- paste0("Pop ", 1:k_best)

# PLOT 1: Average fitted trajectories
p1 <- ggplot(trajectory_summary) + 
  aes(y = fitted, x = Dose, color = pop, group = pop) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.8) +
  geom_line(linewidth = 1.2) + 
  geom_point(size = 3) +
  ggtitle("Discovered Cell Populations: Carbachol Response Trajectories") + 
  xlab("Carbachol Dose") + 
  ylab("Average Change from Control (Hz)") + 
  scale_color_manual(values = pop_colors) +
  theme_bw() + 
  theme(
    plot.title = element_text(hjust = 0.5, size = 14, face = "bold"), 
    legend.position = "right",
    legend.title = element_blank(), 
    legend.key.size = unit(0.8, "cm"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 11),
    axis.text.y = element_text(size = 11),
    axis.title = element_text(size = 12, face = "bold")
  )

print(p1)

# PLOT 2: Actual model fit - individual cells with fitted lines
plotting_df_with_pop <- plotting_df %>%
  mutate(
    assigned_pop = clusters(final_model),
    Population = paste0("Pop ", assigned_pop)
  )

fitted_lines <- trajectory_summary %>%
  rename(Population = pop)

p2 <- ggplot() +
  geom_line(data = plotting_df_with_pop,
            aes(x = Dose, y = `Absolute Change from Control`, 
                group = `Cell Name`, color = Population),
            alpha = 0.3, linewidth = 0.5) +
  geom_point(data = plotting_df_with_pop,
             aes(x = Dose, y = `Absolute Change from Control`, 
                 color = Population),
             alpha = 0.4, size = 1.5) +
  geom_line(data = fitted_lines,
            aes(x = Dose, y = fitted, color = Population, group = Population),
            linewidth = 2, alpha = 1) +
  geom_point(data = fitted_lines,
             aes(x = Dose, y = fitted, color = Population),
             size = 4, shape = 18) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.8) +
  scale_color_manual(values = pop_colors) +
  labs(
    title = "Model Fit: Individual Cells and Population Trajectories",
    subtitle = "Thin lines = individual cells, Bold lines = fitted population means",
    x = "Carbachol Dose",
    y = "Absolute Change from Control (Hz)"
  ) +
  theme_bw() +
  theme(
    plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5, size = 10, face = "italic"),
    legend.position = "right",
    legend.title = element_blank(),
    legend.key.size = unit(0.8, "cm"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 11),
    axis.text.y = element_text(size = 11),
    axis.title = element_text(size = 12, face = "bold")
  )

print(p2)

#==============================================================================
# ASSIGN CELLS TO POPULATIONS BASED ON MAXIMUM POSTERIOR PROBABILITY
#==============================================================================

cat("\n=======================================================================\n")
cat("CELL ASSIGNMENTS BASED ON MAXIMUM POSTERIOR PROBABILITY\n")
cat("=======================================================================\n")

# Get posterior probabilities at the cell level
cell_posteriors <- temp_clean %>%
  mutate(
    cell_id = `Cell Name`,
    cluster = clusters(final_model)
  ) %>%
  bind_cols(as.data.frame(posterior(final_model))) %>%
  group_by(cell_id) %>%
  slice(1) %>%
  ungroup()

# Extract posterior probability columns
posterior_cols <- paste0("V", 1:k_best)

# Create a matrix of just the posterior probabilities
posterior_matrix <- as.matrix(cell_posteriors[, posterior_cols])

# For each cell, find the population with max posterior
cell_assignments_final <- cell_posteriors %>%
  dplyr::select(cell_id, state, all_of(posterior_cols)) %>%
  mutate(
    assigned_population = apply(posterior_matrix, 1, which.max),
    max_posterior = apply(posterior_matrix, 1, max)
  )

# Print assignments for each population
cat("\n--- CELL ASSIGNMENTS BY POPULATION ---\n\n")

for(pop in 1:k_best) {
  cells_in_pop <- cell_assignments_final %>%
    filter(assigned_population == pop) %>%
    arrange(desc(max_posterior))
  
  cat("POPULATION", pop, ":\n")
  cat("Total cells:", nrow(cells_in_pop), "\n")
  cat("\nCell Name | Posterior Probability\n")
  cat("----------|----------------------\n")
  
  for(i in 1:nrow(cells_in_pop)) {
    cat(sprintf("%-30s | %.4f\n", 
                cells_in_pop$cell_id[i], 
                cells_in_pop$max_posterior[i]))
  }
  cat("\n")
}

#==============================================================================
# CHECK FOR LOW-CONFIDENCE ASSIGNMENTS
#==============================================================================

cat("\n=======================================================================\n")
cat("CHECKING FOR LOW-CONFIDENCE ASSIGNMENTS\n")
cat("=======================================================================\n\n")

low_confidence_cells <- cell_assignments_final %>%
  filter(max_posterior <= 0.5)

if (nrow(low_confidence_cells) > 0) {
  cat("⚠️ WARNING:", nrow(low_confidence_cells), "cell(s) have a low-confidence assignment (Max Posterior <= 0.5).\n")
  cat("   This means the model was uncertain about which population these cells belong to.\n\n")
  cat("   Details of low-confidence cells:\n")
  print(low_confidence_cells %>% dplyr::select(cell_id, assigned_population, max_posterior))
  cat("\n")
} else {
  cat("✓ All cells were assigned to their respective populations with a posterior probability > 0.5.\n\n")
}

#==============================================================================
# STATISTICAL TESTS: KRUSKAL-WALLIS + DUNN'S TEST ON ABSOLUTE CHANGE
# (ALL POPULATIONS, ALL CELLS)
#==============================================================================

cat("\n=======================================================================\n")
cat("STATISTICAL TESTS: ABSOLUTE CHANGE (ALL POPULATIONS)\n")
cat("=======================================================================\n")
cat("Testing if FlexMix identified statistically different populations\n")
cat("using Absolute Change from Control\n\n")

# Prepare data with population assignments
abs_test_data <- temp_clean %>%
  mutate(
    assigned_pop = factor(clusters(final_model)),
    Population = paste0("Pop ", assigned_pop)
  )

cat("Data for testing:\n")
cat("  Total observations:", nrow(abs_test_data), "\n")
cat("  Unique cells:", n_distinct(abs_test_data$`Cell Name`), "\n")
cat("  Populations:", k_best, "\n\n")

# Test at each dose level
for(dose_level in c("0.1 uM", "1 uM", "10 uM")) {
  cat("\n=======================================================================\n")
  cat("DOSE:", dose_level, "\n")
  cat("=======================================================================\n")
  
  dose_data <- abs_test_data %>%
    filter(Dose == dose_level)
  
  cat("Observations:", nrow(dose_data), "\n")
  cat("Cells per population:\n")
  print(table(dose_data$assigned_pop))
  
  # Descriptive statistics
  desc_stats <- dose_data %>%
    group_by(Population) %>%
    summarise(
      n = n(),
      mean = mean(`Absolute Change from Control`, na.rm = TRUE),
      sd = sd(`Absolute Change from Control`, na.rm = TRUE),
      median = median(`Absolute Change from Control`, na.rm = TRUE),
      q25 = quantile(`Absolute Change from Control`, 0.25, na.rm = TRUE),
      q75 = quantile(`Absolute Change from Control`, 0.75, na.rm = TRUE),
      .groups = 'drop'
    )
  
  cat("\nDescriptive Statistics:\n")
  print(desc_stats)
  
  # Kruskal-Wallis test
  cat("\nKruskal-Wallis Test:\n")
  kw_result <- kruskal.test(`Absolute Change from Control` ~ assigned_pop, data = dose_data)
  print(kw_result)
  
  # Dunn's post-hoc test if Kruskal-Wallis is significant
  if(kw_result$p.value < 0.05) {
    cat("\n✓ Kruskal-Wallis test is significant (p < 0.05)\n")
    cat("Performing Dunn's post-hoc test with Bonferroni correction...\n\n")
    
    dunn_result <- dunn.test(
      x = dose_data$`Absolute Change from Control`,
      g = dose_data$assigned_pop,
      method = "bonferroni",
      kw = FALSE,  # We already did KW test above
      label = TRUE,
      wrap = FALSE,
      table = FALSE
    )
    
    cat("\nDunn's Post-Hoc Test Results (Bonferroni corrected):\n")
    # dunn.test prints its own output
    
  } else {
    cat("\n✗ Kruskal-Wallis test is not significant (p >= 0.05)\n")
    cat("Skipping Dunn's post-hoc test.\n")
  }
  
  cat("\n")
}

# Overall summary across all doses
cat("\n=======================================================================\n")
cat("SUMMARY: ABSOLUTE CHANGE ACROSS ALL DOSES\n")
cat("=======================================================================\n\n")

summary_abs <- abs_test_data %>%
  group_by(Population, Dose) %>%
  summarise(
    n_obs = n(),
    n_cells = n_distinct(`Cell Name`),
    mean = mean(`Absolute Change from Control`, na.rm = TRUE),
    sd = sd(`Absolute Change from Control`, na.rm = TRUE),
    median = median(`Absolute Change from Control`, na.rm = TRUE),
    .groups = 'drop'
  )

print(summary_abs)

#==============================================================================
# LOAD % CHANGE DATA
#==============================================================================

cat("\n=======================================================================\n")
cat("LOADING % CHANGE DATA\n")
cat("=======================================================================\n")

# Identify cells that are ACTIVE at baseline
active_cells <- cell_assignments_final %>%
  filter(state == "Active") %>%
  pull(cell_id)

cat("Number of active cells at baseline:", length(active_cells), "\n")
cat("Number of dormant cells at baseline:", 
    sum(cell_assignments_final$state == "Silent"), 
    "(excluded from % Change analysis)\n")

# Read the % Change data
pct_change_data_raw <- read_xlsx(
  "C:\\Users\\eisenberges\\Desktop\\MOST UPDATED CODE OUTPUT Feb 6'26!\\% Changes LONG FOMAT.xlsx",
  sheet = "LongForm"
)

cat("\n% Change data loaded.\n")
cat("Original dimensions:", nrow(pct_change_data_raw), "rows x", ncol(pct_change_data_raw), "columns\n")

# Force column names
if(ncol(pct_change_data_raw) >= 4) {
  pct_change_data <- data.frame(
    Rabbit_Number = pct_change_data_raw[[1]],
    Cell_Name = pct_change_data_raw[[2]],
    Dose = pct_change_data_raw[[3]],
    Pct_Change_from_Control = pct_change_data_raw[[4]],
    stringsAsFactors = FALSE
  )
} else {
  stop("Expected at least 4 columns but found ", ncol(pct_change_data_raw))
}

cat("Cleaned column names:", paste(colnames(pct_change_data), collapse = ", "), "\n")

# Filter for ACTIVE cells only
pct_active <- pct_change_data %>%
  filter(Cell_Name %in% active_cells)

cat("% Change observations for ACTIVE cells:", nrow(pct_active), "\n")

if(nrow(pct_active) == 0) {
  stop("⚠️ ERROR: No matching cells found in % Change data!")
}

# Add population assignment
pct_active_with_pop <- pct_active %>%
  left_join(
    cell_assignments_final %>% 
      dplyr::select(cell_id, assigned_population, state) %>%
      rename(Cell_Name = cell_id),
    by = "Cell_Name"
  ) %>%
  filter(!is.na(assigned_population)) %>%
  mutate(
    Population = paste0("Pop ", assigned_population),
    assigned_pop = factor(assigned_population),
    Dose = factor(Dose, levels = c("Control", "0.1 uM", "1 uM", "10 uM"))
  )

cat("% Change observations matched to populations:", nrow(pct_active_with_pop), "\n\n")

#==============================================================================
# PLOT % CHANGE TRAJECTORIES
#==============================================================================

cat("--- Creating % Change trajectory plot ---\n")

p3 <- ggplot(pct_active_with_pop) +
  aes(x = Dose, y = Pct_Change_from_Control, 
      group = Cell_Name, color = Population) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "gray50", linewidth = 0.8) +
  geom_line(alpha = 0.6, linewidth = 0.7) +
  geom_point(alpha = 0.5, size = 1.5) +
  scale_color_manual(values = pop_colors) +
  labs(
    title = "% Change from Control: Active Cells at Baseline by Population",
    subtitle = "Trajectories colored by population assignment from Absolute Change model",
    x = "Carbachol Dose",
    y = "% Change from Control"
  ) +
  theme_bw() +
  theme(
    plot.title = element_text(hjust = 0.5, size = 14, face = "bold"),
    plot.subtitle = element_text(hjust = 0.5, size = 10, face = "italic"),
    legend.position = "right",
    legend.title = element_text(size = 11, face = "bold"),
    axis.text.x = element_text(angle = 45, hjust = 1, size = 11),
    axis.text.y = element_text(size = 11),
    axis.title = element_text(size = 12, face = "bold")
  )

print(p3)

#==============================================================================
# STATISTICAL TESTS: KRUSKAL-WALLIS + DUNN'S TEST ON % CHANGE
# (ACTIVE CELLS ONLY)
#==============================================================================

cat("\n=======================================================================\n")
cat("STATISTICAL TESTS: % CHANGE (ACTIVE CELLS AT BASELINE)\n")
cat("=======================================================================\n")
cat("Testing if populations differ in % Change responses\n")
cat("(Only cells that were active at baseline)\n\n")

# Prepare data for testing (exclude Control)
pct_test_data <- pct_active_with_pop %>%
  filter(Dose != "Control")

cat("Data for testing:\n")
cat("  Total observations:", nrow(pct_test_data), "\n")
cat("  Unique cells:", n_distinct(pct_test_data$Cell_Name), "\n")
cat("  Populations:", k_best, "\n\n")

# Test at each dose level
for(dose_level in c("0.1 uM", "1 uM", "10 uM")) {
  cat("\n=======================================================================\n")
  cat("DOSE:", dose_level, "\n")
  cat("=======================================================================\n")
  
  dose_data <- pct_test_data %>%
    filter(Dose == dose_level)
  
  cat("Observations:", nrow(dose_data), "\n")
  cat("Cells per population:\n")
  print(table(dose_data$assigned_pop))
  
  # Descriptive statistics
  desc_stats <- dose_data %>%
    group_by(Population) %>%
    summarise(
      n = n(),
      mean = mean(Pct_Change_from_Control, na.rm = TRUE),
      sd = sd(Pct_Change_from_Control, na.rm = TRUE),
      median = median(Pct_Change_from_Control, na.rm = TRUE),
      q25 = quantile(Pct_Change_from_Control, 0.25, na.rm = TRUE),
      q75 = quantile(Pct_Change_from_Control, 0.75, na.rm = TRUE),
      .groups = 'drop'
    )
  
  cat("\nDescriptive Statistics:\n")
  print(desc_stats)
  
  # Kruskal-Wallis test
  cat("\nKruskal-Wallis Test:\n")
  kw_result <- kruskal.test(Pct_Change_from_Control ~ assigned_pop, data = dose_data)
  print(kw_result)
  
  # Dunn's post-hoc test if Kruskal-Wallis is significant
  if(kw_result$p.value < 0.05) {
    cat("\n✓ Kruskal-Wallis test is significant (p < 0.05)\n")
    cat("Performing Dunn's post-hoc test with Bonferroni correction...\n\n")
    
    dunn_result <- dunn.test(
      x = dose_data$Pct_Change_from_Control,
      g = dose_data$assigned_pop,
      method = "bonferroni",
      kw = FALSE,  # We already did KW test above
      label = TRUE,
      wrap = FALSE,
      table = FALSE
    )
    
    cat("\nDunn's Post-Hoc Test Results (Bonferroni corrected):\n")
    # dunn.test prints its own output
    
  } else {
    cat("\n✗ Kruskal-Wallis test is not significant (p >= 0.05)\n")
    cat("Skipping Dunn's post-hoc test.\n")
  }
  
  cat("\n")
}

# Overall summary
cat("\n=======================================================================\n")
cat("SUMMARY: % CHANGE ACROSS ALL DOSES (ACTIVE CELLS)\n")
cat("=======================================================================\n\n")

summary_pct <- pct_test_data %>%
  group_by(Population, Dose) %>%
  summarise(
    n_obs = n(),
    n_cells = n_distinct(Cell_Name),
    mean = mean(Pct_Change_from_Control, na.rm = TRUE),
    sd = sd(Pct_Change_from_Control, na.rm = TRUE),
    median = median(Pct_Change_from_Control, na.rm = TRUE),
    .groups = 'drop'
  )

print(summary_pct)

#==============================================================================
# EXPORT POSTERIOR PROBABILITIES
#==============================================================================

cat("\n=======================================================================\n")
cat("EXPORTING POSTERIOR PROBABILITIES\n")
cat("=======================================================================\n\n")

# Get posteriors - one row per OBSERVATION
post_probs_obs <- posterior(final_model)
cat("Observation-level posteriors:", nrow(post_probs_obs), "rows x", ncol(post_probs_obs), "populations\n")

# Create data frame with posteriors + cell identifiers
temp_with_post <- data.frame(
  Rabbit_Number = temp_clean$`Rabbit Number`,
  Cell_Name = temp_clean$`Cell Name`,
  State = temp_clean$state,
  Dose = temp_clean$Dose,
  post_probs_obs
)

# Get ONE row per cell
posterior_df <- temp_with_post %>%
  group_by(Rabbit_Number, Cell_Name) %>%
  slice(1) %>%
  ungroup()

# Rename the population columns
old_names <- names(posterior_df)
pop_cols <- old_names[5:(4 + k_best)]
new_names <- old_names
new_names[5:(4 + k_best)] <- paste0("Population_", 1:k_best)
names(posterior_df) <- new_names

# Add assignment and max posterior
post_matrix <- as.matrix(posterior_df[, paste0("Population_", 1:k_best)])
posterior_df$Assigned_Population <- apply(post_matrix, 1, which.max)
posterior_df$Max_Posterior <- apply(post_matrix, 1, max)

# Verification
row_sums <- rowSums(post_matrix)
cat("\nVerification - Row sums (should all be ~1.0):\n")
print(summary(row_sums))

cat("\n--- Final Dataset ---\n")
cat("Number of unique cells:", nrow(posterior_df), "\n")
cat("Number of populations (k):", k_best, "\n")

# Show distribution of assignments
cat("\n--- Assignment Distribution ---\n")
print(table(posterior_df$Assigned_Population))

# Show breakdown by state
cat("\n--- Assignment by Initial State ---\n")
print(table(State = posterior_df$State, Assigned_Pop = posterior_df$Assigned_Population))

# Save to CSV
output_file <- paste0("posterior_probabilities_k", k_best, ".csv")
write.csv(posterior_df, output_file, row.names = FALSE)
cat("\n✓ Saved to:", output_file, "\n")

# Summary version
summary_by_assignment <- posterior_df %>%
  group_by(Assigned_Population, State) %>%
  summarise(
    n_cells = n(),
    avg_max_posterior = mean(Max_Posterior),
    min_max_posterior = min(Max_Posterior),
    median_max_posterior = median(Max_Posterior),
    .groups = 'drop'
  )

write.csv(summary_by_assignment, 
          paste0("posterior_summary_k", k_best, ".csv"), 
          row.names = FALSE)

cat("\n\n=======================================================================\n")
cat("ANALYSIS COMPLETE!\n")
cat("=======================================================================\n")