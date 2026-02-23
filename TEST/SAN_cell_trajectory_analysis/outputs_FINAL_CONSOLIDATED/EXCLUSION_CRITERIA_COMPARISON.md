# Exclusion Criteria Comparison: Jupyter vs R Analysis

## Summary of Differences

| Criterion | Your Jupyter Notebook | Colleague's R Code | Potential Discrepancy |
|-----------|----------------------|-------------------|----------------------|
| **Input File** | `UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx` | `ABSOLUTE CHANGE AND INITIAL RATE REARRANGED.xlsx` | **Different source files** |
| **No_Control** | Control column is `NaN` (missing) | Cell has no row where Dose == "Control" | Should be equivalent |
| **Perm. Dormant** | Control = 0 AND all treatment doses are 0 or NaN | `Initial Firing Rate` = 0 AND `max(Initial Firing Rate Average - Hz)` = 0 | **May differ** |

---

## Key Difference #1: Input Data Files

Your notebook uses:
```python
INPUT_FILE = 'UPDATED_calcium_analysis_long_format_CORRECTED (1).xlsx'
df = pd.read_excel(INPUT_FILE, usecols=[0, 1, 2, 3])
df.columns = ['Rabbit', 'Cell', 'Dose', 'Freq']
```

Colleague's R uses:
```r
df <- read_xlsx("...ABSOLUTE CHANGE AND INITIAL RATE REARRANGED.xlsx", sheet = "LongForm")
```

**If these files have different rows or cells, the counts will differ.**

---

## Key Difference #2: Permanently Dormant Definition

### Your Jupyter Approach:
```python
# Control = 0 AND never activates at any TREATMENT dose
def never_activates(row):
    for col in ['0.1 uM', '1 uM', '10 uM']:
        val = row.get(col, np.nan)
        if pd.notna(val) and val > 0:
            return False
    return True
```
- Checks the `Freq` (firing rate) column at each dose
- A cell is dormant if Control = 0 AND all treatment doses are 0 or NaN

### Colleague's R Approach:
```r
permanently_dormant <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0) %>%  # Start at 0 Hz at CONTROL
  group_by(`Cell Name`) %>%
  summarise(
    max_firing_all_doses = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE)
  ) %>%
  filter(max_firing_all_doses == 0)  # Never activates
```

**Potential Issue:** The R code uses `max()` with `na.rm = TRUE`. If a cell has ALL NaN values at treatment doses, `max()` returns `-Inf`, not 0. This cell would be EXCLUDED from the dormant list incorrectly.

### Example:
| Cell | Control | 0.1 uM | 1 uM | 10 uM | Your Result | R Result |
|------|---------|--------|------|-------|-------------|----------|
| A | 0 | NaN | NaN | NaN | Perm. Dormant | **NOT Dormant** (max = -Inf) |
| B | 0 | 0 | 0 | 0 | Perm. Dormant | Perm. Dormant |
| C | 0 | 0 | NaN | 0 | Perm. Dormant | Perm. Dormant |

---

## Key Difference #3: No_Control Definition

### Your Jupyter Approach:
```python
no_control = wide[wide['Control'].isna()].copy()
```
- Pivots to wide format first
- Checks if Control column is NaN after pivoting

### Colleague's R Approach:
```r
cells_with_control <- initial_firing_rate %>%
  filter(!is.na(`Initial Firing Rate`)) %>%
  pull(`Cell Name`)

no_control_cells <- df %>%
  distinct(`Cell Name`) %>%
  filter(!(`Cell Name` %in% cells_with_control))
```
- Extracts cells that have a row where Dose == "Control"
- Cells NOT in this list are No_Control

**These should be equivalent, but depends on how Control rows are represented in the data.**

---

## Verification Steps

To find the exact source of discrepancy, run this in R:

```r
# After loading the colleague's data
cat("NO_CONTROL cells:\n")
print(no_control_cells)

cat("\nPERMANENTLY_DORMANT cells:\n")
print(permanently_dormant)
```

Then compare cell-by-cell with your Jupyter lists:
- No_Control: 22 cells
- Perm. Dormant: 7 cells

---

## Most Likely Cause

**The `na.rm = TRUE` in `max()` combined with cells that have Control = 0 but ALL NaN at treatment doses.**

The R code would classify these as:
```
max_firing_all_doses = max(c(NA, NA, NA), na.rm = TRUE) = -Inf
```
And `-Inf == 0` is FALSE, so the cell would NOT be marked as permanently dormant.

### Fix for R Code:
```r
permanently_dormant <- df %>%
  left_join(initial_firing_rate, by = "Cell Name") %>%
  filter(`Initial Firing Rate` == 0) %>%
  group_by(`Cell Name`) %>%
  summarise(
    max_firing_all_doses = max(`Initial Firing Rate Average - Hz`, na.rm = TRUE),
    all_na = all(is.na(`Initial Firing Rate Average - Hz`)),
    .groups = 'drop'
  ) %>%
  filter(max_firing_all_doses == 0 | all_na)  # Include all-NA cells
```

---

## Your Jupyter Notebook Results (Correct)

| Category | Count | Status |
|----------|-------|--------|
| Total cells | 435 | Verified |
| No_Control | 22 | Verified |
| Permanently Dormant | 7 | Verified |
| True DA (Control=0, activates) | 17 | Verified |
| Total excluded | 29 | Verified |
| Cells for analysis | 406 | Verified |

All validation checks PASSED in your notebook.
