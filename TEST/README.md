# Maltsev-Lakatta 2009 Rabbit Sinoatrial Node Cell (SANC) Pacemaker Model

A MATLAB implementation of the mathematical model describing pacemaker activity in **rabbit** sinoatrial node cells, based on the coupled-clock theory.

## Reference

Maltsev, V.A. and E.G. Lakatta. **"Synergism of coupled subsarcolemmal Ca2+ clocks and sarcolemmal voltage clocks confers robust and flexible pacemaker function in a novel pacemaker cell model."** Am J Physiol Heart Circ Physiol, 2009. 296(3):H594-615.

---

## Background

### Species and Cell Type

This model simulates **rabbit sinoatrial node (SAN) pacemaker cells**. The parameters (cell dimensions, ion channel conductances, kinetics) are derived from experimental data in rabbit SAN preparations. Users should exercise caution when applying this model to other species (mouse, human) as significant differences exist in:
- Channel expression profiles
- Action potential morphology
- Firing rates (~3 Hz rabbit vs ~5-7 Hz mouse vs ~1 Hz human)

### Code Origin

This code was originally developed by **Danilo Scepanovic** (MIT, April 2009) based on the equations published in the online supplement of the Maltsev & Lakatta 2009 paper. The implementation was verified against the original Delphi-7 code provided by Dr. Victor Maltsev (NIH/NIA).

### Known Errata in Original Paper (corrected in this implementation)

| Error | Location | Correction |
|-------|----------|------------|
| Faraday's constant `F` undefined | Parameters section | Added F = 96485 C/mol |
| `Vup` in dCai/dt equation | Ca²⁺ dynamics | Changed to `VnSR` |
| Variable `V` used instead of `Vm` | ICaL section (4 instances) | Changed to `Vm` |

---

## File Structure

| File | Description |
|------|-------------|
| `runMaltsev.m` | Main driver script - sets parameters and runs simulation |
| `Maltsev2009ODE.m` | ODE function containing the 29 differential equations |

### How the Files Work Together

```
runMaltsev.m                          Maltsev2009ODE.m
┌─────────────────────┐               ┌─────────────────────┐
│ 1. Define params    │               │                     │
│ 2. Set initial y0   │──────────────▶│ Receives: t, y0, x  │
│ 3. Call ode15s()    │               │ (params struct)     │
│                     │◀──────────────│ Returns: dy0dt      │
│ 4. Analyze results  │               │ (29 derivatives)    │
└─────────────────────┘               └─────────────────────┘
```

---

## Model Overview

### The Coupled-Clock Hypothesis

This model implements the **coupled-clock theory** of cardiac pacemaking:

1. **Membrane Clock (M-clock)**: Voltage-gated ion channels on the cell surface
2. **Ca²⁺ Clock (Ca-clock)**: Rhythmic Ca²⁺ release from the sarcoplasmic reticulum

The two clocks are coupled via:
- **NCX (Na⁺/Ca²⁺ exchanger)**: SR Ca²⁺ release → ↑subsarcolemmal Ca²⁺ → inward INCX → membrane depolarization
- **Ca²⁺-dependent channel modulation**: ICaL inactivation, potential Ca²⁺-activated currents

### Ion Currents in the Model

#### Functional Classification

| Function | Currents | Description |
|----------|----------|-------------|
| **Diastolic depolarization** | If, ICaT, INCX, Ist | Drive membrane toward threshold |
| **Action potential upstroke** | ICaL | Rapid depolarization phase |
| **Repolarization** | IKr, IKs, Ito, Isus | Return membrane to MDP |
| **Ion homeostasis** | INaK | Maintains Na⁺/K⁺ gradients |
| **Background/leak** | IbNa, IbCa | Resting membrane conductance |

#### Current Descriptions

