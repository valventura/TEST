# Maltsev-Lakatta 2009 Model: Fixes & Implementation Plan

## Document Purpose

This document provides:
1. **Summary of all fixes** made to the original README
2. **Detailed implementation plan** for extending the model with new ion channels
3. **Step-by-step instructions** for Claude Code to execute the implementation

---

# Part 1: Summary of Fixes to Original README

## 1.1 Critical Fixes

### Fix 1: Species Identification (HIGH PRIORITY)

**Problem**: Original README never stated the model species.

**Fix**: 
- Added "Rabbit" to title
- Added dedicated "Species and Cell Type" section
- Added warnings about applying rabbit parameters to other species

**Why It Matters**: Parameters differ significantly between species (mouse fires at 5-7 Hz, rabbit at ~3 Hz, human at ~1 Hz). Users must know the model's scope.

---

### Fix 2: TRPM4 Parameters Missing (HIGH PRIORITY)

**Problem**: TRPM4 was listed as priority #1 but had no biophysical parameters.

**Fix**: Added complete parameter table from literature:

| Parameter | Value | Source |
|-----------|-------|--------|
| Single-channel conductance | 20.9 ± 0.5 pS | Demion et al., 2007 |
| Ca²⁺ EC50 (whole-cell) | 0.4-80 μM | Variable |
| Ca²⁺ EC50 (excised patch) | 100-500 μM | After desensitization |
| Reversal potential | ~0 mV | Nonselective cation |
| Hill coefficient | 1-2 | Ca²⁺ activation |

**Added Warning**: Most TRPM4 data comes from mouse SAN; rabbit-specific data is limited.

---

### Fix 3: TRPM4 Mathematical Formulation Missing (HIGH PRIORITY)

**Problem**: Other channels had code examples; TRPM4 did not.

**Fix**: Added complete MATLAB formulation:

```matlab
% Ca2+ activation (Hill equation using subsarcolemmal Ca2+)
TRPM4_Ca_act = Casub^x.nTRPM4 / (Casub^x.nTRPM4 + x.KmTRPM4^x.nTRPM4);

% Voltage dependence (outward rectification)
TRPM4_V_act = 1 / (1 + exp(-(Vm + 40) / 20));

% Current (reversal ~0 mV)
ITRPM4 = x.Cm * x.gTRPM4 * Vm * TRPM4_Ca_act * TRPM4_V_act;
```

---

### Fix 4: Incorrect Channel Priority Order (MEDIUM PRIORITY)

**Problem**: Priority list didn't reflect physiological importance or data quality.

**Original Order**:
1. TRPM4
2. IKACh
3. SK4/IKCa
4. IKATP
5. If update
6. INa
7. TRPC/SOCE
8. TRPM7

**Corrected Order**:
1. **IKACh** — Essential for autonomic modulation; best rabbit data
2. **If update (Severi)** — Known issues with current formulation
3. **TRPM4** — Important but high parameter uncertainty
4. **ISK (SK1-3)** — *NEW* — More established than SK4
5. **Cav1.3 update** — *NEW* — SAN-specific L-type isoform
6. **SK4/IKCa** — Demoted (newer finding, less established)
7. **INa** — Important for peripheral SAN
8. **IKATP** — Only for metabolic stress studies
9. **TRPC/SOCE** — Complex implementation

**Removed**: TRPM7 (cannot be implemented as a current)

---

### Fix 5: Missing Channels (MEDIUM PRIORITY)

**Problem**: Two important channels were not mentioned.

**Added**:

#### ISK (SK1-3) — Small-Conductance Ca²⁺-Activated K⁺ Channels
- Different from SK4 (KCNN1-3 vs KCNN4)
- Better characterized in SAN literature
- Provides Ca²⁺-membrane negative feedback

#### Cav1.3 Update — SAN-Specific L-Type Ca²⁺ Channel
- SAN expresses Cav1.3 (α1D), not ventricular Cav1.2 (α1C)
- Activates ~15 mV more negative than Cav1.2
- Critical for diastolic depolarization contribution

---

### Fix 6: TRPM7 Incorrectly Listed as Implementable (MEDIUM PRIORITY)

**Problem**: TRPM7 was listed as priority #8 for implementation.

