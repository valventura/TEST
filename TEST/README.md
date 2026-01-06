# Maltsev-Lakatta 2009 Sinoatrial Node Cell (SANC) Pacemaker Model

A MATLAB implementation of the mathematical model describing pacemaker activity in sinoatrial node cells, based on the coupled-clock theory.

## Reference

Maltsev, V.A. and E.G. Lakatta. **"Synergism of coupled subsarcolemmal Ca2+ clocks and sarcolemmal voltage clocks confers robust and flexible pacemaker function in a novel pacemaker cell model."** Am J Physiol Heart Circ Physiol, 2009. 296(3):H594-615.

## Background

This code was originally developed by **Danilo Scepanovic** (MIT, April 2009) based on the equations published in the online supplement of the Maltsev & Lakatta 2009 paper. The implementation was verified against the original Delphi-7 code provided by Dr. Victor Maltsev (NIH/NIA).

### Known Errata in Original Paper (corrected in this implementation)
- Variable `F` (Faraday's constant) was not defined in the "parameters" section
- The equation for `dCai/dt` should use `VnSR` instead of `Vup`
- In "L-type Ca2+ current (ICaL)" section, 4 instances of variable `V` should be `Vm`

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
│ 4. Plot results     │               │ (29 derivatives)    │
└─────────────────────┘               └─────────────────────┘
```

---

## Code Architecture

### runMaltsev.m (Parameter Setup & Simulation Runner)

This script initializes all model parameters and runs the simulation.

#### Sections:

| Lines | Section | Description |
|-------|---------|-------------|
| 9-15 | Fixed Ion Concentrations | Extracellular/intracellular ion concentrations (Ca, K, Na, Mg) |
| 17-29 | Cell Compartments | Cell geometry and volume calculations |
| 31-41 | Nernst Equation & Potentials | Equilibrium potentials for each ion |
| 43-56 | Ion Channel Conductances | Maximum conductances for all sarcolemmal currents |
| 58-77 | Current Modulation Parameters | Ca-dependent modulation, NCX parameters |
| 79-96 | Intracellular Ca Handling | SR Ca release (RyR), diffusion, uptake (SERCA) |
| 98-112 | Ca Buffering | Buffer kinetics (calmodulin, troponin, calsequestrin) |
| 114-131 | Parameter Struct | Packages all parameters into `params` struct |
| 133-192 | Initial Conditions | State variable initial values (`y0` and `y0SS`) |
| 194-195 | **Run Simulation** | Calls `ode15s` with ODE function |

### Maltsev2009ODE.m (Differential Equations)

This function computes the derivatives for all 29 state variables.

#### The 29 State Variables (Table 1 from paper):

| Index | Variable | Description |
|-------|----------|-------------|
| 1 | `Cai` | Intracellular Ca2+ concentration |
| 2 | `Casub` | Subsarcolemmal Ca2+ concentration |
| 3 | `CajSR` | Junctional SR Ca2+ concentration |
| 4 | `CanSR` | Network SR Ca2+ concentration |
| 5-10 | `fTC, fTMC, fTMM, fCMi, fCMs, fCQ` | Ca2+ buffer fractions |
| 11-14 | `R, O, I, RI` | RyR channel states |
| 15 | `Vm` | Membrane potential |
| 16-18 | `dL, fL, fCa` | L-type Ca2+ channel gating |
| 19-21 | `paF, paS, pi` | IKr gating variables |
| 22 | `n` | IKs gating variable |
| 23 | `y` | If (funny current) gating |
| 24-25 | `dT, fT` | T-type Ca2+ channel gating |
| 26-27 | `q, r` | Ito gating variables |
| 28-29 | `qa, qi` | Ist gating variables |

#### Ion Currents Computed:

| Current | Lines | Description |
|---------|-------|-------------|
| `ICaL` | 53-76 | L-type Ca2+ current |
| `ICaT` | 78-86 | T-type Ca2+ current |
| `IKr` | 88-98 | Rapid delayed rectifier K+ current |
| `IKs` | 100-107 | Slow delayed rectifier K+ current |
| `Ito` | 109-118 | Transient outward K+ current |
| `Isus` | 111 | Sustained K+ current |
| `If` | 120-127 | Hyperpolarization-activated "funny" current |
| `Ist` | 129-141 | Sustained inward current |
| `IbNa` | 143-144 | Na+ background current |
| `INaK` | 146-148 | Na+/K+ pump current |
| `IbCa` | 150-151 | Ca2+ background current |
| `INCX` | 153-169 | Na+/Ca2+ exchanger current |

---

## Running the Model

```matlab
% In MATLAB, simply run:
runMaltsev

% This simulates 5000 ms (5 seconds) of pacemaker activity
% Results are stored in:
%   t - time vector (ms)
%   y - state variables matrix (29 columns)
```

### Plotting Membrane Potential (Action Potentials)

```matlab
runMaltsev
figure;
plot(t, y(:,15));  % Column 15 is Vm
xlabel('Time (ms)');
ylabel('Membrane Potential (mV)');
title('SANC Action Potentials');
```

### Why ode15s?

The system is **stiff** (contains both fast and slow dynamics), so `ode15s` (a stiff solver) provides significant speedup over non-stiff solvers like `ode45`.

---

## Adding a New Ion Channel

To add a new ion channel to the model, you need to modify both files:

### Step 1: Add Parameters in `runMaltsev.m`

**Location: Lines 43-56** (Ion Channel Conductances section)

```matlab
% Add your new channel conductance after existing ones (around line 56)
gNewChannel = 0.05;  % Example: conductance in nS/pF
ENewChannel = -20;   % Example: reversal potential in mV

% Add to params struct (lines 114-131)
params = struct(...
    ... existing parameters ...
    'gNewChannel', gNewChannel, 'ENewChannel', ENewChannel, ...
);
```

### Step 2: Add State Variables in `runMaltsev.m`

**Location: Lines 133-162** (Initial Conditions)

If your channel has gating variables, add initial values:

```matlab
% Add after line 162, before the closing bracket
y0 = [0.0001;...  % existing 29 values
    ...
    0.5;...       % y0(30) - new gating variable m (example)
    0.5];         % y0(31) - new gating variable h (example)
```

### Step 3: Add ODEs in `Maltsev2009ODE.m`

**Location A: Lines 23-51** - Extract new state variables

```matlab
% Add after line 51:
mNew = y0(30);  % Your new activation gate
hNew = y0(31);  % Your new inactivation gate
```

**Location B: After line 141** - Compute the new current

```matlab
%% ============================================
%% NEW CHANNEL CURRENT (INewChannel) (pA)
%% ============================================
% Add around line 142 (after Ist, before IbNa)

INewChannel = x.Cm * x.gNewChannel * (Vm - x.ENewChannel) * mNew * hNew;

% Gating kinetics
mNewInf = 1 / (1 + exp(-(Vm + 30)/10));  % Example steady-state
hNewInf = 1 / (1 + exp((Vm + 60)/10));
taumNew = 5;    % ms, example time constant
tauhNew = 100;  % ms, example time constant

dmNewdt = (mNewInf - mNew) / taumNew;
dhNewdt = (hNewInf - hNew) / tauhNew;
```

**Location C: Line 202** - Add current to membrane potential equation

```matlab
% Modify dVmdt to include your new current:
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa + INewChannel) / x.Cm;
%                                                                                      ^^^^^^^^^^^^ ADD HERE
```

**Location D: Lines 205-235** - Update output vector size and add derivatives

```matlab
% Change line 205 from:
dy0dt = zeros(29,1);
% To:
dy0dt = zeros(31,1);  % Now 31 ODEs

