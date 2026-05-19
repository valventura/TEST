# Maltsev Model Extension Audit Report

Date: 2026-05-19

## Executive answer

The original Maltsev MATLAB model in `1.1.2026` has 29 ODE state variables. The later extended models keep all 29 original ODE states and add 2 signaling states, giving 31 ODEs total:

- State 30: `cAMP_IP3`
- State 31: `PKA_act_IP3`

The code that most directly answers Victor's original "4 new players" request is in:

- `1.9.2026/runMaltsev.m`
- `1.9.2026/Maltsev2009ODE.m`
- `1.9.2026/test_new_mechanisms.m`
- `1.9.2026/model_validation_report.txt`
- `1.9.2026/raw_measurements.txt`

That Jan 9 version implements all four requested players:

1. Store-operated channels: `ISOCE`
2. IP3 receptors: `jIP3rel`
3. Ca-activated K channels: `ISK`
4. Mechano-sensitive channels, specifically PIEZO: `IPIEZO`

However, it also extends beyond the original four-player request by adding an IP3 -> AC1/AC8 -> cAMP -> PKA signaling cascade and PKA effects on PLB/SERCA, RyR, ICaL, and If. That extension matches your Jan 9 email reply to Victor, and Victor's follow-up explicitly discussed implementing the AC pathway and updating the RyR pathway. So this is not random unknown territory; it is the next biochemical layer prompted by the IP3R magnitude problem.

The Jan 12 and Jan 16 folders go further beyond the original four-player request. They add beta-adrenergic ISO -> AC -> cAMP -> PKA signaling, paper-based parameter corrections, Severi If validation, and broader sensitivity work. Those are useful follow-up attempts, but they are no longer just the "four new players" task.

## Folder-by-folder findings

### `1.1.2026`

Role: baseline/original plus an unrelated early extension attempt.

Important files:

- `Maltsev2009ODE.m`: original 29-state ODE file.
- `runMaltsev.m`: original runner/parameter file.
- `email_text.txt`: extracted email chain describing the origin of the MATLAB implementation and notes on correcting the supplement.
- `Maltsev2009ODE_extended.m` and `runMaltsev_extended.m`: earlier extension attempt.

The original ODE file defines states `y0(1)` through `y0(29)` and returns `dy0dt=zeros(29,1)`. This is the clean baseline.

The `1.1.2026/*_extended.m` files are not the best answer to Victor's four-player request. They include mechanisms such as `IKACh`, `TRPM4`, Cav1.3-style shifts, late sodium, `IKATP`, and `SK4/IKCa`, but do not cleanly implement the requested SOCE/IP3R/SK/PIEZO set as the later Jan 9 files do.

### `1.9.2026`

Role: main implementation of Victor's original request plus the IP3 biochemical amplification layer.

Source evidence:

- `1.9.2026/1.9.2026.txt` repeats Victor's requested four players.
- `1.9.2026/TODO_Summary.txt` maps the request into implementation steps and states that all four mechanisms were implemented.
- `1.9.2026/Maltsev2009ODE.m` contains the actual equations.
- `1.9.2026/runMaltsev.m` contains the parameters.
- `1.9.2026/model_validation_report.txt` summarizes validation against literature.
- `1.9.2026/raw_measurements.txt` contains saved output numbers from the current test script.

Implemented mechanisms:

| Victor request | Implemented as | Adds new ODE states? | Notes |
|---|---:|---:|---|
| Store-operated channels | `ISOCE` | No | Algebraic current activated by low `CanSR`. |
| IP3 receptors | `jIP3rel` | No by itself | Flux from `CajSR` to subspace Ca; depletes jSR. |
| Ca-activated K channels | `ISK` | No | Small/intermediate Ca-activated K current using `Casub`. |
| Mechano-sensitive channels | `IPIEZO` | No | Stretch-activated nonselective cation current. |
| IP3 biochemical amplification | `cAMP_IP3`, `PKA_act_IP3` | Yes, 2 states | This is beyond the original four-player list but directly follows your Jan 9 email explanation. |

The Jan 9 model has 31 ODE states:

- Original states 1-29 are retained.
- Added states 30-31 are cAMP/PKA signaling states.

Saved Jan 9 test output from `raw_measurements.txt`:

| Condition | Rate | Change |
|---|---:|---:|
| Baseline | 191.60 bpm | 0.00% |
| SK block | 183.65 bpm | -4.15% |
| IP3 10 uM | 217.24 bpm | +13.39% |
| SOCE with SERCA 30% | 155.30 bpm | -18.94% |
| Stretch 15% | 202.16 bpm | +5.51% |

Interpretation:

- IP3R plus AC/cAMP/PKA now gives the expected positive chronotropic direction and a literature-scale effect.
- PIEZO stretch gives a positive rate effect.
- SOCE behaves as a compensatory current under SR depletion, not as a standalone rate accelerator.
- SK block is in the expected direction in the raw measurements, but its magnitude is still smaller than many apamin/SK literature values.