**Fix**: 
- Removed from implementation priority list
- Added explanatory section: TRPM7 regulates HCN4 gene expression, not direct current
- Added note: To simulate TRPM7 knockout, reduce gIf by 30-50%

---

## 1.2 Structural Improvements

### Fix 7: Added Functional Classification of Currents

**Problem**: Currents were listed but not organized by function.

**Added Table**:

| Function | Currents |
|----------|----------|
| Diastolic depolarization | If, ICaT, INCX, Ist |
| Action potential upstroke | ICaL |
| Repolarization | IKr, IKs, Ito, Isus |
| Ion homeostasis | INaK |
| Background/leak | IbNa, IbCa |

---

### Fix 8: Added State Variable Details

**Problem**: Variables listed without units or clear descriptions.

**Fix**: Added comprehensive table with all 29 variables, descriptions, and units.

---

### Fix 9: Added Expected Output Visualization

**Problem**: No indication of what successful output looks like.

**Added**: ASCII representation of expected action potential waveform with annotations.

---

### Fix 10: Added Troubleshooting Section

**Problem**: No guidance for common problems.

**Added**:
- Simulation fails to converge
- No spontaneous activity
- Abnormal action potential shape

---

### Fix 11: Removed Fragile Line Number References

**Problem**: Specific line numbers (e.g., "Lines 53-76") become outdated when code is modified.

**Fix**: Removed specific line numbers; used section descriptions instead.

---

### Fix 12: Added Initial Conditions Explanation

**Problem**: Two sets of initial conditions (`y0` and `y0SS`) without explanation of when to use each.

**Added**:
- `y0`: Converges to steady state in 1-2 beats; use for general simulations
- `y0SS`: Starts at steady state; use for parameter sensitivity studies

---

## 1.3 Content Enhancements

| Enhancement | Description |
|-------------|-------------|
| Coupled-clock explanation | Added section explaining the M-clock/Ca-clock hypothesis |
| Current descriptions table | Added detailed table with ion selectivity and roles |
| Why ode15s? | Expanded explanation of stiffness |
| Literature resources | Reorganized and expanded reference list |
| Updated models section | Added Severi 2012 and Fabbri 2017 comparisons |

---

# Part 2: Implementation Plan for Claude Code

## 2.1 Overview

This plan provides step-by-step instructions for Claude Code to implement the new ion channels in the Maltsev-Lakatta 2009 model.

### Implementation Order (by priority)

| Phase | Channel(s) | Complexity | Estimated Changes |
|-------|------------|------------|-------------------|
| 1 | IKACh | Low | +1 parameter set, +1 current |
| 2 | If update (Severi) | Low | Modify existing equations |
| 3 | TRPM4 | Medium | +1 parameter set, +1 current |
| 4 | ISK (SK1-3) | Low | +1 parameter set, +1 current |
| 5 | Cav1.3 update | Low | Modify existing ICaL equations |
| 6 | SK4/IKCa | Low | +1 parameter set, +1 current |
| 7 | INa | Medium | +1 parameter set, +2 state variables, +1 current |
| 8 | IKATP | Low | +1 parameter set, +1 current |

---

## 2.2 Phase 1: Implement IKACh

### Purpose
Add acetylcholine-activated potassium current for parasympathetic modulation studies.

### Step 1.1: Add Parameters to `runMaltsev.m`

**Location**: After line ~56 (Ion Channel Conductances section)

```matlab
% =====================================================
% IKACh - Acetylcholine-Activated K+ Current Parameters
% =====================================================
gKACh = 0.03;        % Max conductance (nS/pF) - fully activated
KdACh = 0.0001;      % ACh dissociation constant (mM) = 0.1 μM
nACh = 2;            % Hill coefficient
ACh = 0;             % ACh concentration (mM) - model input (0 = no vagal tone)
```

### Step 1.2: Add to params struct in `runMaltsev.m`

**Location**: Within the `params = struct(...)` definition

```matlab
params = struct(...
    ... % existing parameters
    'gKACh', gKACh, 'KdACh', KdACh, 'nACh', nACh, 'ACh', ACh, ...
    ... % continue with existing
);
```

