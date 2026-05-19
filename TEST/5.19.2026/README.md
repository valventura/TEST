# Clean Maltsev Extension Folder - 2026-05-19

This folder is the cleaned handoff for the Jan. 9, 2026 extension of the original Maltsev-Lakatta 2009 SANC model.

## Files

- `original_Maltsev2009ODE_2009.m` and `original_runMaltsev_2009.m`: original 29-state MATLAB model files copied from `1.1.2026`.
- `Maltsev2009ODE.m` and `runMaltsev.m`: Jan. 9 extended model with the four requested players plus exploratory IP3/cAMP/PKA signaling.
- `test_new_mechanisms.m`: runs the validation conditions for SK block, IP3 stimulation, SOCE under SR depletion, and PIEZO/stretch.
- `calculate_firing_rate.m`: helper used by the test script.
- `victor_original_request_2026-01-09.txt`: copied email/request text for provenance.
- `extended_model_explanation.tex`: LaTeX explanation mapping the code to the emails and equations.
- `compare_ip3_direct_vs_signaling.m`: focused test comparing IP3R direct release alone against IP3R with AC/cAMP/PKA amplification.
- `ip3r_improvement_report.tex`: LaTeX report answering whether the IP3R effect improved and became visible.
- `raw_measurements.txt`, `test_new_mechanisms.png`, `bar_graph_comparison.png`: regenerated outputs from the clean run.
- `ip3_direct_vs_signaling_results.txt`, `ip3_direct_vs_signaling_comparison.png`: regenerated outputs from the focused IP3R comparison.

## Clean Run Command

From MATLAB:

```matlab
cd('C:\Users\venturasubirav2\claude\TEST\5.19.2026')
test_new_mechanisms
```

Or from PowerShell:

```powershell
matlab -batch "cd('C:\Users\venturasubirav2\claude\TEST\5.19.2026'); test_new_mechanisms"
```

## Clean Run Results

The run completed on 2026-05-19.

| Condition | Rate | Change |
|---|---:|---:|
| Baseline | 191.6 bpm | 0.0% |
| SK block | 183.6 bpm | -4.1% |
| IP3 10 uM | 217.2 bpm | +13.4% |
| SERCA 30% with SOCE | 155.3 bpm | -18.9% |
| Stretch 15% | 202.2 bpm | +5.5% |

SOCE verification:

- SERCA 30% + SOCE blocked: 150.4 bpm
- SERCA 30% + SOCE active: 155.3 bpm
- SOCE compensation: 4.9 bpm

## State Count

- Original model: 29 ODE states.
- Extended Jan. 9 model: 31 ODE states.
- Added states:
  - `y0(30) = cAMP_IP3`
  - `y0(31) = PKA_act_IP3`

The four requested players are implemented mostly as algebraic current/flux terms:

- SOCE: `ISOCE`
- IP3R: `jIP3rel`
- Ca-activated K current: `ISK`
- PIEZO/stretch current: `IPIEZO`

## Interpretation

This folder should be treated as the clean implementation of Victor's original four-player request, with one explicit extension: the IP3R effect is amplified through a simplified IP3 -> AC1/AC8 -> cAMP -> PKA pathway. That biochemical layer fits with your Jan. 9 reply and Victor's follow-up, but it should be described as exploratory unless further validated against Yaniv/Behar-style biochemical models.

## Focused IP3R Result

The focused comparison completed on 2026-05-19.

| Condition | Rate | Change | cAMP | PKA |
|---|---:|---:|---:|---:|
| Baseline | 191.60 bpm | 0.00% | 0.0000 | 0.0000 |
| IP3R direct only, no AC/PKA | 192.38 bpm | +0.41% | 0.0000 | 0.0000 |
| IP3R + AC/cAMP/PKA | 217.24 bpm | +13.39% | 0.9988 | 0.6775 |

Conclusion: IP3R direct release alone is barely visible, while the AC/cAMP/PKA amplification makes the IP3 effect clearly visible and physiologically more plausible.