% Add at the end (after line 235):
dy0dt(30) = dmNewdt;
dy0dt(31) = dhNewdt;
```

### Summary: Locations for Adding New Channels

| What to Add | File | Line Numbers |
|-------------|------|--------------|
| Conductance & reversal potential | `runMaltsev.m` | ~43-56 |
| Add to params struct | `runMaltsev.m` | 114-131 |
| Initial conditions for gates | `runMaltsev.m` | 133-162 |
| Extract state variables | `Maltsev2009ODE.m` | 23-51 |
| Current equation & gating | `Maltsev2009ODE.m` | ~142 (after Ist) |
| Add to dVmdt equation | `Maltsev2009ODE.m` | 202 |
| Expand dy0dt vector | `Maltsev2009ODE.m` | 205 |
| Add derivative outputs | `Maltsev2009ODE.m` | 230-235 |

---

## Model Physics Summary

The model implements the **coupled-clock theory** of cardiac pacemaking:

1. **Membrane Clock (M-clock)**: Voltage-gated ion channels generate the action potential
2. **Ca2+ Clock**: Rhythmic Ca2+ releases from the sarcoplasmic reticulum via RyRs

These two clocks are coupled through:
- Ca2+-activated currents (ICaL inactivation via fCa)
- Na+/Ca2+ exchanger (INCX)
- SR Ca2+ cycling

---

## Potential Model Improvements

The Maltsev-Lakatta 2009 model, while comprehensive, does not include several ion channels that have since been identified in rabbit sinoatrial node cells. Below is a literature review of channels that could be added to improve biological plausibility.

### Known Limitations of the Current Model

1. **If Current Kinetics**: The Severi et al. (2012) model noted that If deactivation in the Maltsev-Lakatta model is faster than experimental data suggests, potentially underestimating If during diastolic depolarization ([Severi et al., 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3477753/)).

2. **Missing Autonomic Modulation**: The model lacks acetylcholine-activated (IKACh) and adrenergic-modulated currents for heart rate regulation.

3. **Missing TRP Channels**: Transient Receptor Potential channels are expressed in sinoatrial node but not included.

---

### Candidate Channels for Addition

#### 1. TRPM4 - Ca2+-Activated Nonselective Cation Channel

**Biological Relevance**: TRPM4 is expressed in sinoatrial node cells and contributes to diastolic depolarization. Application of 9-phenanthrol (TRPM4 inhibitor) reduces diastolic depolarization slope in rabbit SAN cells ([Hof et al., 2013](https://pubmed.ncbi.nlm.nih.gov/23954346/)).

**Electrophysiological Parameters** (from mouse SAN and expression studies):

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | 20-25 pS | [Guinamard et al., 2006](https://academic.oup.com/cardiovascres/article/73/3/531/368578) |
| Ion selectivity | Na+ ≈ K+ >> Ca2+ (Ca2+-impermeable) | [Guinamard et al., 2010](https://journals.physiology.org/doi/full/10.1152/physiol.00004.2010) |
| Reversal potential | ~0 to +16 mV | [Mathar et al., 2014](https://www.sciencedirect.com/science/article/pii/S0006295212004194) |
| V1/2 (half-activation) | +38 mV | [Nilius et al., 2003](https://www.sciencedirect.com/science/article/pii/S0021925820841143) |
| Slope factor | 30 mV (apparent gating charge ~0.67) | [Nilius et al., 2003](https://www.sciencedirect.com/science/article/pii/S0021925820841143) |
| Ca2+ sensitivity (Kd) | ~500 nM (submicromolar activation) | [Guinamard et al., 2010](https://journals.physiology.org/doi/full/10.1152/physiol.00004.2010) |
| Ca2+ for full activation | 10-15 μM (subsarcolemmal) | Literature consensus |

**Proposed Mathematical Formulation**:
```matlab
% TRPM4 current - Ca2+-activated, voltage-modulated
% Activation depends on both Casub and Vm
ITRPM4 = gTRPM4 * (Vm - ETRPM4) * fCa_TRPM4 * mTRPM4;

