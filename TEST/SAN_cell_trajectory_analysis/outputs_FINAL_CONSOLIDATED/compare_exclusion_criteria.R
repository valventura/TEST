# Exclusion Criteria Comparison Script
# Runs the colleague's R logic on local data and compares with Jupyter results

library(readxl)
library(tidyverse)

cat("================================================================================\n")
cat("EXCLUSION CRITERIA COMPARISON: R vs Jupyter\n")
cat("================================================================================\n\n")

#==============================================================================
# READ DATA (using local path)
#==============================================================================
local_path <- "C:\\Users\\venturasubirav2\\claude\\TEST\\SAN_cell_trajectory_analysis\\outputs_FINAL_CONSOLIDATED\\ABSOLUTE CHANGE AND INITIAL RATE REARRANGED.xlsx"

cat("Reading data from:\n", local_path, "\n\n")

# Check available sheets
sheets <- excel_sheets(local_path)
cat("Available sheets:", paste(sheets, collapse = ", "), "\n\n")

df <- read_xlsx(local_path, sheet = "LongForm")

cat("Data dimensions:", nrow(df), "rows x", ncol(df), "columns\n")
cat("Column names:\n")
print(colnames(df))
cat("\n")

# Show first few rows
cat("First few rows:\n")
print(head(df))
cat("\n")

#==============================================================================
# COLLEAGUE'S EXCLUSION LOGIC (from ABSOLUTE CHANGE LINEAR ANALYSIS.R)
#==============================================================================

cat("================================================================================\n")
cat("COLLEAGUE'S R EXCLUSION LOGIC\n")
cat("================================================================================\n\n")

# Extract initial firing rate from Control rows
initial_firing_rate <- df %>%
  filter(Dose == "Control") %>%
  transmute(
    `Cell Name`,
    `Initial Firing Rate` = `Initial Firing Rate Average - Hz`,
    state = case_when(
      is.na(`Initial Firing Rate`) ~ NA_integer_,
      `Initial Firing Rate` == 0 ~ 1L,
      `Initial Firing Rate` > 0 ~ 0L
    )
  )

cat("Cells with Control measurement:", nrow(initial_firing_rate), "\n")
cat("Cells with Control = 0:", sum(initial_firing_rate$`Initial Firing Rate` == 0, na.rm = TRUE), "\n")
cat("Cells with Control > 0:", sum(initial_firing_rate$`Initial Firing Rate` > 0, na.rm = TRUE), "\n")
cat("Cells with Control = NA:", sum(is.na(initial_firing_rate$`Initial Firing Rate`)), "\n\n")

# Identify NO_CONTROL cells
cells_with_control <- initial_firing_rate %>%
  filter(!is.na(`Initial Firing Rate`)) %>%
  pull(`Cell Name`)

no_control_cells <- df %>%
  distinct(`Cell Name`) %>%
  filter(!(`Cell Name` %in% cells_with_control)) %>%
  pull(`Cell Name`)

cat("NO_CONTROL (R method):", length(no_control_cells), "cells\n")
if(length(no_control_cells) > 0) {
  cat("List:\n")
  for(cell in sort(no_control_cells)) {
    cat("  ", cell, "\n")
  }
}
cat("\n")

# Identify PERMANENTLY_DORMANT cells
permanently_dormant <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0) %>%
  group_by(`Cell Name`) %>%
  summarise(
    max_firing_all_doses = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE),
    n_doses = n(),
    n_na = sum(is.na(`Initial Firing Rate Average - Hz`)),
    .groups = 'drop'
  ) %>%
  filter(max_firing_all_doses == 0) %>%
  pull(`Cell Name`)

cat("PERMANENTLY_DORMANT (R method):", length(permanently_dormant), "cells\n")
if(length(permanently_dormant) > 0) {
  cat("List:\n")
  for(cell in sort(permanently_dormant)) {
    cat("  ", cell, "\n")
  }
}
cat("\n")

