================================================================================
EXCLUDED CELLS README - UPDATED ANALYSIS
================================================================================

ANALYSIS DATE: 2026-02-23
FlexMix Settings: seed=100, nrep=50, k=3

================================================================================
EXCLUSION CRITERIA
================================================================================

1. NO_CONTROL (24 cells)
   - Reason: Missing baseline (Control) measurement
   - Impact: Cannot calculate delta_freq (change from baseline)

2. NO_TREATMENT (5 cells) - NEW CRITERION
   - Reason: Has Control but ALL treatment doses (0.1, 1, 10 uM) are NA
   - Impact: No trajectory data to analyze; cannot determine cell behavior
   - These cells were previously being included but contributed no data

3. PERMANENTLY_DORMANT (6 cells)
   - Reason: Control = 0 Hz AND never activates at any treatment dose
   - Impact: No trajectory information (always silent)

================================================================================
TOTAL EXCLUSIONS: 35 cells
CELLS ANALYZED: 402 cells
================================================================================

================================================================================
NO_CONTROL CELLS (24)
================================================================================
2024_10_24_15
2024_10_24_9
2024_10_31_16
2024_10_31_24_A
2024_10_31_24_B
2024_10_31_27_B
2024_12_12_11D
2024_12_12_11U
2024_12_12_8
2025_01_15_3A
2025_01_15_3B
2025_01_29_17
2025_02_14_4_A
2025_02_14_4_B
2025_02_14_7
2025_02_19_17U
2025_02_19_8
2025_04_30_1
2025_05_28_11
2025_05_28_2
2025_09_11_1_A
2025_09_11_1_B
2025_09_11_1_C
2025_09_17_2

================================================================================
NO_TREATMENT CELLS (5) - NEW
================================================================================
Cell                    Control (Hz)    Issue
---------------------------------------------------------------------------
2024_12_12_17_L         0.000           Control=0, all treatment NA
2024_12_18_11D          1.143           Control>0, all treatment NA
2025_04_02_4            2.189           Control>0, all treatment NA
2025_11_19_9            1.443           Control>0, all treatment NA
2025_12_18_13           2.746           Control>0, all treatment NA

Note: 2024_12_12_17_L was previously classified as "Permanently Dormant"
but this is unverifiable since there is no treatment data to confirm
whether it would activate.

================================================================================
PERMANENTLY_DORMANT CELLS (6)
================================================================================
Cell                    Control     0.1 uM    1 uM      10 uM
---------------------------------------------------------------------------
2024_10_24_23           0           0         0         NA
2024_10_31_22           0           NA        0         NA
2024_11_20_6            0           0         NA        NA
2025_05_28_10           0           0         0         0
2025_12_18_4            0           0         0         0
2025_12_19_5            0           0         0         NA

================================================================================
COMPARISON WITH PREVIOUS ANALYSIS
================================================================================

Previous (29 excluded):
  - NO_CONTROL: 22 cells
  - PERMANENTLY_DORMANT: 7 cells

Updated (35 excluded):
  - NO_CONTROL: 24 cells (+2: 2024_10_31_24_A, 2025_09_11_1_A)
  - NO_TREATMENT: 5 cells (NEW)
  - PERMANENTLY_DORMANT: 6 cells (-1: 2024_12_12_17_L moved to NO_TREATMENT)

Net change: +6 additional cells excluded

================================================================================
CELLS ANALYZED BY CATEGORY
================================================================================

Category            Count
---------------------------------------------------------------------------
True_DA             17      (Control = 0, activates at treatment)
Functional_DA       7       (Classified as DA by FlexMix posterior)
Classical           378     (Control > 0)
---------------------------------------------------------------------------
TOTAL ANALYZED      402

================================================================================