% Ca2+-dependent activation (Hill equation)
fCa_TRPM4 = Casub^2 / (Casub^2 + KdTRPM4^2);  % KdTRPM4 ~ 0.5e-3 mM

% Voltage-dependent gating (Boltzmann)
mTRPM4_inf = 1 / (1 + exp(-(Vm - 38)/30));

% Suggested parameters:
% gTRPM4 = 0.01-0.05 nS/pF (tune to experimental data)
% ETRPM4 = 0 mV (nonselective cation)
% KdTRPM4 = 0.0005 mM (500 nM)
```

**Key References**:
- [Guinamard et al., 2007](https://academic.oup.com/cardiovascres/article/73/3/531/368578) - TRPM4 in mouse SAN cells
- [Hof et al., 2013](https://pubmed.ncbi.nlm.nih.gov/23954346/) - TRPM4 role in mammalian sinus rhythm
- [Mathar et al., 2014](https://pmc.ncbi.nlm.nih.gov/articles/PMC6025450/) - TRPM4 in cardiovascular physiology

---

#### 2. TRPM7 - Mg2+/Ca2+-Permeable Channel-Kinase

**Biological Relevance**: TRPM7 is highly expressed in embryonic myocardium and SAN. Disruption impairs cardiac automaticity via reductions in HCN4 expression and If current ([Sah et al., 2013](https://www.pnas.org/content/110/32/E3037.full)).

**Electrophysiological Parameters**:

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Permeability | Mg2+ > Ca2+ > Na+ | [Nadler et al., 2001](https://www.nature.com/articles/411590a) |
| Current-voltage relationship | Outwardly rectifying | [Zhang et al., 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3442166/) |
| Regulation | Inhibited by intracellular Mg2+ and Mg-ATP | [Demeuse et al., 2006](https://www.ncbi.nlm.nih.gov/books/NBK5307/) |
| Open probability (wild-type) | Po = 0.02 ± 0.01 | [Structural studies, 2023](https://www.nature.com/articles/s41467-023-38362-3) |

**Note**: TRPM7's primary role in SAN appears to be **indirect** - regulating HCN4 expression rather than directly contributing to pacemaker current. Adding TRPM7 may require a gene expression regulatory module.

**Key References**:
- [Sah et al., 2013](https://pmc.ncbi.nlm.nih.gov/articles/PMC3740880/) - TRPM7 required for cardiac automaticity
- [Zhang et al., 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3442166/) - TRPM7 in human atrial myocytes

---

#### 3. IKACh - Acetylcholine-Activated Potassium Current

**Biological Relevance**: Essential for parasympathetic (vagal) regulation of heart rate. Present in rabbit SAN but not included in the Maltsev-Lakatta model.

**Electrophysiological Parameters** (rabbit SAN):

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | 3.71 ± 0.48 pS | [Noma & Trautwein, 1978](https://pubmed.ncbi.nlm.nih.gov/6253873/) |
| ACh EC50 | ~10⁻⁶ M (1 μM) | [Noma & Trautwein, 1978](https://link.springer.com/article/10.1007/BF00584196) |
| ACh threshold | ~10⁻⁸ M | Voltage clamp studies |
| Relaxation time constant | 100 ms (10⁻⁸ M) to 45 ms (10⁻⁴ M) at -35 mV | [Noma & Trautwein, 1978](https://pubmed.ncbi.nlm.nih.gov/6253873/) |
| Molecular composition | Kir3.1/Kir3.4 heteromultimer | [Bhattacharya et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6207292/) |
| Rectification | Inward rectifier | Literature consensus |

**Proposed Mathematical Formulation**:
```matlab
% IKACh - Acetylcholine-activated K+ current
% Inward rectifier with ACh-dependent activation
IKACh = gKACh * aACh * (Vm - EK) / (1 + exp((Vm - EK - 20)/20));

