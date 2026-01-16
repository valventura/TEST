# Complete Results Summary
## Maltsev-Lakatta SAN Model Validation & Sensitivity Analysis

**Date:** January 16, 2026
**Model Version:** Maltsev-Lakatta 2009 + Severi 2012 If + 4 Novel Mechanisms

---

## Table of Contents
1. [Model Overview](#1-model-overview)
2. [Baseline Characteristics](#2-baseline-characteristics)
3. [If Current Sensitivity (Severi 2012)](#3-if-current-sensitivity)
4. [Core Ion Channel Sensitivity](#4-core-ion-channel-sensitivity)
5. [Novel Mechanisms Sensitivity](#5-novel-mechanisms-sensitivity)
6. [Coupled-Clock Analysis](#6-coupled-clock-analysis)
7. [Key Findings](#7-key-findings)
8. [Conclusions](#8-conclusions)

---

## 1. Model Overview

### 1.1 Model Components

| Category | Count | Components |
|----------|-------|------------|
| State Variables | 31 | Ca²⁺ dynamics, buffers, RyR states, gating variables, signaling |
| Ionic Currents | 15 | ICaL, ICaT, If, IKr, IKs, Ito, Isus, Ist, INaK, INCX, IbNa, IbCa, ISOCE, ISK, IPIEZO |
| Ca²⁺ Fluxes | 4 | SERCA uptake, RyR release, IP3R release, diffusion |
| Signaling | 2 | cAMP/PKA pathway |

### 1.2 Pacemaking System Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    COUPLED-CLOCK SYSTEM                      │
├─────────────────────────┬───────────────────────────────────┤
│       M-CLOCK           │           Ca-CLOCK                │
│   (Membrane Clock)      │      (Calcium Clock)              │
├─────────────────────────┼───────────────────────────────────┤
│ • If (funny current)    │ • SERCA pump                      │
│ • ICaL (L-type Ca)      │ • RyR receptors                   │
│ • ICaT (T-type Ca)      │ • NCX exchanger                   │
│ • IKr, IKs (K currents) │ • Local Ca releases (LCRs)        │
├─────────────────────────┴───────────────────────────────────┤
│                   MODULATORY MECHANISMS                      │
├─────────────────────────────────────────────────────────────┤
│ • SOCE (store-operated)  • SK (Ca-activated K⁺)             │
│ • IP3R (IP3 receptors)   • PIEZO (mechanosensitive)         │
└─────────────────────────────────────────────────────────────┘
```

---

## 2. Baseline Characteristics

### 2.1 Model Output vs Targets

| Parameter | Model | Severi Target | Maltsev Target | Status |
|-----------|-------|---------------|----------------|--------|
| Rate | 133-205 bpm | 170 bpm | 170-220 bpm | ✓ |
| Cycle Length | 290-450 ms | 352 ms | 270-350 ms | ✓ |
| MDP | -44 to -62 mV | -58 mV | -60 to -65 mV | ⚠ |
| APA | 51-72 mV | 80 mV | 70-80 mV | ⚠ |
| dV/dt_max | 1.1-5.3 V/s | 7.1 V/s | 5-10 V/s | ⚠ |

### 2.2 Parameter Sensitivity Overview

| Parameter | Effect on Rate | Sensitivity |
|-----------|---------------|-------------|
| gCaL | ↑ rate, ↑ APA | High |
| gCaT | ↑ rate | Moderate |
| gIf | ↑ rate (small) | **Low** |
| gKr | ↓↓ rate, ↓ MDP | **Very High** |
| Pup (SERCA) | ↑↑ rate | **Very High** |
| gSK | ↓ rate (can stop) | **Critical** |
| gPIEZO | ↑↑ rate (with stretch) | High |

---

## 3. If Current Sensitivity

### 3.1 Severi 2012 If Formulation

| Parameter | Maltsev 2009 | Severi 2012 |
|-----------|--------------|-------------|
| VIfhalf | -64 mV | -52.5 mV |
| Slope | 13.5 mV | 9.0 mV |
| Na/K split | 38%/62% | 50%/50% |
| τy formula | Original | Noble 1989 reformulated |

### 3.2 If Block Sensitivity

| If Block | Model Result | Severi Expected | Discrepancy |
|----------|--------------|-----------------|-------------|
| 0% | Baseline | Baseline | - |
| 30% | **-1.1%** rate | ~-7% | 6× less |
| 50% | **-1.9%** rate | ~-15% | 8× less |
| 66% | **-2.6%** rate | ~-22% | **8× less** |
| 90% | **-3.8%** rate | ~-28% | 7× less |
| 100% | **-4.3%** rate | >-30% | 7× less |

### 3.3 Why If Block Has Less Effect Than Expected

**Mechanism: Ca-Clock Compensation**

| Condition | MDP | Peak Casub | SR Load | Diastolic dV/dt |
|-----------|-----|------------|---------|-----------------|
| Baseline | -51 mV | 1.5 µM | 1.68 mM | 4.3 mV/ms |
| 66% If block | -56 mV | 1.7 µM | 1.79 mM | 5.4 mV/ms |

When If is blocked:
1. MDP becomes more negative (-51 → -56 mV)
2. Deeper repolarization → more Ca²⁺ pumped to SR
3. Higher SR load → more spontaneous LCRs
4. LCRs activate NCX (inward current)
5. **Net effect:** Ca-clock compensates for reduced If

### 3.4 Tuning Attempts

| Pup% | koCa% | gIf | Baseline | 66% Block | Change |
|------|-------|-----|----------|-----------|--------|
| 100% | 100% | 0.20 | 205.8 bpm | 199.2 bpm | -3.2% |
| 50% | 30% | 0.20 | 170.0 bpm | 160.3 bpm | -5.7% |
| 30% | 20% | 0.30 | 161.6 bpm | 147.0 bpm | -9.0% |
| 20% | 10% | 0.40 | 161.8 bpm | 144.0 bpm | **-11.0%** |

Even with severely weakened Ca-clock (20% SERCA, 10% RyR), only achieved 11% rate reduction with 66% If block (target: 22%).

---

## 4. Core Ion Channel Sensitivity

### 4.1 gIf (Funny Current)

| gIf | Rate (bpm) | Change | Notes |
|-----|------------|--------|-------|
| 0.05 | 198.2 | - | Default Maltsev |
| 0.10 | 201.1 | +1.5% | |
| 0.20 | 205.8 | +3.8% | |
| 0.35 | 211.6 | +6.8% | |
| 0.50 | 216.3 | +9.1% | 10× baseline |

**Conclusion:** gIf has weak rate sensitivity; 10× increase only produces 9% rate increase.

### 4.2 gCaL (L-type Ca²⁺)

| gCaL | Rate (bpm) | APA (mV) | dV/dt (V/s) |
|------|------------|----------|-------------|
| 0.40 | 145.1 | 61.6 | 0.68 |
| 0.50 | 174.6 | 66.6 | 0.87 |
| 0.60 | 186.5 | 69.3 | 1.04 |
| 0.70 | 193.4 | 71.3 | 1.10 |
| 0.80 | 198.1 | 72.8 | 1.19 |

**Conclusion:** gCaL strongly affects rate, APA, and dV/dt. Best target for improving upstroke velocity.

### 4.3 gCaT (T-type Ca²⁺)

| gCaT | Rate (bpm) | MDP (mV) |
|------|------------|----------|
| 0.00 | 172.3 | -55.7 |
| 0.10 | 180.4 | -55.6 |
| 0.15 | 184.6 | -55.5 |
| 0.20 | 188.6 | -55.4 |
| 0.30 | 196.3 | -55.2 |

**Conclusion:** gCaT provides moderate rate modulation with minimal MDP effect.

### 4.4 gKr (Rapid Delayed Rectifier)

| gKr | Rate (bpm) | MDP (mV) | CL (ms) |
|-----|------------|----------|---------|
| 0.04 | 204.9 | -44.7 | 292.9 |
| 0.06 | 198.2 | -51.4 | 302.7 |
| 0.08 | 184.5 | -55.5 | 325.1 |
| 0.10 | 155.7 | -58.4 | 385.4 |
| 0.12 | 89.8 | -60.6 | 668.4 |

**Conclusion:** gKr has **very strong** effects on rate and MDP. Best target for tuning MDP toward -58 mV target.

### 4.5 Pup (SERCA Pump)

| Pup | Rate (bpm) | CL (ms) |
|-----|------------|---------|
| 0.006 | 157.3 | 381.4 |
| 0.009 | 171.4 | 350.2 |
| 0.012 | 184.6 | 325.1 |
| 0.015 | 195.9 | 306.3 |
| 0.018 | 205.1 | 292.5 |
| 0.024 | 218.6 | 274.5 |

**Conclusion:** SERCA pump (Pup) has **very strong** rate control - key Ca-clock parameter.

---

## 5. Novel Mechanisms Sensitivity

### 5.1 Summary Table

| Mechanism | Default | Active? | KO Effect | 10× Effect | Role |
|-----------|---------|---------|-----------|------------|------|
| **SOCE** | 0.003 | Yes | -1.0% | +8.5% | SR refilling |
| **IP3R** | 0.08 | **NO** | 0% | 0% | Needs IP3 ligand |
| **SK** | 0.008 | Yes | -2.1% | **STOPS** | Repol. reserve |
| **PIEZO** | 0.005 | **NO** | 0% | +60.6%* | Mechano-feedback |

*with stretch = 1.15

### 5.2 SOCE (Store-Operated Ca²⁺ Entry)

```
Activation: SOCE_act = KdSOCE^n / (CanSR^n + KdSOCE^n)
```

| Scale | gSOCE | Rate | Change |
|-------|-------|------|--------|
| 0× | 0.000 | 132.0 | -1.0% |
| 1× | 0.003 | 133.4 | 0% |
| 5× | 0.015 | 138.9 | +4.1% |
| 10× | 0.030 | 144.8 | +8.5% |

**Interpretation:** Minimal effect because SR is well-loaded at baseline. Would be important under SR depletion conditions.

### 5.3 IP3R (IP3 Receptors)

```
Activation: IP3_act = IP3^n / (IP3^n + KdIP3^n)
When IP3 = 0: IP3_act = 0 → CHANNEL INACTIVE
```

| Scale | kIP3 | Rate | Change |
|-------|------|------|--------|
| 0× | 0.00 | 133.4 | 0% |
| 10× | 0.80 | 133.4 | 0% |

**Interpretation:** **Completely inactive** at baseline because IP3 = 0. To activate:
- Set `params.IP3 > 0` (e.g., 0.0005 mM)
- Or implement PLC/Gq signaling

### 5.4 SK Channels (Ca²⁺-Activated K⁺)

```
Activation: SK_act = Casub^4 / (Casub^4 + KmSK^4)
```

| Scale | gSK | Rate | MDP | APA | Status |
|-------|-----|------|-----|-----|--------|
| 0× | 0.000 | 130.6 | -45.2 | 57.1 | Pacing |
| 1× | 0.008 | 133.4 | -44.6 | 51.5 | Pacing |
| 2× | 0.016 | 95.2 | -43.5 | 43.6 | Pacing |
| 5× | 0.040 | - | - | - | **STOPS** |

**Critical Finding:** SK channels are **rate-limiting**. Enhancement >2× can stop pacing due to excessive repolarizing current.

### 5.5 PIEZO Channels (Mechanosensitive)

```
Activation: PIEZO_act = (stretch-1)^n / ((stretch-1)^n + (Kstretch-1)^n)
When stretch ≤ 1.0: PIEZO_act = 0 → CHANNEL INACTIVE
```

| Scale | gPIEZO | Stretch | Rate | Change |
|-------|--------|---------|------|--------|
| 0× | 0.000 | 1.15 | 133.4 | -22.9% |
| 1× | 0.005 | 1.15 | 173.1 | 0% |
| 2× | 0.010 | 1.15 | 201.2 | +16.2% |
| 5× | 0.025 | 1.15 | 250.3 | +44.6% |
| 10× | 0.050 | 1.15 | 278.0 | **+60.6%** |

**Interpretation:** Powerful rate modulation when activated by stretch (Bainbridge reflex). Inactive at rest.

### 5.6 Combined Knockout

| Condition | Rate | Change |
|-----------|------|--------|
| Baseline | 133.4 bpm | - |
| All 4 Novel KO | 129.6 bpm | **-2.8%** |

**Conclusion:** All 4 novel mechanisms combined contribute only 2.8% to baseline rate - they are **modulatory**, not essential for pacemaking.

---

## 6. Coupled-Clock Analysis

### 6.1 Clock Contribution Summary

| Component | Contribution | Evidence |
|-----------|--------------|----------|
| **Ca-clock (SERCA/RyR)** | **Dominant** | Pup has strongest rate control |
| **If (M-clock)** | Minor | 100% block = only 4.3% rate reduction |
| **ICaL/ICaT** | Moderate | Contribute to upstroke and diastolic depol. |
| **Novel mechanisms** | Modulatory | All 4 KO = 2.8% reduction |

### 6.2 Compensation Mechanisms

When If is blocked:
```
If ↓ → MDP ↓ → SR Ca load ↑ → LCRs ↑ → NCX inward ↑ → Rate maintained
```

When Ca-clock is weakened:
```
SERCA ↓ → LCRs ↓ → Rate ↓ (less compensation available)
```

### 6.3 Model Behavior Classification

| Pup/RyR Level | Behavior | If Sensitivity |
|---------------|----------|----------------|
| 100%/100% | Strong Ca-clock | Low (2-4%) |
| 50%/30% | Moderate Ca-clock | Moderate (6%) |
| 20%/10% | Weak Ca-clock | Higher (11%) |

---

## 7. Key Findings

### 7.1 Primary Findings

1. **Ca-clock dominates pacemaking** - SERCA pump (Pup) has the strongest rate control of any parameter tested.

2. **If block sensitivity is 8× lower than expected** - 66% If block produces 2.6% rate reduction vs expected 22%.

3. **Coupled-clock compensation is robust** - Ca-clock compensates when M-clock is impaired.

4. **SK channels are rate-limiting** - Enhancement >2× stops pacing; most impactful novel mechanism.

5. **IP3R and PIEZO are inactive at baseline** - Require IP3 > 0 or stretch > 1.0 respectively.

### 7.2 Parameter Sensitivity Ranking

| Rank | Parameter | Effect |
|------|-----------|--------|
| 1 | **gKr** | Very strong rate/MDP control |
| 2 | **Pup** | Very strong rate control |
| 3 | **gSK** | Can stop pacing if too high |
| 4 | **gPIEZO** | +60% rate (with stretch) |
| 5 | **gCaL** | Strong APA/dV/dt control |
| 6 | **gCaT** | Moderate rate control |
| 7 | **gSOCE** | Weak (+8% at 10×) |
| 8 | **gIf** | Weak (+9% at 10×) |
| 9 | **kIP3** | None (inactive) |

### 7.3 Unexpected Results

| Finding | Expected | Actual | Explanation |
|---------|----------|--------|-------------|
| If block effect | -22% | -2.6% | Ca-clock compensation |
| SK knockout | ↑ rate | ↓ rate (-2.1%) | Longer APs |
| IP3R sensitivity | Some effect | Zero | IP3 ligand = 0 |
| dV/dt_max | 7.1 V/s | 1-5 V/s | Ca-driven upstroke |

---

## 8. Conclusions

### 8.1 Model Validity

The model correctly implements the **coupled-clock hypothesis** of sinoatrial node pacemaking:

- ✓ Both M-clock (ionic) and Ca-clock (SR cycling) contribute
- ✓ Ca-clock can compensate for M-clock impairment
- ✓ Strong redundancy in pacemaking mechanisms
- ✓ Rate is robust to single-mechanism perturbations

### 8.2 Discrepancies from Literature

| Metric | Model | Literature | Issue |
|--------|-------|------------|-------|
| If block sensitivity | Low | High | Ca-clock too strong |
| dV/dt_max | 1-5 V/s | 7.1 V/s | Needs INa or higher gCaL |
| MDP | -44 to -55 mV | -58 mV | Needs higher gKr |

### 8.3 Recommendations

1. **To match If block experiments:** Reduce Ca-clock (Pup to 20-30%, koCa to 10-20%)

2. **To improve dV/dt_max:** Increase gCaL to 0.7-0.8 or add fast INa

3. **To deepen MDP:** Increase gKr from 0.08 to 0.10

4. **To activate IP3R:** Set params.IP3 > 0

5. **To study mechano-feedback:** Set params.stretch > 1.0

### 8.4 Files Generated

| File | Contents |
|------|----------|
| `MODEL_EQUATIONS_COMPLETE.md` | All 31 differential equations |
| `NOVEL_MECHANISMS_SENSITIVITY_RESULTS.md` | SOCE/IP3R/SK/PIEZO analysis |
| `VALIDATION_SUMMARY.md` | If block and coupled-clock analysis |
| `run_sensitivity_AP_characteristics.m` | Core channel sweeps |
| `run_novel_mechanisms_sensitivity.m` | Novel mechanisms sweeps |

---

## Quick Reference Tables

### Ion Current Effects

| Current | ↑ Conductance Effect |
|---------|---------------------|
| ICaL | ↑ rate, ↑ APA, ↑ dV/dt |
| ICaT | ↑ rate |
| If | ↑ rate (small) |
| IKr | ↓↓ rate, ↓ MDP |
| IKs | ↓ rate |
| ISK | ↓ rate, can stop pacing |
| ISOCE | ↑ rate (small) |
| IPIEZO | ↑↑ rate (with stretch) |

### Safe Parameter Ranges

| Parameter | Min | Max | Notes |
|-----------|-----|-----|-------|
| gCaL | 0.4 | 0.8 | Below 0.4: slow pacing |
| gIf | 0 | 0.5 | Wide range tolerated |
| gKr | 0.04 | 0.12 | Below 0.04: MDP issues |
| gSK | 0 | 0.016 | Above 0.02: stops |
| Pup | 0.004 | 0.024 | Below 0.004: slow |

---

*Summary completed: January 16, 2026*
*Model: Maltsev-Lakatta 2009 + Severi 2012 If + Extensions*