| Current | Type | Ion(s) | Role |
|---------|------|--------|------|
| **ICaL** | Voltage-gated | Ca²⁺ | L-type Ca²⁺ current; AP upstroke |
| **ICaT** | Voltage-gated | Ca²⁺ | T-type Ca²⁺ current; late diastolic depolarization |
| **IKr** | Voltage-gated | K⁺ | Rapid delayed rectifier; repolarization |
| **IKs** | Voltage-gated | K⁺ | Slow delayed rectifier; repolarization |
| **Ito** | Voltage-gated | K⁺ | Transient outward; early repolarization |
| **Isus** | Voltage-gated | K⁺ | Sustained outward; repolarization |
| **If** | Voltage-gated | Na⁺/K⁺ | "Funny" current; primary diastolic depolarization driver |
| **Ist** | Voltage-gated | Na⁺ | Sustained inward; diastolic depolarization |
| **INCX** | Transporter | Na⁺/Ca²⁺ | Electrogenic exchanger; couples Ca²⁺ clock to membrane |
| **INaK** | Pump | Na⁺/K⁺ | Electrogenic pump; maintains gradients |
| **IbNa** | Leak | Na⁺ | Background sodium conductance |
| **IbCa** | Leak | Ca²⁺ | Background calcium conductance |

---

## The 29 State Variables

Based on Table 1 from the paper:

| Index | Variable | Description | Units |
|-------|----------|-------------|-------|
| 1 | `Cai` | Intracellular Ca²⁺ concentration | mM |
| 2 | `Casub` | Subsarcolemmal Ca²⁺ concentration | mM |
| 3 | `CajSR` | Junctional SR Ca²⁺ concentration | mM |
| 4 | `CanSR` | Network SR Ca²⁺ concentration | mM |
| 5 | `fTC` | Troponin-Ca buffer fraction | - |
| 6 | `fTMC` | Troponin-Mg (Ca-bound) fraction | - |
| 7 | `fTMM` | Troponin-Mg (Mg-bound) fraction | - |
| 8 | `fCMi` | Calmodulin-Ca fraction (bulk) | - |
| 9 | `fCMs` | Calmodulin-Ca fraction (submembrane) | - |
| 10 | `fCQ` | Calsequestrin-Ca fraction | - |
| 11 | `R` | RyR resting state | - |
| 12 | `O` | RyR open state | - |
| 13 | `I` | RyR inactivated state | - |
| 14 | `RI` | RyR resting-inactivated state | - |
| 15 | `Vm` | Membrane potential | mV |
| 16 | `dL` | ICaL activation gate | - |
| 17 | `fL` | ICaL voltage inactivation gate | - |
| 18 | `fCa` | ICaL Ca²⁺ inactivation gate | - |
| 19 | `paF` | IKr fast activation gate | - |
| 20 | `paS` | IKr slow activation gate | - |
| 21 | `pi` | IKr inactivation gate | - |
| 22 | `n` | IKs activation gate | - |
| 23 | `y` | If activation gate | - |
| 24 | `dT` | ICaT activation gate | - |
| 25 | `fT` | ICaT inactivation gate | - |
| 26 | `q` | Ito inactivation gate | - |
| 27 | `r` | Ito/Isus activation gate | - |
| 28 | `qa` | Ist activation gate | - |
| 29 | `qi` | Ist inactivation gate | - |

---

## Running the Model

### Basic Simulation

```matlab
% Run the simulation (5 seconds of activity)
runMaltsev

% Results are stored in:
%   t - time vector (ms)
%   y - state variables matrix (Nx29)
```

### Plotting Action Potentials

```matlab
runMaltsev
figure;
plot(t, y(:,15), 'LineWidth', 1.5);
xlabel('Time (ms)');
ylabel('Membrane Potential (mV)');
title('Rabbit SAN Pacemaker Action Potentials');
ylim([-70 40]);
```

### Expected Output

```
     Vm (mV)
      40 ┤    ╭─╮      ╭─╮      ╭─╮
      20 ┤   ╱   ╲    ╱   ╲    ╱   ╲
       0 ┤  │     │  │     │  │     │
     -20 ┤  │     │  │     │  │     │
     -40 ┤ ╱       ╲╱       ╲╱       ╲
     -60 ┤╱   DD    ╲   DD   ╲   DD   ╲
         └────────────────────────────────
              0    300   600   900  (ms)
         
         DD = Diastolic Depolarization
         Cycle length ≈ 330 ms (~180 bpm)
```

### Initial Conditions

Two sets are provided:

| Variable | `y0` (converges in 1-2 beats) | `y0SS` (steady state) |
|----------|-------------------------------|----------------------|
| Use case | General simulations | Parameter sensitivity studies |
| Advantage | Robust starting point | No transient warm-up needed |