# Check for cells with Control = 0 that are NOT permanently dormant (these are DA cells)
da_cells <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0) %>%
  group_by(`Cell Name`) %>%
  summarise(
    max_firing_all_doses = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE),
    .groups = 'drop'
  ) %>%
  filter(max_firing_all_doses > 0) %>%
  pull(`Cell Name`)

cat("DA CELLS (Control=0, activates) (R method):", length(da_cells), "cells\n")
if(length(da_cells) > 0) {
  cat("List:\n")
  for(cell in sort(da_cells)) {
    cat("  ", cell, "\n")
  }
}
cat("\n")

#==============================================================================
# COMPARISON WITH JUPYTER RESULTS
#==============================================================================

cat("================================================================================\n")
cat("COMPARISON WITH JUPYTER NOTEBOOK RESULTS\n")
cat("================================================================================\n\n")

# Jupyter results (from the notebook)
jupyter_no_control <- c(
  '2024_10_24_15', '2024_10_24_9', '2024_10_31_16', '2024_10_31_24_B',
  '2024_10_31_27_B', '2024_12_12_11D', '2024_12_12_11U', '2024_12_12_8',
  '2025_01_15_3A', '2025_01_15_3B', '2025_01_29_17', '2025_02_14_4_A',
  '2025_02_14_4_B', '2025_02_14_7', '2025_02_19_17U', '2025_02_19_8',
  '2025_04_30_1', '2025_05_28_11', '2025_05_28_2', '2025_09_11_1_B',
  '2025_09_11_1_C', '2025_09_17_2'
)

jupyter_perm_dormant <- c(
  '2024_10_24_23', '2024_10_31_22', '2024_11_20_6',
  '2024_12_12_17_L', '2025_05_28_10', '2025_12_19_5', '2025_12_18_4'
)

jupyter_da <- c(
  '2024_10_24_5', '2024_11_13_4', '2024_12_12_17_R', '2025_01_15_20',
  '2025_02_19_1', '2025_02_19_21', '2025_02_26_18', '2025_02_26_3',
  '2025_02_26_4', '2025_03_12_13', '2025_03_12_7', '2025_03_19_12',
  '2025_09_11_5', '2025_09_17_6', '2025_12_19_1', '2025_12_19_3', '2025_12_19_7'
)

cat("SUMMARY TABLE:\n")
cat("--------------------------------------------------------------------------------\n")
cat(sprintf("%-30s %10s %10s %10s\n", "Category", "Jupyter", "R", "Match?"))
cat("--------------------------------------------------------------------------------\n")
cat(sprintf("%-30s %10d %10d %10s\n", "No_Control",
            length(jupyter_no_control), length(no_control_cells),
            ifelse(length(jupyter_no_control) == length(no_control_cells), "YES", "NO")))
cat(sprintf("%-30s %10d %10d %10s\n", "Permanently_Dormant",
            length(jupyter_perm_dormant), length(permanently_dormant),
            ifelse(length(jupyter_perm_dormant) == length(permanently_dormant), "YES", "NO")))
cat(sprintf("%-30s %10d %10d %10s\n", "DA Cells (Control=0, activates)",
            length(jupyter_da), length(da_cells),
            ifelse(length(jupyter_da) == length(da_cells), "YES", "NO")))
cat(sprintf("%-30s %10d %10d %10s\n", "Total Excluded",
            length(jupyter_no_control) + length(jupyter_perm_dormant),
            length(no_control_cells) + length(permanently_dormant),
            ifelse(length(jupyter_no_control) + length(jupyter_perm_dormant) ==
                   length(no_control_cells) + length(permanently_dormant), "YES", "NO")))
cat("--------------------------------------------------------------------------------\n\n")

# Detailed comparison - No_Control
cat("NO_CONTROL COMPARISON:\n")
r_no_control_set <- sort(no_control_cells)
jupyter_no_control_set <- sort(jupyter_no_control)

in_r_not_jupyter <- setdiff(r_no_control_set, jupyter_no_control_set)
in_jupyter_not_r <- setdiff(jupyter_no_control_set, r_no_control_set)