Important caveat:

`TODO_Summary.txt` has an older result block saying IP3 10 uM gave only `+0.2%`; `raw_measurements.txt` and `model_validation_report.txt` show later tuned output around `+13%` to `+14%`. The report should rely on the later saved outputs, but the folder contains stale intermediate text.

### `1.12.2026`

Role: implementation of Victor's follow-up suggestion about AC/cAMP/PKA pathways, extended to beta-adrenergic ISO.

This folder is no longer only the original four-player task. It keeps the four novel mechanisms and adds:

- ISO -> AC -> cAMP -> PKA signaling.
- PKA target modulation of SERCA/PLB, RyR, ICaL, and If.
- Saturating cAMP-dependent If Vhalf shift.
- ISO dose-response verification.

Saved Jan 12/13 outputs:

- `PHASE1_ISO_IMPLEMENTATION_REPORT.txt` reports ISO 1 uM gives about `+20.7%`.
- `ISO_verification_results.txt` reports ISO 1 uM gives `+21.2%`, with monotonic rate, cAMP, and PKA increases.
- `raw_measurements.txt` reports baseline `191.60 bpm`, IP3 `+13.25%`, stretch `+5.51%`, ISO `+19.87%`.

This aligns with Victor's Jan 9 follow-up in spirit: if implementing the AC pathway, also update downstream targets including RyR. But it is broader than the original four requested mechanisms.

Problems/gaps identified by the folder's own notes:

- `UNIFIED_SUMMARY_Major_Findings.md` says ISO EC50 was likely too high by about 100x compared with Yaniv-style data.
- It recommends reducing `RyR_phos_max`, increasing PLB dominance, adding basal PKA, and adding cholinergic `IKACh`.
- It explicitly says the current code still lacks full cholinergic/mAChR pathway support.

### `1.16.2026_Validation_Tests`

Role: later validation and paper-correction workspace.

This folder contains:

- 31-state model versions.
- `params_corrected.m`, with paper-based changes:
  - corrected ISO EC50,
  - basal AC activity,
  - PLB/RyR/ICaL rebalancing,
  - retained SOCE/IP3R/SK/PIEZO.
- Severi 2012 If-formulation comparisons.
- Novel mechanism sensitivity analysis.

This is clearly beyond the original four-player task. It is a validation/correction branch incorporating Jan 12 concerns and additional papers.

Key saved findings:

- `VALIDATION_SUMMARY.md`: If block has much weaker effect than Severi 2012 because the Maltsev/Lakatta coupled Ca clock compensates.
- `NOVEL_MECHANISMS_SENSITIVITY_RESULTS.md`: SOCE and PIEZO are inactive/minimal at baseline unless triggered; IP3R is inactive when `IP3=0`; SK can strongly affect pacing when increased.
- `COMPLETE_RESULTS_SUMMARY.md`: model version is "Maltsev-Lakatta 2009 + Severi 2012 If + 4 Novel Mechanisms."

Important caveat:

The Jan 16 corrected model baseline reported in sensitivity work is around `133.4 bpm` with MDP around `-44.6 mV`, which is substantially different from the Jan 9/Jan 12 baseline near `190 bpm` and MDP near `-61 mV`. So Jan 16 should not be used as the primary four-player implementation without explaining the parameter set change.

## ODE/state count

Original model:

- 29 ODE states.
- Defined in `1.1.2026/Maltsev2009ODE.m`.
- `dy0dt=zeros(29,1)`.

Jan 9/Jan 12/Jan 16 extended models:

- 31 ODE states.
- All original 29 states are still present.
- Added:
  - `y0(30) = cAMP_IP3`
  - `y0(31) = PKA_act_IP3`
- `dy0dt=zeros(31,1)`.

The four requested mechanisms themselves are mostly algebraic currents/fluxes, not new dynamic gates:

- `ISOCE`: algebraic current.
- `jIP3rel`: algebraic flux.
- `ISK`: algebraic current.
- `IPIEZO`: algebraic current.

Only the biochemical signaling addition creates new ODEs.

## Does the code do everything Victor originally asked?

Short answer: yes, in `1.9.2026`, the requested four players are present and tested. But the implementation should be described carefully as a first-pass mechanistic extension, not as a fully validated final physiological model.

What is implemented:

- SOCE: yes.
- IP3R: yes.
- Ca-activated K current: yes, implemented as `ISK`/SK-type current, not explicitly BK/KCa1.1.
- Mechano-sensitive current: yes, implemented as PIEZO-like stretch current.
- Testing: yes, `test_new_mechanisms.m` and saved result files exist.

What is not fully implemented:

- Complete mechano-sensitive channel panel: TREK/TRAAK, BK, TRP, VRAC/SWELL1 are discussed but not implemented. Victor especially emphasized PIEZO, so PIEZO-first is defensible.
- Full biochemical signaling: Jan 9 has a simplified IP3-to-AC/cAMP/PKA pathway; Jan 12 adds ISO/beta-AR signaling; neither is a full Yaniv biochemical model.
- Full cholinergic pathway: `IKACh` exists in older `1.1.2026` and ACh-related folders, but not as a fully reconciled part of the Jan 9 four-player model.
- Formal parameter provenance: several conductances/kinetic constants are conservative/tuned placeholders rather than fitted from direct experiments.
- Clean version control: folders contain stale intermediate reports and multiple parameter branches.

## What needs fixing or validating before presenting this as final

Priority 1: choose the canonical model branch.

Use `1.9.2026` if the goal is "we implemented Victor's four requested players." Use `1.12.2026` if the goal is "we also began the AC/cAMP/PKA biochemical pathway Victor raised in follow-up." Do not mix Jan 16 corrected/Severi outputs into the same claim without explaining the parameter changes.

Priority 2: clean stale/inconsistent reports.

The Jan 9 folder contains both old and new IP3 results. Keep the final raw measurements and validation report, or regenerate a clean report from the current code. Remove or annotate older text that says IP3 was only `+0.2%`.

Priority 3: rerun validation from a fresh MATLAB session.

I attempted to rerun `1.9.2026/test_new_mechanisms.m` in MATLAB R2025a, but it did not complete within a 5-minute timeout and the MATLAB processes were stopped. Existing saved outputs are available, but a fresh reproducibility run is still needed.

Priority 4: validate each mechanism with trigger-on/trigger-off tests.

Recommended tests:

- SOCE: SERCA 30% with `gSOCE` baseline versus `gSOCE=0`; also test baseline SOCE block alone.
- IP3R: IP3 dose-response, plus `kAC=0` or `kPKA_on=0` to confirm the large effect depends on the AC/cAMP/PKA pathway.
- SK: apamin mimic (`gSK=0`) and gSK dose-response; compare magnitude against SK literature.
- PIEZO: stretch dose-response, plus `gPIEZO=0` at the same stretch.
- AC/PKA: cAMP and PKA trajectories with IP3 and ISO; verify no unphysiological cAMP accumulation.

Priority 5: constrain parameter ranges from literature.

Several parameters are currently tuned for qualitative behavior:

- `gSOCE`
- `kIP3`
- `gSK`
- `gPIEZO`
- `kAC`, `kPDE`, `kPKA_on`
- PKA target fold changes: `PLB_phos_max`, `RyR_phos_max`, `ICaL_phos_max`, `If_phos_max`

Before publication-level claims, these need documented provenance or explicit labeling as exploratory parameters.

Priority 6: separate "requested additions" from "exploratory extensions."

Suggested wording:

"We first implemented the four requested emerging players from Section 5.8 and the mechanosensitive-channel search: SOCE, IP3R-mediated SR Ca release, Ca-activated K current, and a PIEZO-like stretch current. Initial IP3R implementation produced only a small effect unless coupled to a simplified AC/cAMP/PKA pathway, so we added a two-state cAMP/PKA module as an exploratory extension. Later folders extend this further toward beta-adrenergic signaling and literature-based parameter correction."

## Recommended canonical files to keep

For a clean "four new players" handoff:

- `1.9.2026/Maltsev2009ODE.m`
- `1.9.2026/runMaltsev.m`
- `1.9.2026/test_new_mechanisms.m`
- `1.9.2026/calculate_firing_rate.m`
- `1.9.2026/model_validation_report.txt`
- `1.9.2026/raw_measurements.txt`

For the follow-up "AC/cAMP/PKA pathway" handoff:

- `1.12.2026/Maltsev2009ODE.m`
- `1.12.2026/runMaltsev.m`
- `1.12.2026/verify_ISO_system.m`
- `1.12.2026/PHASE1_ISO_IMPLEMENTATION_REPORT.txt`
- `1.12.2026/ISO_verification_results.txt`
- `1.12.2026/UNIFIED_SUMMARY_Major_Findings.md`

For later validation/reference:

- `1.16.2026_Validation_Tests/VALIDATION_SUMMARY.md`
- `1.16.2026_Validation_Tests/NOVEL_MECHANISMS_SENSITIVITY_RESULTS.md`
- `1.16.2026_Validation_Tests/COMPLETE_RESULTS_SUMMARY.md`
- `1.16.2026_Validation_Tests/params_corrected.m`

## Bottom line

The implementation exists. The cleanest answer is:

"Yes, the four mechanisms Victor asked for were implemented in the Jan 9 model. The original 29 ODEs were retained, and two new ODE states were added for exploratory cAMP/PKA signaling, making 31 total states. The later Jan 12/Jan 16 code goes beyond the original request into biochemical/beta-adrenergic signaling and validation/correction work. Before treating it as final, choose a canonical branch, rerun validation reproducibly, clean stale result text, and label the cAMP/PKA module as an exploratory extension unless it is fully validated against Yaniv/Behar-style biochemical data."