```matlab
% To use steady-state initial conditions:
[t,y] = ode15s(@(t,y) Maltsev2009ODE(t,y,params), [0 5000], y0SS);
```

### Why ode15s?

The system is **stiff** (fast gating kinetics + slow Ca²⁺ dynamics), so `ode15s` (implicit stiff solver) provides 10-100x speedup over `ode45`.

---

## Adding New Ion Channels

### General Procedure

1. **Add parameters** in `runMaltsev.m`
2. **Add state variables** (if gating variables needed) in `runMaltsev.m`
3. **Compute current** in `Maltsev2009ODE.m`
4. **Add to dVm/dt equation** in `Maltsev2009ODE.m`
5. **Add derivatives** for new gating variables in `Maltsev2009ODE.m`

### Template: Adding a New Current

#### Step 1: Parameters (`runMaltsev.m`)

```matlab
% Add after line ~56 (Ion Channel Conductances section)
gNewChan = 0.05;      % Conductance (nS/pF)
ENewChan = -20;       % Reversal potential (mV)
% Add any kinetic parameters
VhalfNew = -30;       % Half-activation voltage (mV)
kNew = 10;            % Slope factor (mV)

% Add to params struct (around line 114)
params = struct(...
    ... % existing parameters
    'gNewChan', gNewChan, 'ENewChan', ENewChan, ...
    'VhalfNew', VhalfNew, 'kNew', kNew);
```

#### Step 2: State Variables (`runMaltsev.m`)

```matlab
% If your channel has gating variables, extend y0:
y0 = [... % existing 29 values
    0.0;...   % y0(30) - new activation gate m
    1.0];     % y0(31) - new inactivation gate h
```

#### Step 3: Current Calculation (`Maltsev2009ODE.m`)

```matlab
% Extract new state variables (after line ~51)
mNew = y0(30);
hNew = y0(31);

% Compute current (add after existing currents, ~line 170)
% =====================================================
% NEW CHANNEL CURRENT (pA)
% =====================================================
INewChan = x.Cm * x.gNewChan * (Vm - x.ENewChan) * mNew * hNew;

% Gating kinetics
mNewInf = 1 / (1 + exp(-(Vm - x.VhalfNew) / x.kNew));
taumNew = 10;  % Time constant (ms)
dmNewdt = (mNewInf - mNew) / taumNew;

hNewInf = 1 / (1 + exp((Vm + 60) / 10));
tauhNew = 100;
dhNewdt = (hNewInf - hNew) / tauhNew;
```

#### Step 4: Add to Membrane Equation

```matlab
% Modify dVmdt (around line 200)
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus ...
         + INaK + INCX + IbCa + IbNa + INewChan) / x.Cm;
```

#### Step 5: Add Derivatives to Output

```matlab
% Extend dy0dt vector
dy0dt = zeros(31, 1);  % Was 29, now 31
% ... existing derivatives ...
dy0dt(30) = dmNewdt;
dy0dt(31) = dhNewdt;
```

---

## Candidate Ion Channels for Model Extension

### Priority-Ranked Recommendations

Based on physiological importance and data availability for **rabbit SAN**:

| Priority | Channel | Rationale |
|----------|---------|-----------|
| **1** | IKACh | Essential for parasympathetic modulation; classic rabbit data |
| **2** | If (Severi update) | Current formulation has known issues; well-validated fix |
| **3** | TRPM4 | Direct Ca²⁺-membrane coupling; contributes to diastolic depolarization |
| **4** | SK1-3 (ISK) | Well-characterized Ca²⁺-activated K⁺ channels |
| **5** | Cav1.3 update | SAN-specific L-type isoform with different kinetics |
| **6** | SK4/IKCa | Recently identified; critical for MDP |
| **7** | INa | Fast Na⁺ current; important for SAN periphery |
| **8** | IKATP | Metabolic sensing; relevant for hypoxia studies |
| **9** | TRPC/SOCE | Store-operated Ca²⁺ entry; complex implementation |

---

### 1. IKACh — Acetylcholine-Activated Potassium Current

**Why Priority #1**: Parasympathetic (vagal) modulation of heart rate is mediated primarily through IKACh. This is the most physiologically important missing current for studying autonomic regulation.

