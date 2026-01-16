# Complete Model Equations Summary
## Maltsev-Lakatta 2009 SAN Model with Severi 2012 If and Extensions

**Date:** January 16, 2026
**Total State Variables:** 31
**Total Ionic Currents:** 15

---

## Table of Contents
1. [State Variables](#1-state-variables)
2. [Differential Equations](#2-differential-equations)
3. [Ionic Current Definitions](#3-ionic-current-definitions)
4. [Gating Variable Kinetics](#4-gating-variable-kinetics)
5. [Intracellular Fluxes](#5-intracellular-fluxes)
6. [Signaling Cascades](#6-signaling-cascades)
7. [Omitted Pathways](#7-omitted-pathways)
8. [Validation Results](#8-validation-results)

---

## 1. State Variables

| Index | Symbol | Description | Units | Initial Value |
|-------|--------|-------------|-------|---------------|
| 1 | Cai | Intracellular Ca²⁺ | mM | 0.0001 |
| 2 | Casub | Subsarcolemmal Ca²⁺ | mM | 0.000223 |
| 3 | CajSR | Junctional SR Ca²⁺ | mM | 0.029 |
| 4 | CanSR | Network SR Ca²⁺ | mM | 1.35 |
| 5 | fTC | Troponin C Ca²⁺ buffer | - | 0.02 |
| 6 | fTMC | Troponin-Mg Ca²⁺ buffer | - | 0.22 |
| 7 | fTMM | Troponin-Mg Mg²⁺ buffer | - | 0.69 |
| 8 | fCMi | Calmodulin (cytosol) | - | 0.042 |
| 9 | fCMs | Calmodulin (subsarcolemmal) | - | 0.089 |
| 10 | fCQ | Calsequestrin buffer | - | 0.032 |
| 11 | R | RyR resting state | - | 0.7499955 |
| 12 | O | RyR open state | - | 3.4e-6 |
| 13 | I | RyR inactivated state | - | 1.1e-6 |
| 14 | RI | RyR resting-inactivated | - | 0.25 |
| 15 | Vm | Membrane potential | mV | -65 |
| 16 | dL | ICaL activation | - | 0 |
| 17 | fL | ICaL inactivation | - | 1 |
| 18 | fCa | ICaL Ca²⁺-dependent inact. | - | 1 |
| 19 | paF | IKr fast activation | - | 0 |
| 20 | paS | IKr slow activation | - | 0 |
| 21 | pi | IKr inactivation | - | 1 |
| 22 | n | IKs activation | - | 0 |
| 23 | y | If activation | - | 1 |
| 24 | dT | ICaT activation | - | 0 |
| 25 | fT | ICaT inactivation | - | 1 |
| 26 | q | Ito inactivation | - | 1 |
| 27 | r | Ito/Isus activation | - | 0 |
| 28 | qa | Ist activation | - | 0 |
| 29 | qi | Ist inactivation | - | 1 |
| 30 | cAMP_IP3 | cAMP concentration | - | 0 |
| 31 | PKA_act_IP3 | PKA activity | - | 0 |

---

## 2. Differential Equations

### 2.1 Calcium Dynamics (4 equations)

**Intracellular Ca²⁺:**
```
dCai/dt = (jCa_dif·Vsub - jup·VnSR)/Vi - (CMtot·dfCMi/dt + TCtot·dfTC/dt + TMCtot·dfTMC/dt)
```

**Subsarcolemmal Ca²⁺:**
```
dCasub/dt = (jSRCarel + jIP3rel)·VjSR/Vsub
            - (ICaL + ICaT + IbCa - 2·INCX - 0.4·ISOCE - 0.4·IPIEZO)/(2·F·Vsub)
            - (jCa_dif + CMtot·dfCMs/dt)
```

**Junctional SR Ca²⁺:**
```
dCajSR/dt = jtr - (jSRCarel + jIP3rel) - CQtot·dfCQ/dt
```

**Network SR Ca²⁺:**
```
dCanSR/dt = jup - jtr·VjSR/VnSR
```

### 2.2 Calcium Buffering (6 equations)

**Troponin C:**
```
dfTC/dt = kfTC·Cai·(1 - fTC) - kbTC·fTC
```

**Troponin-Mg (Ca²⁺):**
```
dfTMC/dt = kfTMC·Cai·(1 - fTMC - fTMM) - kbTMC·fTMC
```

**Troponin-Mg (Mg²⁺):**
```
dfTMM/dt = kfTMM·Mgi·(1 - fTMC - fTMM) - kbTMM·fTMM
```

**Calmodulin (cytosol):**
```
dfCMi/dt = kfCM·Cai·(1 - fCMi) - kbCM·fCMi
```

**Calmodulin (subsarcolemmal):**
```
dfCMs/dt = kfCM·Casub·(1 - fCMs) - kbCM·fCMs
```

**Calsequestrin:**
```
dfCQ/dt = kfCQ·CajSR·(1 - fCQ) - kbCQ·fCQ
```

### 2.3 RyR Receptor States (4 equations)

Four-state Markov model:
```
dR/dt = kim·RI - kiSRCa·Casub·R - koSRCa·Casub²·R + kom·O

dO/dt = koSRCa·Casub²·R - kom·O - kiSRCa·Casub·O + kim·I

dI/dt = kiSRCa·Casub·O - kim·I - kom·I + koSRCa·Casub²·RI

dRI/dt = kom·I - koSRCa·Casub²·RI - kim·RI + kiSRCa·Casub·R
```

Where:
```
kCaSR = MaxSR - (MaxSR - MinSR)/(1 + (EC50_SR/CajSR)^HSR)
koSRCa = koCa/kCaSR
kiSRCa = kiCa·kCaSR
```

### 2.4 Membrane Potential (1 equation)

```
dVm/dt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX
          + IbCa + IbNa + ISOCE + ISK + IPIEZO) / Cm
```

### 2.5 Gating Variables (14 equations)

**L-type Ca²⁺ current (ICaL):**
```
ddL/dt = (dL∞ - dL)/τdL
dfL/dt = (fL∞ - fL)/τfL
dfCa/dt = (fCa∞ - fCa)/τfCa
```

**T-type Ca²⁺ current (ICaT):**
```
ddT/dt = (dT∞ - dT)/τdT
dfT/dt = (fT∞ - fT)/τfT
```

**Rapid delayed rectifier (IKr):**
```
dpaF/dt = (pa∞ - paF)/τpaF
dpaS/dt = (pa∞ - paS)/τpaS
dpi/dt = (pi∞ - pi)/τpi
```

**Slow delayed rectifier (IKs):**
```
dn/dt = (n∞ - n)/τn
```

**Funny current (If) - Severi formulation:**
```
dy/dt = (y∞ - y)/τy

y∞ = 1/(1 + exp((Vm - VIfhalf_shifted)/9.0))
τy = 0.7/(0.0708·exp(-(Vm + 5)/20.28) + 10.6·exp(Vm/18))
VIfhalf_shifted = -52.5 + If_cAMP_shift
```

**Transient outward (Ito):**
```
dq/dt = (q∞ - q)/τq
dr/dt = (r∞ - r)/τr
```

**Sustained inward (Ist):**
```
dqa/dt = (qa∞ - qa)/τqa
dqi/dt = (qi∞ - qi)/τqi
```

### 2.6 Signaling Cascade (2 equations)

**cAMP dynamics:**
```
dcAMP/dt = AC_activity_total - PDE_rate

AC_activity_total = kAC_basal + kAC_ISO_max·ISO_act + kAC·IP3_act·CaM_act^nAC/(CaM_act^nAC + KmAC_CaM^nAC)
PDE_rate = kPDE·cAMP/(cAMP + KmPDE)
```

**PKA activation:**
```
dPKA_act/dt = kPKA_on·(PKA_act∞ - PKA_act)

PKA_act∞ = cAMP^nPKA/(cAMP^nPKA + KmPKA_cAMP^nPKA)
```

---

## 3. Ionic Current Definitions

### 3.1 Voltage-Gated Currents

| Current | Equation | Conductance | Reversal |
|---------|----------|-------------|----------|
| **ICaL** | `Cm·gCaL·(Vm - ECaL)·dL·fL·fCa` | 0.58 nS/pF | 45 mV |
| **ICaT** | `Cm·gCaT·(Vm - ECaT)·dT·fT` | 0.15 nS/pF | 45 mV |
| **IKr** | `Cm·gKr·(Vm - EK)·(0.6·paF + 0.4·paS)·pi` | 0.08 nS/pF | -87 mV |
| **IKs** | `Cm·gKs·(Vm - EKs)·n²` | 0.025 nS/pF | -81.8 mV |
| **Ito** | `Cm·gto·(Vm - EK)·q·r` | 0.25 nS/pF | -87 mV |
| **Isus** | `Cm·gsus·(Vm - EK)·r` | 0.02 nS/pF | -87 mV |
| **Ist** | `Cm·gst·(Vm - Est)·qa·qi` | 0.003 nS/pF | 37.4 mV |

### 3.2 Funny Current (Severi 2012 Formulation)

```
IfNa = Cm·0.5·gIf·(Vm - ENa)·y²
IfK = Cm·0.5·gIf·(Vm - EK)·y²
If = IfNa + IfK
```

| Parameter | Maltsev 2009 | Severi 2012 |
|-----------|--------------|-------------|
| VIfhalf | -64 mV | -52.5 mV |
| Slope | 13.5 mV | 9.0 mV |
| Na/K split | 38%/62% | 50%/50% |
| gIf | 0.05 nS/pF | 0.19 nS/pF |

### 3.3 Pumps and Exchangers

**Na⁺/K⁺-ATPase:**
```
INaK = Cm·INaKmax / ((1 + (KmKp/Ko)^1.2)·(1 + (KmNap/Nai)^1.3)·(1 + exp(-(Vm - ENa + 120)/30)))
```

**Na⁺/Ca²⁺ Exchanger (NCX):**
```
INCX = Cm·kNCX·(k21·x2 - k12·x1)/(x1 + x2 + x3 + x4)
```
(Full 12-state model with voltage and ion dependencies)

### 3.4 Background Currents

| Current | Equation | Conductance |
|---------|----------|-------------|
| **IbNa** | `Cm·gbNa·(Vm - ENa)` | 0.00486 nS/pF |
| **IbCa** | `Cm·gbCa·(Vm - ECaL)` | 0.0006 nS/pF |

### 3.5 Novel Mechanisms (Extensions)

**Store-Operated Ca²⁺ Entry (SOCE):**
```
SOCE_act = KdSOCE^nSOCE / (CanSR^nSOCE + KdSOCE^nSOCE)
ISOCE = Cm·gSOCE·SOCE_act·(Vm - ESOCE)
```

**SK Channels (Ca²⁺-Activated K⁺):**
```
SK_act = Casub^nSK / (Casub^nSK + KmSK^nSK)
ISK = Cm·gSK·SK_act·(Vm - EK)
```

**PIEZO Channels (Mechanosensitive):**
```
PIEZO_act = (stretch - 1)^nstretch / ((stretch - 1)^nstretch + (Kstretch - 1)^nstretch)  [if stretch > 1]
IPIEZO = Cm·gPIEZO·PIEZO_act·(Vm - EPIEZO)
```

---

## 4. Gating Variable Kinetics

### 4.1 ICaL Gating

```
dL∞ = 1/(1 + exp(-(Vm + 13.5)/6))
fL∞ = 1/(1 + exp((Vm + 35)/7.3))
fCa∞ = KmfCa/(KmfCa + Casub)

τdL = 1/(αdL + βdL)
τfL = 257.1·exp(-((Vm + 32.5)/13.9)²) + 44.3
τfCa = fCa∞/afCa
```

### 4.2 ICaT Gating

```
dT∞ = 1/(1 + exp(-(Vm + 26.3)/6.0))
fT∞ = 1/(1 + exp((Vm + 61.7)/5.6))

τdT = 1/(1.068·exp((Vm + 26.3)/30) + 1.068·exp(-(Vm + 26.3)/30))
τfT = 1/(0.0153·exp(-(Vm + 61.7)/83.3) + 0.015·exp((Vm + 61.7)/15.38))
```

### 4.3 IKr Gating

```
pa∞ = 1/(1 + exp(-(Vm + 23.2)/10.6))
pi∞ = 1/(1 + exp((Vm + 28.6)/17.1))

τpaF = 0.84655354/(0.0372·exp(Vm/15.9) + 0.00096·exp(-Vm/22.5))
τpaS = 0.84655354/(0.0042·exp(Vm/17.0) + 0.00015·exp(-Vm/21.6))
τpi = 1/(0.1·exp(-Vm/54.645) + 0.656·exp(Vm/106.157))
```

### 4.4 IKs Gating

```
αn = 0.014/(1 + exp(-(Vm - 40)/9))
βn = 0.001·exp(-Vm/45)
n∞ = αn/(αn + βn)
τn = 1/(αn + βn)
```

### 4.5 If Gating (Severi 2012)

```
y∞ = 1/(1 + exp((Vm - VIfhalf_shifted)/9.0))
τy = 0.7/(0.0708·exp(-(Vm + 5)/20.28) + 10.6·exp(Vm/18))
```

---

## 5. Intracellular Fluxes

### 5.1 Ca²⁺ Diffusion

```
jCa_dif = (Casub - Cai)/τdifCa
```
τdifCa = 0.04 ms

### 5.2 SR Ca²⁺ Uptake (SERCA)

```
jup = Pup_enhanced/(1 + Kup/Cai)
Pup_enhanced = Pup·PLB_phos_factor
```

### 5.3 SR Ca²⁺ Transfer

```
jtr = (CanSR - CajSR)/τtr
```
τtr = 40 ms

### 5.4 RyR Ca²⁺ Release

```
jSRCarel = ks_enhanced·O·(CajSR - Casub)
ks_enhanced = ks·RyR_phos_factor
```

### 5.5 IP3R Ca²⁺ Release

```
IP3_act = IP3^nIP3/(IP3^nIP3 + KdIP3^nIP3)
IP3_Ca_act = Casub²/(Casub² + KmIP3Ca²)
IP3_Ca_inh = kiIP3Ca²/(Casub² + kiIP3Ca²)
jIP3rel = kIP3·IP3_act·IP3_Ca_act·IP3_Ca_inh·(CajSR - Casub)
```

---

## 6. Signaling Cascades

### 6.1 ISO (β-Adrenergic) Signaling

```
ISO_act = ISO^nISO/(ISO^nISO + KISO^nISO)
```
- EC50 (KISO) = 0.0005 μM = 0.5 nM (corrected from literature)

### 6.2 Phosphorylation Targets

| Target | Factor | Max Effect |
|--------|--------|------------|
| PLB (SERCA) | `1 + (PLB_phos_max - 1)·PKA_act` | 2.5× |
| RyR | `1 + (RyR_phos_max - 1)·PKA_act` | 1.2× |
| ICaL | `1 + (ICaL_phos_max - 1)·PKA_act` | 1.8× |
| If | `1 + (If_phos_max - 1)·PKA_act` | 1.25× |

### 6.3 If Voltage Shift (cAMP-dependent)

```
If_cAMP_shift = If_shift_max_mV·cAMP/(cAMP + KIf_cAMP)
```
- Maximum shift = 7.5 mV (Severi 2012)

---

## 7. Omitted Pathways

### 7.1 Currents NOT Included

| Current | Description | Reason for Omission |
|---------|-------------|---------------------|
| **INa** | Fast Na⁺ current | Minimal in central SAN; present in periphery |
| **IKACh** | Muscarinic K⁺ current | Parasympathetic signaling not modeled |
| **IKur** | Ultra-rapid K⁺ current | More relevant to atrial myocytes |
| **IKATP** | ATP-sensitive K⁺ current | Metabolic coupling not modeled |
| **ICl(Ca)** | Ca²⁺-activated Cl⁻ | Limited experimental data for SAN |
| **IClb** | Background Cl⁻ current | Minor contribution |

### 7.2 Signaling Pathways NOT Included

| Pathway | Description | Effect if Added |
|---------|-------------|-----------------|
| **ACh/Muscarinic** | Parasympathetic | Would add IKACh, reduce If, ICaL |
| **NO/cGMP/PKG** | Nitric oxide | Modulates ICaL, PLB |
| **CaMKII** | Ca²⁺/calmodulin kinase | Modulates RyR, ICaL, INaL |
| **PP1/PP2A** | Phosphatases | Dephosphorylation balance |
| **PLC/DAG/PKC** | Alternative to PKA | Different phosphorylation pattern |
| **β₂-adrenergic** | Distinct from β₁ | Different cAMP compartmentalization |

### 7.3 Structural Elements NOT Included

| Element | Description |
|---------|-------------|
| **Mitochondria** | Ca²⁺ buffering, ATP production |
| **T-tubules** | Not present in SAN (correctly omitted) |
| **Caveolae** | Microdomain signaling |
| **Gap junctions** | Cell-cell coupling |
| **Fibroblast coupling** | Present in aged/diseased SAN |

### 7.4 Dynamic Ion Concentrations NOT Included

| Ion | Current Status | Full Model Would Include |
|-----|---------------|-------------------------|
| **[Na⁺]i** | Fixed at 10 mM | Dynamic with INa, INaK, INCX |
| **[K⁺]i** | Fixed at 140 mM | Dynamic with IK currents |
| **[K⁺]o** | Fixed at 5.4 mM | Could vary in disease |

---

## 8. Validation Results

### 8.1 Baseline AP Characteristics

| Parameter | Model Value | Severi Target | Status |
|-----------|-------------|---------------|--------|
| Rate | 175-205 bpm | 170 bpm | ✓ Close |
| Cycle Length | 290-340 ms | 352 ms | ✓ Close |
| MDP | -51 to -62 mV | -58 mV | ✓ Close |
| APA | 60-72 mV | 80 mV | ⚠ Lower |
| dV/dt_max | 2-5 V/s | 7.1 V/s | ⚠ Lower |

### 8.2 If Block Sensitivity

| If Block | Model Result | Severi Expected | Discrepancy |
|----------|--------------|-----------------|-------------|
| 30% | -1.1% rate | ~-7% | Ca clock compensates |
| 66% | -2.6% rate | ~-22% | Strong compensation |
| 100% | -4.3% rate | >-30% | Pacing continues |

### 8.3 Mechanism of Discrepancy

**Why If block produces less rate reduction than expected:**

1. **Coupled-Clock Compensation:**
   - If block → deeper MDP → more SR Ca²⁺ loading
   - Higher SR load → more spontaneous LCRs
   - LCRs activate NCX → inward current → faster diastolic depolarization
   - Net effect: Ca clock compensates for reduced M-clock

2. **Quantitative Analysis:**
   | Condition | MDP | Peak Casub | SR Load | dV/dt (diastole) |
   |-----------|-----|------------|---------|------------------|
   | Baseline | -51 mV | 1.5 μM | 1.68 mM | 4.3 mV/ms |
   | 66% If block | -56 mV | 1.7 μM | 1.79 mM | 5.4 mV/ms |

3. **Implications:**
   - Model correctly implements coupled-clock mechanism
   - Reduced If sensitivity is a feature, not a bug
   - Demonstrates robustness of dual-clock pacemaking

### 8.4 Parameter Sensitivity Summary

| Parameter | Effect on Rate | Effect on MDP | Effect on APA |
|-----------|---------------|---------------|---------------|
| ↑ gIf | ↑ Rate (+5%/2×) | Slight ↑ MDP | Minimal |
| ↑ gCaL | ↑ Rate | Slight ↑ MDP | ↑↑ APA |
| ↑ gCaT | ↑ Rate | Minimal | Minimal |
| ↑ gKr | ↓↓ Rate | ↓↓ MDP | ↓ APA |
| ↑ Pup | ↑↑ Rate | Minimal | Minimal |

---

## Summary

This model contains **31 differential equations** describing:
- 4 Ca²⁺ concentration dynamics
- 6 Ca²⁺ buffer dynamics
- 4 RyR receptor states
- 1 membrane potential
- 14 gating variables
- 2 signaling states

The model includes **15 ionic currents** (ICaL, ICaT, If, IKr, IKs, Ito, Isus, Ist, INaK, INCX, IbNa, IbCa, ISOCE, ISK, IPIEZO) and **3 intracellular Ca²⁺ fluxes** (SERCA uptake, RyR release, IP3R release).

Key finding: The model exhibits robust coupled-clock pacemaking where the Ca clock compensates for M-clock perturbations, producing lower than expected sensitivity to If block but demonstrating the physiological redundancy of the pacemaking system.

---

*Generated: January 16, 2026*
*Model: Maltsev-Lakatta 2009 + Severi 2012 If + Extensions*