### Step 1.3: Add Current Calculation to `Maltsev2009ODE.m`

**Location**: After Ist calculation, before IbNa (~line 142)

```matlab
% =====================================================
% Acetylcholine-Activated K+ Current (IKACh) (pA)
% =====================================================
% Activated by muscarinic M2 receptors via Gβγ subunits
% Based on Noma & Trautwein 1978, DiFrancesco et al. 1989

% ACh concentration-dependent activation (Hill equation)
if x.ACh > 0
    aACh = x.ACh^x.nACh / (x.ACh^x.nACh + x.KdACh^x.nACh);
else
    aACh = 0;
end

% Inward rectification (characteristic of GIRK channels)
rectKACh = 1 / (1 + exp((Vm - x.EK + 20) / 20));

% Current
IKACh = x.Cm * x.gKACh * aACh * rectKACh * (Vm - x.EK);
```

### Step 1.4: Add to Membrane Potential Equation

**Location**: Modify dVmdt equation

```matlab
% BEFORE:
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa) / x.Cm;

% AFTER:
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa + IKACh) / x.Cm;
```

### Step 1.5: Validation Test

```matlab
% Test script: test_IKACh.m
% Run baseline
params.ACh = 0;
[t0, y0] = ode15s(@(t,y) Maltsev2009ODE(t,y,params), [0 5000], y0);
rate0 = calculate_firing_rate(t0, y0(:,15));

% Run with ACh (vagal stimulation)
params.ACh = 0.0001;  % 0.1 μM
[t1, y1] = ode15s(@(t,y) Maltsev2009ODE(t,y,params), [0 5000], y0);
rate1 = calculate_firing_rate(t1, y1(:,15));

% Expected: rate1 < rate0 (bradycardia)
fprintf('Baseline rate: %.1f bpm\n', rate0);
fprintf('With ACh: %.1f bpm\n', rate1);
fprintf('Rate reduction: %.1f%%\n', 100*(rate0-rate1)/rate0);
```

---

## 2.3 Phase 2: Update If (Severi Formulation)

### Purpose
Improve If kinetics for more accurate drug response predictions.

### Step 2.1: Modify If Equations in `Maltsev2009ODE.m`

**Location**: Replace existing If section (~lines 120-127)

```matlab
% =====================================================
% Hyperpolarization-Activated "Funny" Current (If) (pA)
% UPDATED: Severi et al. 2012 formulation
% =====================================================

% Steady-state activation (more depolarized than original)
% Original: yInf = 1/(1+exp((Vm-x.VIfhalf)/13.5));
% Severi:
yInf = 1 / (1 + exp((Vm + 64) / 13.5));

% Time constant (improved voltage dependence)
% Original: tauy = 0.7166529/(exp(-(Vm+386.9)/45.302)+exp((Vm-73.08)/19.231));
% Severi:
tauy = 1 / (0.00035 * exp(-Vm/14.5) + 0.00028 * exp(Vm/9.0));

% Na+ and K+ components
IfNa = x.Cm * 0.3833 * x.gIf * (Vm - x.ENa) * y^2;
IfK = x.Cm * 0.6167 * x.gIf * (Vm - x.EK) * y^2;
If = IfNa + IfK;

dydt = (yInf - y) / tauy;
```

### Step 2.2: Optional - Remove VIfhalf Parameter

The Severi formulation uses a fixed half-activation of -64 mV. You can either:
- Remove `VIfhalf` from params (cleaner)
- Keep it for backward compatibility

### Step 2.3: Validation Test

```matlab
% Test: Ivabradine response
% Ivabradine blocks If by ~50% at therapeutic concentrations

% Baseline
params_baseline = params;
[t0, y0_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_baseline), [0 10000], y0SS);
rate0 = calculate_firing_rate(t0, y0_result(:,15));

% With ivabradine (simulate as 50% If block)
params_iva = params;
params_iva.gIf = params.gIf * 0.5;
[t1, y1_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_iva), [0 10000], y0SS);
rate1 = calculate_firing_rate(t1, y1_result(:,15));

% Expected: ~22% rate reduction (Severi et al. 2012 validation)
fprintf('Rate reduction with ivabradine: %.1f%%\n', 100*(rate0-rate1)/rate0);
```