% ACh concentration-dependent activation (Hill equation)
aACh = ACh / (ACh + KdACh);  % KdACh ~ 1e-6 M

% For autonomic studies, ACh can be a model input parameter
% Suggested: gKACh = 0.01-0.03 nS/pF
```

**Key References**:
- [Noma & Trautwein, 1978](https://link.springer.com/article/10.1007/BF00584196) - Kinetics in rabbit SA node
- [DiFrancesco et al., 1989](https://pubmed.ncbi.nlm.nih.gov/2177505/) - Pacemaking during If block

---

#### 4. SK4/KCa3.1 - Intermediate Ca2+-Activated K+ Channel

**Biological Relevance**: Recently identified as critical for cardiac pacemaking. SK4 blockers (clotrimazole, TRAM-34) cause depolarization of MDP and cessation of automaticity ([Haron-Khun et al., 2017](https://www.pnas.org/doi/10.1073/pnas.1221022110)).

**Electrophysiological Parameters**:

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | ~21 pS | [Bhattacharya et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC4722971/) |
| Ca2+ sensitivity | Calmodulin-mediated (C-terminal binding) | [Bhattacharya et al., 2018](https://www.nature.com/articles/aps2015135) |
| Voltage dependence | Minimal (not voltage-gated) | Literature consensus |
| Gene | KCNN4 (chromosome 19q13.2) | [Bhattacharya et al., 2016](https://pmc.ncbi.nlm.nih.gov/articles/PMC4722971/) |
| Blockers | Clotrimazole, TRAM-34 | Pharmacological studies |

**Proposed Mathematical Formulation**:
```matlab
% SK4/IKCa - Ca2+-activated K+ current
% Voltage-independent, Ca2+-dependent via calmodulin
IKCa = gKCa * fCa_SK4 * (Vm - EK);