#### Biological Role
- Activated by muscarinic M2 receptors via Gβγ subunits
- Causes membrane hyperpolarization → slows firing rate
- Mediates beat-to-beat heart rate variability

#### Electrophysiological Parameters (Rabbit SAN)

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Max conductance | 0.6-1.0 nS (whole-cell) | Noma & Trautwein, 1978 |
| Single-channel conductance | 35-45 pS | Sakmann et al., 1983 |
| ACh EC50 | ~0.1-0.3 μM | DiFrancesco et al., 1989 |
| Reversal potential | EK (~-85 mV) | K⁺ selective |
| Rectification | Strong inward rectifier | Characteristic of GIRK |

#### Mathematical Formulation

```matlab
%% IKACh - Acetylcholine-Activated K+ Current (pA)
% Inward rectifier activated by muscarinic receptor stimulation

% ACh concentration-dependent activation (Hill equation)
aACh = x.ACh^x.nACh / (x.ACh^x.nACh + x.KdACh^x.nACh);

% Inward rectification (Boltzmann)
rectKACh = 1 / (1 + exp((Vm - x.EK + 20) / 20));

% Current
IKACh = x.Cm * x.gKACh * aACh * rectKACh * (Vm - x.EK);

% Parameters:
% gKACh = 0.02-0.04 nS/pF (maximal, fully activated)
% KdACh = 0.0001 mM (0.1 μM)
% nACh = 1.5-2.0 (Hill coefficient)
% ACh = 0 to 0.001 mM (0 to 1 μM, model input)
```

#### Key References
- Noma & Trautwein (1978) Pflügers Arch 377:193-200
- DiFrancesco et al. (1989) J Physiol 417:315-334
- Sakmann et al. (1983) Nature 303:250-253

---

### 2. If Update — Severi 2012 Formulation

**Why Priority #2**: The original Maltsev If formulation has known limitations. The Severi et al. (2012) model provides a more accurate representation validated against ivabradine data.

#### Key Improvements

| Parameter | Maltsev 2009 | Severi 2012 |
|-----------|--------------|-------------|
| V1/2 (half-activation) | Variable | -64 mV |
| Slope factor | Variable | 13.5 mV |
| Ivabradine response | Not validated | 22% rate reduction |
| Isoprenaline response | Not validated | 28% rate increase |

#### Updated Formulation

```matlab
%% If - Updated "Funny" Current (Severi 2012)
% Improved kinetics validated against drug responses

% Steady-state activation (more depolarized than original)
yInf = 1 / (1 + exp((Vm + 64) / 13.5));

% Time constant (voltage-dependent)
tauy = 1 / (0.00035 * exp(-Vm/14.5) + 0.00028 * exp(Vm/9.0));

% Na+ and K+ components (If is non-selective)
IfNa = x.Cm * 0.3833 * x.gIf * (Vm - x.ENa) * y^2;
IfK = x.Cm * 0.6167 * x.gIf * (Vm - x.EK) * y^2;
If = IfNa + IfK;
```

#### Key Reference
- Severi et al. (2012) J Physiol 590:4483-4499

---

### 3. TRPM4 — Ca²⁺-Activated Nonselective Cation Current

**Why Priority #3**: TRPM4 provides a direct link between subsarcolemmal Ca²⁺ and membrane depolarization, complementing the NCX pathway. It contributes to diastolic depolarization and may be important in arrhythmogenesis.

#### Biological Role
- Activated by intracellular Ca²⁺ (but impermeable to Ca²⁺)
- Conducts Na⁺ and K⁺ equally → depolarizing at negative potentials
- May protect against excessive bradycardia

#### Electrophysiological Parameters (Mouse SAN — Limited Rabbit Data)

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | 20.9 ± 0.5 pS | Demion et al., 2007 |
| Ca²⁺ EC50 (whole-cell) | 0.4-80 μM | Variable |
| Ca²⁺ EC50 (excised patch) | 100-500 μM | After desensitization |
| Reversal potential | ~0 mV | Nonselective cation |
| Hill coefficient | 1-2 | Ca²⁺ activation |
| Voltage dependence | Outward rectification | Native channels |
| Blockers | 9-phenanthrol, glibenclamide | Pharmacological tools |

#### Functional Effect
- 9-phenanthrol (TRPM4 blocker) reduces firing rate by up to 62%
- Reduces diastolic depolarization slope in rabbit SAN
- TRPM4 knockout mice show more sinus pauses