---

## 2.4 Phase 3: Implement TRPM4

### Purpose
Add Ca²⁺-activated nonselective cation current for Ca²⁺-membrane coupling studies.

### Step 3.1: Add Parameters to `runMaltsev.m`

```matlab
% =====================================================
% TRPM4 - Ca2+-Activated Nonselective Cation Current Parameters
% Based on Demion et al. 2007, Hof et al. 2013
% =====================================================
gTRPM4 = 0.02;       % Max conductance (nS/pF) - TUNE THIS
KmTRPM4 = 0.005;     % Ca2+ EC50 (mM) = 5 μM (whole-cell estimate)
nTRPM4 = 2;          % Hill coefficient
% Note: Reversal potential is ~0 mV (nonselective), handled in equation
```

### Step 3.2: Add to params struct

```matlab
params = struct(...
    ... % existing
    'gTRPM4', gTRPM4, 'KmTRPM4', KmTRPM4, 'nTRPM4', nTRPM4, ...
);
```

### Step 3.3: Add Current Calculation to `Maltsev2009ODE.m`

```matlab
% =====================================================
% TRPM4 Ca2+-Activated Nonselective Cation Current (pA)
% Based on Demion et al. 2007 (mouse SAN)
% =====================================================

% Ca2+ activation (Hill equation using subsarcolemmal Ca2+)
TRPM4_Ca_act = Casub^x.nTRPM4 / (Casub^x.nTRPM4 + x.KmTRPM4^x.nTRPM4);

% Voltage dependence (outward rectification observed in native channels)
TRPM4_V_act = 1 / (1 + exp(-(Vm + 40) / 20));

% Current (reversal at 0 mV for nonselective cation channel)
% Note: Vm appears directly because Erev = 0
ITRPM4 = x.Cm * x.gTRPM4 * Vm * TRPM4_Ca_act * TRPM4_V_act;
```

### Step 3.4: Add to Membrane Potential Equation

```matlab
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa + IKACh + ITRPM4) / x.Cm;
```

### Step 3.5: Validation Test

```matlab
% Test: 9-phenanthrol response (TRPM4 block)
% Expected: ~62% rate reduction with complete block

% Baseline with TRPM4
params_baseline = params;
params_baseline.gTRPM4 = 0.02;
[t0, y0_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_baseline), [0 10000], y0SS);
rate0 = calculate_firing_rate(t0, y0_result(:,15));

% With 9-phenanthrol (TRPM4 blocked)
params_block = params;
params_block.gTRPM4 = 0;
[t1, y1_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_block), [0 10000], y0SS);
rate1 = calculate_firing_rate(t1, y1_result(:,15));

% Tune gTRPM4 until rate reduction approaches 62%
fprintf('Rate reduction with TRPM4 block: %.1f%%\n', 100*(rate0-rate1)/rate0);
```

### Step 3.6: Parameter Tuning Note

The `gTRPM4` value (0.02 nS/pF) is an initial estimate. Tune this parameter until TRPM4 block produces approximately 62% rate reduction, matching experimental data from Hof et al. 2013.

---

## 2.5 Phase 4: Implement ISK (SK1-3)

### Purpose
Add small-conductance Ca²⁺-activated K⁺ current for Ca²⁺ feedback studies.

### Step 4.1: Add Parameters to `runMaltsev.m`

```matlab
% =====================================================
% ISK - Small-Conductance Ca2+-Activated K+ Current Parameters
% Based on Zhang et al. 2005
% =====================================================
gSK = 0.01;          % Max conductance (nS/pF)
KmSK = 0.0005;       % Ca2+ EC50 (mM) = 0.5 μM
nSK = 4;             % Hill coefficient (calmodulin cooperativity)
```

### Step 4.2: Add to params struct

```matlab
params = struct(...
    ... % existing
    'gSK', gSK, 'KmSK', KmSK, 'nSK', nSK, ...
);
```

### Step 4.3: Add Current Calculation to `Maltsev2009ODE.m`