% Ca2+-dependent activation (Hill equation, n=4 for calmodulin)
fCa_SK4 = Cai^4 / (Cai^4 + KdSK4^4);  % KdSK4 ~ 0.3-0.5 μM

% Suggested: gKCa = 0.005-0.02 nS/pF
```

**Key References**:
- [Haron-Khun et al., 2017](https://www.pnas.org/doi/10.1073/pnas.1221022110) - SK4 in hESC-derived pacemaker cells
- [Bhattacharya et al., 2016](https://www.nature.com/articles/aps2015135) - SK4 role in cardiac pacemaker

---

#### 5. IKATP - ATP-Sensitive Potassium Current

**Biological Relevance**: Expressed in rabbit SAN with unique properties (distinct isoform). Important for metabolic sensing and response to hypoxia ([Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/)).

**Electrophysiological Parameters** (rabbit SAN):

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Single-channel conductance | ~50 pS (vs. 80 pS in ventricle) | [Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/) |
| ATP IC50 | 16 μM | [Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/) |
| Hill coefficient | ~1 | [Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/) |
| Molecular composition | Kir6.1/SUR2B (differs from ventricular Kir6.2/SUR2A) | [Aziz et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC5995522/) |
| Blockers | Glibenclamide | Pharmacological studies |
| Openers | Pinacidil, cromakalim | [Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/) |

**Proposed Mathematical Formulation**:
```matlab
% IKATP - ATP-sensitive K+ current
% Inward rectifier modulated by ATP/ADP ratio
IKATP = gKATP * fATP * (Vm - EK) * sqrt(Ko/5.4);

% ATP-dependent inhibition
fATP = 1 / (1 + (ATP/KiATP));  % KiATP ~ 0.016 mM (16 μM)

