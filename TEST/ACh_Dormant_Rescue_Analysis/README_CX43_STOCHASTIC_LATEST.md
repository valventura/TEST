# Latest Cx43 / Stochastic CRU Work

Date captured for GitHub: 2026-09-10

This folder contains the latest MATLAB version of the stochastic CRU/RyR and Cx43-related modeling work. This is a later branch than the clean 5.19 four-player Maltsev expansion. Use this folder for local-release, RyR cluster, Cx43, capacitance, NCX, and microdomain-coupling questions.

## Main Code Files

- `Maltsev2009ODE_extended.m`: extended ODE model used by the Cx43/stochastic analyses.
- `runMaltsev_extended.m`: parameter setup and baseline simulation runner.
- `defaultStochasticCRUSettings.m`: tunable stochastic CRU event-layer settings.
- `generateStochasticCRUTrace.m`: creates reproducible stochastic CRU event traces from deterministic Ca/SR/Vm drive.
- `buildDelphiCRUNetwork.m`: builds the CRU/RyR network from the Delphi-style CRU distribution.
- `validateDelphiCRUNetwork.m`: sanity checks CRU/RyR network construction.
- `runCx43ReductionistBatch.m`: early Cx43 capacitance/NCX stochastic batch.
- `runCx43StochasticFactorialReleaseSiteBatch.m`: factorial test of capacitance, NCX, and active RyR-site scaling.
- `runCx43MicrodomainNCXBatch.m`: microdomain NCX coupling batch.
- `runCx43MicrodomainNCXSweep.m`: earlier microdomain-NCX gain/release sweep.
- `runCx43MicrodomainGainThresholdSweep.m`: Dongmei-focused threshold follow-up. It keeps whole-cell kNCX unchanged and sweeps only local RyR-to-NCX coupling gain.

The CRU histogram dependency is included at `experimental_data/Distributions.xlsx`. The runner now prefers that local copy and only falls back to `C:\Users\venturasubirav2\Downloads\Distributions.xlsx` if the local file is absent.

## Original Papers

The original Cx43 manuscript from the Dongmei project folder is included here:

- `papers/Dongmei_Cx43_original_paper.pdf`

The related RyR abundance/superclustering preprint that motivated the stochastic release-site layer is also included:

- `papers/2025_VenturaSubirachs_RyR_Abundance_Superclustering_Preprint.pdf`

## Latest Results To Read First

- `DONGMEI_SPECIAL_Cx43_microdomain_NCX_gain_threshold_profiles_20260812_133455`: latest Dongmei-specific threshold follow-up.
- `Cx43_microdomain_NCX_sweep_outputs_20260812_114246`: preceding Cx43/stochastic gain/release sweep.
- `Cx43_microdomain_NCX_outputs_20260812_103437`: preceding microdomain NCX batch.
- `Cx43_factorial_release_site_outputs_20260810_153634`: factorial capacitance/NCX/RyR-site test.
- `Cx43_reductionist_stochastic_outputs_20260810_151402`: reductionist stochastic Cx43 run.

For GitHub, the pushed result files prioritize summary tables, consensus text, figures, and reports. Raw `results.mat` workspace dumps are large and are not required to understand or rerun the latest analysis.

## Latest Cx43 Conclusion

The earlier microdomain-NCX sweep showed that the full proxy phenotype could be approached if local RyR-to-NCX coupling was stronger than the measured-density scaling alone.

Earlier best constraint score condition:

- Full microNCX scale: `3`
- NCX kick clip: `12 pA`
- Event payload scale: `1.5`
- Release flux scale: `1.3`
- Passed constraints: `4/4`
- SD ratio: `1.245`
- Release ratio: `1.491`
- Event-frequency ratio: `0.983`
- Mean-APFI ratio: `0.928`

Lowest-scale passing condition:

- Full microNCX scale: `2`
- NCX kick clip: `12 pA`
- Event payload scale: `1.5`
- Release flux scale: `1.15`
- SD ratio: `1.127`
- Release ratio: `1.319`
- Event-frequency ratio: `0.983`
- Mean-APFI ratio: `0.928`

Interpretation: the model supports the microdomain theory only if local RyR-to-NCX coupling is stronger or less clipped than the measured-density scaling alone.

The later Dongmei-focused threshold sweep was stricter. It kept whole-cell kNCX unchanged and swept only the local microdomain coupling gain. Under those rules, no tested condition satisfied all four strict experimental target bands simultaneously.

Dongmei threshold readout:

- Output folder: `DONGMEI_SPECIAL_Cx43_microdomain_NCX_gain_threshold_profiles_20260812_133455`
- Measured NCX/RyR2 reference gain: `1.4314x`
- At measured gain, mass-matched clustering gave mean-APFI ratio `0.929`, SD(APFI) ratio `1.015`, release/signal-mass ratio `1.491`, and event-frequency ratio `1.023`.
- Highest SD(APFI) condition was mass-matched clustering at `3x` gain: SD(APFI) ratio `1.162`, mean-APFI ratio `0.929`, release/signal-mass ratio `1.491`, and event-frequency ratio `1.023`.
- The experimental SD(APFI) target band was `1.366` to `2.143`, so SD variability was still below the literature target even at the maximum tested gain.

## Why The Stochastic CRU Layer Was Needed

The deterministic/common-pool ODE gives a smooth average SR Ca release term. That is useful for average firing-rate pathway tests, but it cannot represent discrete local Ca release events, RyR cluster-size effects, event timing variability, or local NCX kicks.

The stochastic CRU version uses the deterministic Ca/SR/Vm trajectory as the drive, samples CRU opening events by RyR-size bin, and injects those events back as release and local NCX deviations around the common-pool mean. This is a grouped CRU proxy, not a full local Ca diffusion model.

## How To Rerun

From MATLAB:

```matlab
cd('C:\Users\venturasubirav2\claude\TEST\ACh_Dormant_Rescue_Analysis')
runCx43MicrodomainGainThresholdSweep
runCx43MicrodomainNCXSweep
```

Earlier batches can be rerun with:

```matlab
runCx43MicrodomainNCXBatch
runCx43StochasticFactorialReleaseSiteBatch
runCx43ReductionistBatch
```

## Working From Another Desktop

Clone the pushed branch:

```bash
git clone -b codex/cx43-stochastic-latest git@github.com:valventura/TEST.git
```

Then in MATLAB, change into:

```matlab
cd('TEST/ACh_Dormant_Rescue_Analysis')
```

Everything needed for the current Cx43/stochastic rerun is intended to be in this folder: MATLAB scripts, the local `experimental_data/Distributions.xlsx` CRU histogram, result summaries, figures, reports, the Dongmei Cx43 manuscript PDF, and the supporting RyR preprint. Large raw `results.mat` workspaces from repeated exploratory runs were not pushed because they are not needed to rerun or understand the latest analysis.