```matlab
% =====================================================
% ISK - Small-Conductance Ca2+-Activated K+ Current (pA)
% Voltage-independent, Ca2+-dependent via calmodulin
% =====================================================

% Ca2+ activation (Hill equation, n=4 for calmodulin cooperativity)
SK_act = Casub^x.nSK / (Casub^x.nSK + x.KmSK^x.nSK);

% Current (purely Ca2+-dependent, no voltage gating)
ISK = x.Cm * x.gSK * SK_act * (Vm - x.EK);
```

### Step 4.4: Add to Membrane Potential Equation

```matlab
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus + INaK + INCX + IbCa + IbNa + IKACh + ITRPM4 + ISK) / x.Cm;
```

### Step 4.5: Validation Test

```matlab
% Test: Apamin response (SK channel block)
% Expected: Rate increase and/or action potential changes

% Baseline with ISK
params_baseline = params;
[t0, y0_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_baseline), [0 10000], y0SS);
rate0 = calculate_firing_rate(t0, y0_result(:,15));

% With apamin (SK blocked)
params_block = params;
params_block.gSK = 0;
[t1, y1_result] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_block), [0 10000], y0SS);
rate1 = calculate_firing_rate(t1, y1_result(:,15));

fprintf('Rate change with SK block: %.1f%%\n', 100*(rate1-rate0)/rate0);
```

---

## 2.6 Phase 5: Update ICaL (Cav1.3 Formulation)

### Purpose
Shift ICaL activation to more negative voltages reflecting SAN Cav1.3 expression.

### Step 5.1: Modify ICaL Equations in `Maltsev2009ODE.m`

**Location**: Modify the dLInf equation in the ICaL section

```matlab
% =====================================================
% L-type Ca2+ Current (ICaL) (pA)
% UPDATED: Cav1.3 formulation for SAN
% =====================================================

% Steady-state activation (shifted ~15 mV negative for Cav1.3)
% Original: dLInf = 1/(1+exp(-(Vm+13.5)/6));
% Cav1.3:
dLInf = 1 / (1 + exp(-(Vm + 28) / 6));

% Inactivation (unchanged)
fLInf = 1 / (1 + exp((Vm + 35) / 7.3));

% Time constants may also need adjustment - see Mangoni et al. 2003
% For now, keep original time constants

% Rest of ICaL calculation unchanged
```

### Step 5.2: Validation

After this change, ICaL should contribute more to late diastolic depolarization. The model may fire faster; adjust gCaL if needed to maintain physiological rate.

---

## 2.7 Phase 6: Implement SK4/IKCa

### Purpose
Add intermediate-conductance Ca²⁺-activated K⁺ current.

### Step 6.1: Add Parameters

```matlab
% =====================================================
% SK4/IKCa - Intermediate Ca2+-Activated K+ Current Parameters
% Based on Haron-Khun et al. 2017
% =====================================================
gKCa = 0.01;         % Max conductance (nS/pF)
KdSK4 = 0.0004;      % Ca2+ EC50 (mM) = 0.4 μM
```

### Step 6.2: Add Current Calculation

```matlab
% =====================================================
% SK4/IKCa - Intermediate Ca2+-Activated K+ Current (pA)
% =====================================================

% Ca2+ activation (Hill equation, n=4)
SK4_act = Casub^4 / (Casub^4 + x.KdSK4^4);

% Current
IKCa = x.Cm * x.gKCa * SK4_act * (Vm - x.EK);
```

### Step 6.3: Add to Membrane Equation

Add `IKCa` to dVmdt.

---

## 2.8 Phase 7: Implement INa

### Purpose
Add fast sodium current for upstroke and conduction studies.

### Step 7.1: Add Parameters

```matlab
% =====================================================
% INa - Fast Sodium Current Parameters
% Based on Honjo et al. 1996
% =====================================================
gNa = 0.2;           % Max conductance (nS/pF) - lower than ventricle
```

### Step 7.2: Add State Variables to y0

```matlab
% Extend y0 from 29 to 31 elements
y0 = [... % existing 29 values
    0.01;...          % y0(30) - mNa (Na activation)
    0.9];             % y0(31) - hNa (Na inactivation)
```

### Step 7.3: Add Current Calculation with Gating

