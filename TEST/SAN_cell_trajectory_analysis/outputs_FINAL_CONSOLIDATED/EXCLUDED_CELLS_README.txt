================================================================================
EXCLUDED CELLS FROM ANALYSIS
================================================================================

Total Dataset:    435 cells
Total Excluded:    29 cells
Total Analyzed:   406 cells

================================================================================
EXCLUSION CRITERIA
================================================================================

1. NO_CONTROL (n=22)
   Reason: Missing baseline (Control) measurement
   Impact: Cannot calculate delta_freq (change from baseline)

2. PERMANENTLY_DORMANT (n=7)
   Reason: Control = 0 Hz AND never activates at any dose
   Impact: No trajectory information (always silent)

================================================================================
NO_CONTROL CELLS (n=22)
================================================================================
Missing baseline measurement - cannot calculate change from control

Cell                      Rabbit
--------------------------------------------
2024_10_24_15             2
2024_10_24_9              2
2024_10_31_16             3
2024_10_31_24_B           3
2024_10_31_27_B           3
2024_12_12_11D            9
2024_12_12_11U            9
2024_12_12_8              9
2025_01_15_3A             11
2025_01_15_3B             11
2025_01_29_17             13
2025_02_14_4_A            14
2025_02_14_4_B            14
2025_02_14_7              14
2025_02_19_17U            15
2025_02_19_8              15
2025_04_30_1              22
2025_05_28_11             23
2025_05_28_2              23
2025_09_11_1_B            26
2025_09_11_1_C            26
2025_09_17_2              27

================================================================================
PERMANENTLY_DORMANT CELLS (n=7)
================================================================================
Control = 0 Hz and never activate at any dose (always silent)

Cell                      Rabbit    Control   0.1uM    1uM      10uM
------------------------------------------------------------------------
2024_10_24_23             2         0.000     0.000    0.000    NaN
2024_10_31_22             3         0.000     NaN      0.000    NaN
2024_11_20_6              6         0.000     0.000    NaN      NaN
2024_12_12_17_L           9         0.000     NaN      NaN      NaN
2025_05_28_10             23        0.000     0.000    0.000    0.000
2025_12_19_5              30        0.000     0.000    0.000    NaN
2025_12_18_4              31        0.000     0.000    0.000    0.000

================================================================================
CELLS INCLUDED IN ANALYSIS (n=406)
================================================================================

Category                    N       Description
------------------------------------------------------------------------
Classical                   382     Control > 0.1 Hz, typical response
True_DA                     17      Control = 0, activates at treatment
Functional_DA               7       Control < 1 Hz, DA-like trajectory
                            ----
TOTAL ANALYZED              406

================================================================================
NOTE ON FUNCTIONAL_DA CELLS
================================================================================

The 7 Functional_DA cells were originally classified as Classical (Control > 0)
but were identified by FlexMix unsupervised clustering as having DA-like
trajectories with >97% posterior probability:

Cell                Control (Hz)    FlexMix Posterior
-----------------------------------------------------
2025_09_17_1        0.455           100.0%
2025_06_04_13       0.433           100.0%
2025_12_03_1        0.437           100.0%
2024_10_24_1        0.487           100.0%
2024_12_12_19       0.129           100.0%
2025_05_28_4        0.774           99.6%
2024_10_24_7        0.999           97.8%

These cells have low baseline (avg 0.53 Hz vs 1.78 Hz for typical Classical)
and show activation patterns similar to True_DA cells.

================================================================================
NOTE ON AMBIGUOUS CELLS IN FLEXMIX DA CLUSTER
================================================================================

Two Classical cells were assigned to the FlexMix DA cluster but were NOT
included as DA in the Mixed ANOVA analysis:

Cell                Control    Pattern              FlexMix Posterior
---------------------------------------------------------------------
2024_12_12_1        0.53 Hz    Declines to 0.05     88.8%
2025_12_18_5        1.62 Hz    Stays active (1.44)  94.1%

These were treated as Classical in the ANOVA because:
- 2024_12_12_1: Has baseline activity and declines (not DA-like)
- 2025_12_18_5: Active at all doses, doesn't show activation pattern

================================================================================