#### Mathematical Formulation

```matlab
%% TRPM4 - Ca2+-Activated Nonselective Cation Current (pA)
% Based on Demion et al. 2007, Hof et al. 2013

% Ca2+ activation (Hill equation using subsarcolemmal Ca2+)
TRPM4_Ca_act = Casub^x.nTRPM4 / (Casub^x.nTRPM4 + x.KmTRPM4^x.nTRPM4);

% Voltage dependence (outward rectification observed in native channels)
TRPM4_V_act = 1 / (1 + exp(-(Vm + 40) / 20));

% Current (reversal ~0 mV for nonselective cation)
ITRPM4 = x.Cm * x.gTRPM4 * Vm * TRPM4_Ca_act * TRPM4_V_act;

% Parameters:
% gTRPM4 = 0.01-0.05 nS/pF (needs tuning - limited whole-cell data)
% KmTRPM4 = 0.001-0.01 mM (1-10 μM, whole-cell estimate)
% nTRPM4 = 2 (Hill coefficient)
```

#### Key References
- Demion et al. (2007) Cardiovasc Res 73:531-538
- Hof et al. (2013) Heart Rhythm 10:1683-1689
- Guinamard et al. (2015) Cardiovasc Res 108:21-30

#### ⚠️ Parameter Uncertainty
Most TRPM4 data comes from **mouse** SAN. Rabbit-specific parameters are limited. The maximal conductance (gTRPM4) should be tuned to reproduce the ~62% rate reduction seen with 9-phenanthrol block.

---

### 4. ISK (SK1-3) — Small-Conductance Ca²⁺-Activated K⁺ Current

**Why Priority #4**: SK channels (KCNN1-3) are well-characterized Ca²⁺-activated K⁺ channels that oppose TRPM4. They provide negative feedback: ↑Ca²⁺ → ↑ISK → hyperpolarization → slower firing.

#### Biological Role
- Activated by intracellular Ca²⁺ via calmodulin
- Contributes to action potential repolarization
- May regulate firing rate variability

#### Electrophysiological Parameters

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | 10-20 pS | Small conductance |
| Ca²⁺ EC50 | 0.3-0.7 μM | Via calmodulin |
| Hill coefficient | 2-4 | Cooperative binding |
| Reversal potential | EK (~-85 mV) | K⁺ selective |
| Voltage dependence | None | Ca²⁺-gated only |
| Blockers | Apamin, UCL1684 | Pharmacological tools |

#### Mathematical Formulation

```matlab
%% ISK - Small-Conductance Ca2+-Activated K+ Current (pA)
% Ca2+-activated via calmodulin, voltage-independent

% Ca2+ activation (Hill equation, n=4 for calmodulin cooperativity)
SK_act = Casub^x.nSK / (Casub^x.nSK + x.KmSK^x.nSK);

% Current (purely Ca2+-dependent, no voltage gating)
ISK = x.Cm * x.gSK * SK_act * (Vm - x.EK);

% Parameters:
% gSK = 0.005-0.02 nS/pF
% KmSK = 0.0005 mM (0.5 μM)
% nSK = 4 (Hill coefficient for calmodulin)
```

#### Key References
- Zhang et al. (2005) Am J Physiol Heart Circ Physiol 289:H1066-H1074
- Torrente et al. (2017) Heart Rhythm 14:241-252

---

### 5. Cav1.3 Update — SAN-Specific L-Type Ca²⁺ Channel

**Why Priority #5**: The SAN predominantly expresses **Cav1.3** (α1D), not the ventricular **Cav1.2** (α1C). Cav1.3 activates at more negative potentials, which is crucial for pacemaking.

#### Key Differences: Cav1.3 vs Cav1.2

| Property | Cav1.3 (SAN) | Cav1.2 (Ventricle) |
|----------|--------------|-------------------|
| Activation V1/2 | -30 to -40 mV | -15 to -20 mV |
| Activation threshold | -55 mV | -40 mV |
| Contribution to DD | Significant | Minimal |
| Knockout phenotype | Bradycardia, SAN dysfunction | Embryonic lethal |

#### Updated ICaL Formulation