if(length(in_r_not_jupyter) == 0 && length(in_jupyter_not_r) == 0) {
  cat("  PERFECT MATCH - All cells identical\n")
} else {
  if(length(in_r_not_jupyter) > 0) {
    cat("  In R but NOT in Jupyter:\n")
    for(cell in in_r_not_jupyter) cat("    ", cell, "\n")
  }
  if(length(in_jupyter_not_r) > 0) {
    cat("  In Jupyter but NOT in R:\n")
    for(cell in in_jupyter_not_r) cat("    ", cell, "\n")
  }
}
cat("\n")

# Detailed comparison - Permanently Dormant
cat("PERMANENTLY_DORMANT COMPARISON:\n")
r_dormant_set <- sort(permanently_dormant)
jupyter_dormant_set <- sort(jupyter_perm_dormant)

in_r_not_jupyter <- setdiff(r_dormant_set, jupyter_dormant_set)
in_jupyter_not_r <- setdiff(jupyter_dormant_set, r_dormant_set)

if(length(in_r_not_jupyter) == 0 && length(in_jupyter_not_r) == 0) {
  cat("  PERFECT MATCH - All cells identical\n")
} else {
  if(length(in_r_not_jupyter) > 0) {
    cat("  In R but NOT in Jupyter:\n")
    for(cell in in_r_not_jupyter) cat("    ", cell, "\n")
  }
  if(length(in_jupyter_not_r) > 0) {
    cat("  In Jupyter but NOT in R:\n")
    for(cell in in_jupyter_not_r) cat("    ", cell, "\n")
  }
}
cat("\n")

# Detailed comparison - DA cells
cat("DA CELLS COMPARISON:\n")
r_da_set <- sort(da_cells)
jupyter_da_set <- sort(jupyter_da)

in_r_not_jupyter <- setdiff(r_da_set, jupyter_da_set)
in_jupyter_not_r <- setdiff(jupyter_da_set, r_da_set)

if(length(in_r_not_jupyter) == 0 && length(in_jupyter_not_r) == 0) {
  cat("  PERFECT MATCH - All cells identical\n")
} else {
  if(length(in_r_not_jupyter) > 0) {
    cat("  In R but NOT in Jupyter:\n")
    for(cell in in_r_not_jupyter) cat("    ", cell, "\n")
  }
  if(length(in_jupyter_not_r) > 0) {
    cat("  In Jupyter but NOT in R:\n")
    for(cell in in_jupyter_not_r) cat("    ", cell, "\n")
  }
}
cat("\n")

#==============================================================================
# CHECK FOR EDGE CASES
#==============================================================================

cat("================================================================================\n")
cat("EDGE CASE ANALYSIS\n")
cat("================================================================================\n\n")

# Check cells with Control = 0 and all NA treatment values
cells_ctrl_zero <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0)

edge_case_check <- cells_ctrl_zero %>%
  group_by(`Cell Name`) %>%
  summarise(
    n_doses = n(),
    n_na = sum(is.na(`Initial Firing Rate Average - Hz`)),
    all_na_or_zero = all(is.na(`Initial Firing Rate Average - Hz`) | `Initial Firing Rate Average - Hz` == 0),
    max_val = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE),
    .groups = 'drop'
  )

cat("Cells with Control = 0:\n")
print(edge_case_check)
cat("\n")

# Check if max() with na.rm=TRUE returns -Inf for all-NA
all_na_cells <- edge_case_check %>%
  filter(n_na == n_doses - 1)  # All doses except Control are NA

if(nrow(all_na_cells) > 0) {
  cat("Cells with Control = 0 and ALL treatment doses NA:\n")
  print(all_na_cells)
  cat("\nNote: max(NA, na.rm=TRUE) returns -Inf, so these may be misclassified\n")
}

cat("\n================================================================================\n")
cat("ANALYSIS COMPLETE\n")
cat("================================================================================\n")