```matlab
% Extract new state variables
mNa = y0(30);
hNa = y0(31);

% =====================================================
% INa - Fast Sodium Current (pA)
% TTX-sensitive, contributes to upstroke
% =====================================================

% Activation
mNaInf = 1 / (1 + exp(-(Vm + 35) / 7.0));
taumNa = 0.05 + 0.1 / (1 + exp((Vm + 35) / 10));  % Fast (ms)

% Inactivation
hNaInf = 1 / (1 + exp((Vm + 70) / 6.0));
tauhNa = 0.5 + 10 / (1 + exp((Vm + 40) / 10));

% Current
INa = x.Cm * x.gNa * mNa^3 * hNa * (Vm - x.ENa);

% Derivatives
dmNadt = (mNaInf - mNa) / taumNa;
dhNadt = (hNaInf - hNa) / tauhNa;
```

### Step 7.4: Update dy0dt Vector

```matlab
% Extend to 31 elements
dy0dt = zeros(31, 1);
% ... existing 29 derivatives ...
dy0dt(30) = dmNadt;
dy0dt(31) = dhNadt;
```

---

## 2.9 Phase 8: Implement IKATP

### Purpose
Add ATP-sensitive K⁺ current for metabolic stress studies.

### Step 8.1: Add Parameters

```matlab
% =====================================================
% IKATP - ATP-Sensitive K+ Current Parameters
% Based on Han et al. 1996
% =====================================================
gKATP = 0.5;         % Max conductance (nS/pF)
KiATP = 0.016;       % ATP IC50 (mM) = 16 μM
ATP = 5;             % Intracellular ATP (mM) - normal conditions
```

### Step 8.2: Add Current Calculation

```matlab
% =====================================================
% IKATP - ATP-Sensitive K+ Current (pA)
% Opens during metabolic stress when ATP falls
% =====================================================

% ATP-dependent inhibition
fATP = 1 / (1 + (x.ATP / x.KiATP));

% Current with mild K+ dependence
IKATP = x.Cm * x.gKATP * fATP * sqrt(x.Ko / 5.4) * (Vm - x.EK);

% Note: At ATP = 5 mM, fATP ≈ 0.003 (essentially closed)
% At ATP = 0.5 mM (ischemia), fATP ≈ 0.03 (opens)
```

---

## 2.10 Helper Functions

### Firing Rate Calculator

Create a helper function for validation tests:

```matlab
function rate_bpm = calculate_firing_rate(t, Vm)
    % Find action potential peaks
    [~, locs] = findpeaks(Vm, 'MinPeakHeight', -20, 'MinPeakDistance', 100);
    
    if length(locs) < 2
        rate_bpm = 0;
        return;
    end
    
    % Calculate mean cycle length (ms)
    cycle_lengths = diff(t(locs));
    mean_CL = mean(cycle_lengths);
    
    % Convert to bpm
    rate_bpm = 60000 / mean_CL;
end
```

### Action Potential Analyzer

```matlab
function [MDP, APA, APD50, APD90, DDslope] = analyze_AP(t, Vm)
    % Find one complete cycle
    [pks, locs] = findpeaks(Vm, 'MinPeakHeight', -20);
    
    if length(locs) < 2
        error('Not enough action potentials');
    end
    
    % Analyze second-to-last AP (steady state)
    idx_start = locs(end-1);
    idx_end = locs(end);
    
    t_ap = t(idx_start:idx_end);
    Vm_ap = Vm(idx_start:idx_end);
    
    % Maximum Diastolic Potential
    MDP = min(Vm_ap);
    
    % Action Potential Amplitude
    APA = max(Vm_ap) - MDP;
    
    % APD50 and APD90
    V50 = MDP + 0.5 * APA;
    V90 = MDP + 0.1 * APA;
    % ... (implement crossing detection)
    
    % Diastolic Depolarization Slope
    % Find MDP location, measure slope until -40 mV
    % ... (implement slope calculation)
end
```

---

## 2.11 Testing Protocol

### Unit Tests for Each Phase