```matlab
%% ICaL - L-type Ca2+ Current (Cav1.3 formulation)
% More negative activation for SAN pacemaking

% Activation (shifted ~15 mV negative vs original)
dLInf = 1 / (1 + exp(-(Vm + 28) / 6));  % Was +13.5

% Inactivation (similar to original)
fLInf = 1 / (1 + exp((Vm + 35) / 7.3));

% Current
ICaL = x.Cm * x.gCaL * (Vm - x.ECaL) * dL * fL * fCa;
```

#### Key References
- Mangoni et al. (2003) Circ Res 93:1040-1048
- Mesirca et al. (2015) Pflügers Arch 467:1635-1646

---

### 6. SK4/KCa3.1 — Intermediate-Conductance Ca²⁺-Activated K⁺ Channel

**Why Priority #6**: Recently identified as critical for cardiac pacemaking. Distinct from SK1-3.

#### Electrophysiological Parameters

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | ~20-40 pS | Intermediate |
| Ca²⁺ sensitivity | Calmodulin-mediated | Similar to SK1-3 |
| Gene | KCNN4 (chromosome 19) | Different from SK1-3 |
| Blockers | TRAM-34, clotrimazole | Selective for SK4 |

#### Mathematical Formulation

```matlab
%% SK4/IKCa - Intermediate Ca2+-Activated K+ Current (pA)
% Similar to ISK but distinct pharmacology

IKCa = x.Cm * x.gKCa * (Casub^4 / (Casub^4 + x.KdSK4^4)) * (Vm - x.EK);

% Parameters:
% gKCa = 0.005-0.02 nS/pF
% KdSK4 = 0.0003-0.0005 mM (0.3-0.5 μM)
```

#### Key References
- Haron-Khun et al. (2017) PNAS 114:E10656-E10665
- Weisbrod et al. (2013) Heart Rhythm 10:1508-1515

---

### 7. INa — Fast TTX-Sensitive Sodium Current

**Why Priority #7**: Important for action potential upstroke velocity and intranodal conduction, especially in the SAN periphery.

#### Electrophysiological Parameters (Rabbit SAN)

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Max current density | -39 ± 10 pA/pF | Honjo et al., 1996 |
| Activation V1/2 | -35 to -40 mV | Central SAN |
| Inactivation V1/2 | -65 to -75 mV | Significant overlap |
| TTX sensitivity | Block at 3 μM | Distinguish from ICaL |
| Developmental regulation | Decreases with age | Higher in neonatal |

#### Mathematical Formulation

```matlab
%% INa - Fast Sodium Current (pA)
% TTX-sensitive, contributes to upstroke in peripheral SAN

% Activation
mNaInf = 1 / (1 + exp(-(Vm + 35) / 7.0));
taumNa = 0.1;  % Fast activation (ms)

% Inactivation
hNaInf = 1 / (1 + exp((Vm + 70) / 6.0));
tauhNa = 10 + 30 / (1 + exp((Vm + 40) / 10));

% Current
INa = x.Cm * x.gNa * mNa^3 * hNa * (Vm - x.ENa);

% Parameters:
% gNa = 0.1-0.5 nS/pF (lower than ventricle)
```

#### Key References
- Honjo et al. (1996) Am J Physiol 270:H2193-H2203
- Lei et al. (2007) J Physiol 581:379-394

---

### 8. IKATP — ATP-Sensitive Potassium Current

**Why Priority #8**: Only relevant for metabolic stress studies (hypoxia, ischemia). Under normal conditions, high ATP keeps these channels closed.

#### Electrophysiological Parameters (Rabbit SAN)

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | ~50 pS | Lower than ventricle |
| ATP IC50 | 16 μM | Han et al., 1996 |
| Molecular composition | Kir6.1/SUR2B | Differs from ventricle |

#### Mathematical Formulation

```matlab
%% IKATP - ATP-Sensitive K+ Current (pA)
% Opens during metabolic stress when ATP falls

% ATP-dependent inhibition (normally closed)
fATP = 1 / (1 + (x.ATP / x.KiATP));

% Current with mild inward rectification
IKATP = x.Cm * x.gKATP * fATP * sqrt(x.Ko / 5.4) * (Vm - x.EK);

% Parameters:
% gKATP = 0.5-1.0 nS/pF (maximal)
% KiATP = 0.016 mM (16 μM)
% ATP = 5-7 mM (normal) → fATP ≈ 0.003 (negligible)
% ATP = 0.5 mM (ischemia) → fATP ≈ 0.03 (significant)
```

