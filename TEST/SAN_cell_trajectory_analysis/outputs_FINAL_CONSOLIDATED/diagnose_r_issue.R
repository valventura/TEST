# Diagnose the column issue in R
library(readxl)
library(tidyverse)

# Read data
df <- read_xlsx("C:\\Users\\venturasubirav2\\claude\\TEST\\SAN_cell_trajectory_analysis\\outputs_FINAL_CONSOLIDATED\\ABSOLUTE CHANGE AND INITIAL RATE REARRANGED.xlsx", sheet = "LongForm")

cat("================================================================================\n")
cat("DIAGNOSING THE COLUMN ISSUE\n")
cat("================================================================================\n\n")

# Look at a known DA cell: 2024_10_24_5
# This cell has Control = 0 but DOES activate at treatment doses
da_cell <- df %>% filter(`Cell Name` == "2024_10_24_5")

cat("DA Cell Example: 2024_10_24_5\n")
cat("(This cell should have Control = 0 but activate at treatment doses)\n\n")
print(da_cell)

cat("\n--- Column Analysis ---\n")
cat("Initial Firing Rate Average - Hz values:\n")
print(da_cell$`Initial Firing Rate Average - Hz`)

cat("\nAbsolute Change from Control values:\n")
print(da_cell$`Absolute Change from Control`)

cat("\n================================================================================\n")
cat("PROBLEM IDENTIFIED\n")
cat("================================================================================\n\n")

cat("The 'Initial Firing Rate Average - Hz' column contains:\n")
cat("  - The Control firing rate (0 Hz) for the Control row\n")
cat("  - NA for all treatment dose rows\n\n")

cat("This means max(Initial Firing Rate Average - Hz) = 0 for DA cells,\n")
cat("causing them to be misclassified as Permanently Dormant.\n\n")

cat("================================================================================\n")
cat("SOLUTION\n")
cat("================================================================================\n\n")

cat("Option 1: Use a different source file that has actual firing rates per dose\n")
cat("          (like 'UPDATED_calcium_analysis_long_format_CORRECTED.xlsx')\n\n")

cat("Option 2: Calculate activation from 'Absolute Change from Control':\n")
cat("          - If Absolute Change > 0 at any treatment dose, cell activated\n")
cat("          - If all Absolute Change <= 0 or NA, cell is dormant\n\n")

# Demonstrate the fix using Absolute Change
cat("--- CORRECTED ANALYSIS using Absolute Change ---\n\n")

# Get cells with Control = 0 (using the existing initial_firing_rate approach)
initial_firing_rate <- df %>%
  filter(Dose == "Control") %>%
  transmute(
    `Cell Name`,
    `Initial Firing Rate` = `Initial Firing Rate Average - Hz`
  )

# Cells with Control = 0
ctrl_zero_cells <- initial_firing_rate %>%
  filter(`Initial Firing Rate` == 0) %>%
  pull(`Cell Name`)

# CORRECTED: Use Absolute Change to determine if cell activates
activation_check <- df %>%
  filter(`Cell Name` %in% ctrl_zero_cells) %>%
  filter(Dose != "Control") %>%  # Only look at treatment doses
  group_by(`Cell Name`) %>%
  summarise(
    max_abs_change = max(`Absolute Change from Control`, na.rm = TRUE),
    any_positive = any(`Absolute Change from Control` > 0, na.rm = TRUE),
    .groups = 'drop'
  )

# DA cells: Control = 0 AND Absolute Change > 0 at some dose
corrected_da <- activation_check %>%
  filter(any_positive) %>%
  pull(`Cell Name`)

# Permanently Dormant: Control = 0 AND never activates (no positive change)
corrected_dormant <- activation_check %>%
  filter(!any_positive) %>%
  pull(`Cell Name`)

cat("CORRECTED Results:\n")
cat("  DA Cells (Control=0, activates):", length(corrected_da), "\n")
cat("  Permanently Dormant:", length(corrected_dormant), "\n\n")

cat("DA Cells:\n")
for(cell in sort(corrected_da)) cat("  ", cell, "\n")

cat("\nPermanently Dormant:\n")
for(cell in sort(corrected_dormant)) cat("  ", cell, "\n")

# Compare with Jupyter
jupyter_da <- c(
  '2024_10_24_5', '2024_11_13_4', '2024_12_12_17_R', '2025_01_15_20',
  '2025_02_19_1', '2025_02_19_21', '2025_02_26_18', '2025_02_26_3',
  '2025_02_26_4', '2025_03_12_13', '2025_03_12_7', '2025_03_19_12',
  '2025_09_11_5', '2025_09_17_6', '2025_12_19_1', '2025_12_19_3', '2025_12_19_7'
)

jupyter_dormant <- c(
  '2024_10_24_23', '2024_10_31_22', '2024_11_20_6',
  '2024_12_12_17_L', '2025_05_28_10', '2025_12_19_5', '2025_12_18_4'
)

cat("\n================================================================================\n")
cat("CORRECTED COMPARISON WITH JUPYTER\n")
cat("================================================================================\n\n")

cat(sprintf("%-30s %10s %10s %10s\n", "Category", "Jupyter", "R Fixed", "Match?"))
cat("--------------------------------------------------------------------------------\n")
cat(sprintf("%-30s %10d %10d %10s\n", "DA Cells",
            length(jupyter_da), length(corrected_da),
            ifelse(length(jupyter_da) == length(corrected_da), "YES", "NO")))
cat(sprintf("%-30s %10d %10d %10s\n", "Permanently Dormant",
            length(jupyter_dormant), length(corrected_dormant),
            ifelse(length(jupyter_dormant) == length(corrected_dormant), "YES", "NO")))

# Cell-by-cell comparison
cat("\nDA Cells Match Check:\n")
da_match <- setequal(corrected_da, jupyter_da)
cat("  Perfect match:", ifelse(da_match, "YES", "NO"), "\n")
if(!da_match) {
  in_r <- setdiff(corrected_da, jupyter_da)
  in_jupyter <- setdiff(jupyter_da, corrected_da)
  if(length(in_r) > 0) cat("  In R but not Jupyter:", paste(in_r, collapse=", "), "\n")
  if(length(in_jupyter) > 0) cat("  In Jupyter but not R:", paste(in_jupyter, collapse=", "), "\n")
}

cat("\nPermanently Dormant Match Check:\n")
dormant_match <- setequal(corrected_dormant, jupyter_dormant)
cat("  Perfect match:", ifelse(dormant_match, "YES", "NO"), "\n")
if(!dormant_match) {
  in_r <- setdiff(corrected_dormant, jupyter_dormant)
  in_jupyter <- setdiff(jupyter_dormant, corrected_dormant)
  if(length(in_r) > 0) cat("  In R but not Jupyter:", paste(in_r, collapse=", "), "\n")
  if(length(in_jupyter) > 0) cat("  In Jupyter but not R:", paste(in_jupyter, collapse=", "), "\n")
}