% Under normal conditions, ATP ~ 5-7 mM, so fATP is very small
% Channel opens during metabolic stress (hypoxia, ischemia)
```

**Key References**:
- [Han et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8821133/) - KATP in rabbit SA node
- [Aziz et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC5995522/) - KATP in SAN hypoxia adaptation

---

#### 6. TRPC Channels - Store-Operated/Receptor-Operated Ca2+ Entry

**Biological Relevance**: TRPC1, TRPC3, TRPC4, and TRPC6 are expressed in mouse SAN. May contribute to store-operated Ca2+ entry (SOCE) affecting pacemaker rate ([Ju et al., 2007](https://www.ahajournals.org/doi/full/10.1161/CIRCRESAHA.107.152181)).

**Electrophysiological Parameters**:

| Parameter | Value | Reference |
|-----------|-------|-----------|
| TRPC3 (dominant isoform) | Nonselective cation | [Eder & Bhattacharya, 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7052113/) |
| SOCE inhibition by SKF-96365 | 65% of Ca2+ influx blocked | [Ju et al., 2007](https://www.ahajournals.org/doi/full/10.1161/CIRCRESAHA.107.152181) |
| Rate reduction by SKF-96365 | To 27% of control | [Ju et al., 2007](https://www.ahajournals.org/doi/full/10.1161/CIRCRESAHA.107.152181) |
| Activation | Store depletion (STIM1/Orai1) or DAG (TRPC3/6) | [Liu et al., 2015](https://www.frontiersin.org/journals/physiology/articles/10.3389/fphys.2015.00069/full) |

**Note**: TRPC channel modeling is complex due to the interplay between STIM1, Orai1, and SR Ca2+ store depletion.

**Key References**:
- [Ju et al., 2007](https://www.ahajournals.org/doi/full/10.1161/CIRCRESAHA.107.152181) - SOCE and TRPC in mouse SAN
- [Ju et al., 2015](https://www.frontiersin.org/journals/physiology/articles/10.3389/fphys.2015.00086/full) - TRPC3 in sinoatrial arrhythmias

---

#### 7. INa (Fast TTX-Sensitive Sodium Current)

**Biological Relevance**: Present in newborn rabbit SAN cells but decreases with development. Contributes to automaticity in peripheral SAN cells ([Bhattacharya et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6207292/)).

**Electrophysiological Parameters** (rabbit SAN):

| Parameter | Value | Reference |
|-----------|-------|-----------|
| Max current density | -39 ± 10 pA/pF at -29 mV (22-24°C) | [Bhattacharya et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8764263/) |
| Max conductance | 0.9 ± 0.2 nS/pF (1.6 mS/cm²) | [Bhattacharya et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8764263/) |
| Inactivation V1/2 | ~-40 to -50 mV | [Lei et al., 2007](https://pmc.ncbi.nlm.nih.gov/articles/PMC1158857/) |
| TTX sensitivity | Block at 3 μM TTX | [Lei et al., 2007](https://pmc.ncbi.nlm.nih.gov/articles/PMC1158857/) |
| Developmental regulation | Decreases with age | [Lei et al., 2007](https://pubmed.ncbi.nlm.nih.gov/8730579/) |

**Note**: The current model lacks fast INa. It may be important for modeling the SAN periphery or neonatal pacemaker cells.

**Key References**:
- [Bhattacharya et al., 1996](https://pubmed.ncbi.nlm.nih.gov/8764263/) - TTX-sensitive INa in rabbit SAN
- [Lei et al., 2007](https://pmc.ncbi.nlm.nih.gov/articles/PMC1158857/) - INa in newborn rabbit SAN

---

### Updated Models to Consider

#### Severi et al. 2012 Model

An updated rabbit SAN model that addresses limitations of the Maltsev-Lakatta model:

**Key Improvements**:
- Reformulated If with more depolarized activation (V1/2 ~ -64 mV)
- Revised ICaL and ICaT based on Fermini & Nathan (1991)
- IKs conductance increased by 20%, activation shifted -14 mV
- INaK with steeper voltage dependence
- Accurately reproduces ivabradine (22% rate reduction) and isoprenaline (28% rate increase) effects

**Reference**: [Severi et al., 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3477753/)

#### Fabbri et al. 2017 Model

A human SAN model built on the Severi framework:

**Reference**: [Fabbri et al., 2017](https://pmc.ncbi.nlm.nih.gov/articles/PMC5374121/)

---

### Implementation Priority Recommendations

For improving biological plausibility of the rabbit SAN model:

| Priority | Channel | Rationale |
|----------|---------|-----------|
| 1 | **TRPM4** | Direct contribution to diastolic depolarization; well-characterized |
| 2 | **IKACh** | Essential for parasympathetic modulation; classic rabbit SAN data available |
| 3 | **SK4/IKCa** | Recently identified as critical for pacemaking; provides MDP driving force |
| 4 | **IKATP** | Metabolic sensing; rabbit-specific data available |
| 5 | **If update** | Adopt Severi formulation for more accurate kinetics |
| 6 | **INa** | For peripheral SAN or developmental studies |
| 7 | **TRPC/SOCE** | Complex implementation; requires SR store-depletion coupling |
| 8 | **TRPM7** | Indirect effect via gene regulation; requires expression module |

---

### Literature Resources

**Reviews**:
- [Bhattacharya et al., 2018](https://pmc.ncbi.nlm.nih.gov/articles/PMC6207292/) - Potassium channels in the sinoatrial node
- [Guinamard et al., 2010](https://journals.physiology.org/doi/full/10.1152/physiol.00004.2010) - TRPM4 physiological roles
- [Bhattacharya et al., 2016](https://www.nature.com/articles/aps2015135) - SK4 in cardiac pacemaker
- [Eder & Bhattacharya, 2020](https://pmc.ncbi.nlm.nih.gov/articles/PMC7052113/) - TRPC channels in heart

**TRP Channels in Heart**:
- [Inoue et al., 2019](https://www.nature.com/articles/s41569-018-0145-2) - TRP channels in cardiac health and disease
- [Yue et al., 2015](https://pmc.ncbi.nlm.nih.gov/articles/PMC4312948/) - Role of TRP channels in cardiovascular system

---

## License

This code was created as part of NIH official duties and is in the public domain. It shall not be commercialized in any way (per Dr. Victor Maltsev's original terms).

## Contact

Original model creator: Victor Maltsev, Ph.D. - NIH/NIA
MATLAB implementation: Danilo Scepanovic - MIT (2009)