#### Key Reference
- Han et al. (1996) J Physiol 490:337-350

---

### 9. TRPC/SOCE — Store-Operated Ca²⁺ Entry

**Why Low Priority**: Complex implementation requiring coupling to SR Ca²⁺ store depletion. Affects Ca²⁺ handling more than direct voltage.

#### Notes
- TRPC1, TRPC3, TRPC4, TRPC6 expressed in mouse SAN
- SKF-96365 (SOCE blocker) reduces firing rate to 27% of control
- Implementation requires STIM1/Orai1 dynamics

#### Key Reference
- Ju et al. (2007) Circ Res 100:1605-1614

---

### Channels NOT Recommended for Direct Implementation

#### TRPM7

**Why Not**: TRPM7 does not contribute a direct ionic current to the action potential. Instead, it **regulates gene expression** of HCN4 (encoding If). 

To model TRPM7 effects, you would need to:
1. Add a gene expression module (slow timescale)
2. Modify gIf based on TRPM7 activity
3. This is beyond the scope of an acute electrophysiology model

If interested in TRPM7, simply reduce gIf by 30-50% to simulate knockout effects.

---

## Updated Model Comparisons

### Severi et al. 2012 Model

A refined rabbit SAN model addressing Maltsev-Lakatta limitations:

| Improvement | Details |
|-------------|---------|
| If kinetics | More depolarized activation (V1/2 = -64 mV) |
| ICaL/ICaT | Revised based on Fermini & Nathan (1991) |
| IKs | 20% increased conductance, -14 mV activation shift |
| INaK | Steeper voltage dependence |
| Validation | Reproduces ivabradine and isoprenaline responses |

**Reference**: Severi et al. (2012) J Physiol 590:4483-4499

### Fabbri et al. 2017 Model

A **human** SAN model built on the Severi framework:

**Reference**: Fabbri et al. (2017) J Physiol 595:2365-2396

---

## Troubleshooting

### Simulation Fails to Converge

- Try reducing the simulation time step: `options = odeset('MaxStep', 0.1);`
- Use `y0SS` instead of `y0` for a more stable starting point
- Check for parameter typos (especially conductances)

### No Spontaneous Activity

- Verify If conductance (gIf) is not zero
- Check that initial Vm is in the diastolic range (-60 to -65 mV)
- Ensure ICaL and ICaT conductances are appropriate

### Abnormal Action Potential Shape

- Very fast rate: Check IK conductances (may be too low)
- No repolarization: Verify IKr, IKs are implemented correctly
- Depolarized MDP: Check for excessive inward leak currents

---

## Literature Resources

### Original Model
- Maltsev & Lakatta (2009) Am J Physiol Heart Circ Physiol 296:H594-615

### Updated Models
- Severi et al. (2012) J Physiol 590:4483-4499 — Improved rabbit SAN model
- Fabbri et al. (2017) J Physiol 595:2365-2396 — Human SAN model

### Reviews
- Lakatta et al. (2010) Circ Res 106:659-673 — Coupled-clock hypothesis
- Mangoni & Bhattacharya (2008) Physiol Rev 88:919-982 — Pacemaker mechanisms
- Dobrzynski et al. (2007) Circulation 115:1921-1932 — SAN dysfunction

### TRP Channels
- Guinamard et al. (2015) Cardiovasc Res 108:21-30 — TRPM4 in heart
- Demion et al. (2007) Cardiovasc Res 73:531-538 — TRPM4 in SAN
- Inoue et al. (2019) Nat Rev Cardiol 16:148-162 — TRP channels in cardiac disease

### Potassium Channels
- Bhattacharya et al. (2018) — K⁺ channels in SAN (comprehensive review)
- Zhang et al. (2005) — SK channels in SAN

---

## License

This code was created as part of NIH official duties and is in the public domain. It shall not be commercialized in any way (per Dr. Victor Maltsev's original terms).

---

## Contact

**Original model creator**: Victor Maltsev, Ph.D. — NIH/NIA  
**MATLAB implementation**: Danilo Scepanovic — MIT (2009)  
**README updated**: 2025