```matlab
% test_all_phases.m

fprintf('=== PHASE 1: IKACh ===\n');
test_IKACh();

fprintf('\n=== PHASE 2: If Update ===\n');
test_If_Severi();

fprintf('\n=== PHASE 3: TRPM4 ===\n');
test_TRPM4();

fprintf('\n=== PHASE 4: ISK ===\n');
test_ISK();

fprintf('\n=== PHASE 5: Cav1.3 ===\n');
test_Cav13();

fprintf('\n=== PHASE 6: SK4 ===\n');
test_SK4();

fprintf('\n=== PHASE 7: INa ===\n');
test_INa();

fprintf('\n=== PHASE 8: IKATP ===\n');
test_IKATP();

fprintf('\n=== ALL TESTS COMPLETE ===\n');
```

### Integration Test

```matlab
% test_full_model.m
% Run with all new channels and verify physiological behavior

% Expected ranges for rabbit SAN:
% - Firing rate: 150-200 bpm
% - MDP: -60 to -65 mV
% - APA: 70-90 mV
% - APD50: 50-80 ms
% - DDslope: 50-100 mV/s
```

---

## 2.12 File Checklist

After all phases, the modified files should contain:

### `runMaltsev.m` Changes

- [ ] IKACh parameters (gKACh, KdACh, nACh, ACh)
- [ ] TRPM4 parameters (gTRPM4, KmTRPM4, nTRPM4)
- [ ] ISK parameters (gSK, KmSK, nSK)
- [ ] SK4 parameters (gKCa, KdSK4)
- [ ] INa parameters (gNa)
- [ ] IKATP parameters (gKATP, KiATP, ATP)
- [ ] Extended params struct with all new parameters
- [ ] Extended y0 with INa gating variables (if implementing Phase 7)

### `Maltsev2009ODE.m` Changes

- [ ] Updated If equations (Severi formulation)
- [ ] Updated ICaL activation (Cav1.3 shift)
- [ ] IKACh current calculation
- [ ] TRPM4 current calculation
- [ ] ISK current calculation
- [ ] SK4/IKCa current calculation
- [ ] INa current calculation with gating (if implementing Phase 7)
- [ ] IKATP current calculation
- [ ] Updated dVmdt equation with all new currents
- [ ] Extended dy0dt vector (if adding INa gating)

---

## 2.13 Version Control Recommendations

```bash
# Create a branch for each phase
git checkout -b phase1-IKACh
# ... implement and test ...
git add -A
git commit -m "Add IKACh current for parasympathetic modulation"
git checkout main
git merge phase1-IKACh

# Repeat for each phase
git checkout -b phase2-If-update
# ...
```

---

## 2.14 Claude Code Execution Commands

### To implement all phases sequentially:

```
Claude, please implement Phase 1 (IKACh) in the Maltsev model following the implementation plan in IMPLEMENTATION_PLAN.md. After implementation, run the validation test and report results.
```

```
Claude, please implement Phase 2 (If Severi update) following the plan. Test with simulated ivabradine and verify ~22% rate reduction.
```

Continue for each phase...

### To implement all at once:

```
Claude, please implement all 8 phases from IMPLEMENTATION_PLAN.md in order. Create the modified runMaltsev.m and Maltsev2009ODE.m files, then run the integration test to verify physiological behavior.
```

---

# Part 3: Quick Reference

## New Parameters Summary

| Channel | Parameters | Typical Values |
|---------|------------|----------------|
| IKACh | gKACh, KdACh, nACh, ACh | 0.03, 0.0001, 2, 0 |
| TRPM4 | gTRPM4, KmTRPM4, nTRPM4 | 0.02, 0.005, 2 |
| ISK | gSK, KmSK, nSK | 0.01, 0.0005, 4 |
| SK4 | gKCa, KdSK4 | 0.01, 0.0004 |
| INa | gNa | 0.2 |
| IKATP | gKATP, KiATP, ATP | 0.5, 0.016, 5 |

## New State Variables (if implementing INa)

| Index | Variable | Initial Value |
|-------|----------|---------------|
| 30 | mNa | 0.01 |
| 31 | hNa | 0.9 |

## Updated dVmdt Equation (all phases)

```matlab
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus ...
         + INaK + INCX + IbCa + IbNa ...
         + IKACh + ITRPM4 + ISK + IKCa + INa + IKATP) / x.Cm;
```

---

*Document created: January 2025*
*For use with Maltsev-Lakatta 2009 rabbit SAN model*
