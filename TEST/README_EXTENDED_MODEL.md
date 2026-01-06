# Extended Maltsev-Lakatta 2009 Model - Changelog

This document describes all modifications made to extend the original Maltsev-Lakatta 2009 rabbit sinoatrial node model with 8 new ion channels.

---

## Summary of Changes

| Component | Original | Extended |
|-----------|----------|----------|
| State variables | 29 | 31 (+2 for INa gating) |
| Ion currents | 12 | 18 (+6 new channels) |
| Parameters | ~80 | ~100 (+20 new parameters) |
| Files | 2 | 7 (+ helper functions & tests) |

---

## New Files Created

| File | Purpose |
|------|---------|
| `runMaltsev_extended.m` | Extended parameter setup with all new channel parameters |
| `Maltsev2009ODE_extended.m` | Extended ODE function with 31 equations |
| `calculate_firing_rate.m` | Helper: calculates firing rate from Vm trace |
| `analyze_AP.m` | Helper: analyzes AP parameters (MDP, APA, APD, etc.) |
| `test_integration.m` | Integration test suite for all 8 phases |
| `README_corrected.md` | Corrected documentation with proper channel priorities |
| `IMPLEMENTATION_PLAN.md` | Detailed implementation guide |

---

## Phase-by-Phase Changes

### Phase 1: IKACh (Acetylcholine-Activated K⁺ Current)

**Purpose**: Enable parasympathetic (vagal) heart rate modulation

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gKACh = 0.03;        % Max conductance (nS/pF)
KdACh = 0.0001;      % ACh dissociation constant (mM) = 0.1 μM
nACh = 2;            % Hill coefficient
ACh = 0;             % ACh concentration (mM) - model input
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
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

**References**: Noma & Trautwein 1978, DiFrancesco et al. 1989

---

### Phase 2: If Update (Severi 2012 Formulation)

**Purpose**: Improve If kinetics for accurate drug response predictions

**Changes in `Maltsev2009ODE_extended.m`**:

| Parameter | Original | Severi 2012 |
|-----------|----------|-------------|
| yInf equation | `1/(1+exp((Vm-VIfhalf)/13.5))` | `1/(1+exp((Vm+64)/13.5))` |
| tauy equation | Complex voltage-dependent | `1/(0.00035*exp(-Vm/14.5) + 0.00028*exp(Vm/9.0))` |

```matlab
% BEFORE (Original):
yInf=1/(1+exp((Vm-x.VIfhalf)/13.5));
tauy=0.7166529/(exp(-(Vm+386.9)/45.302)+exp((Vm-73.08)/19.231));

% AFTER (Severi 2012):
yInf = 1 / (1 + exp((Vm + 64) / 13.5));
tauy = 1 / (0.00035 * exp(-Vm/14.5) + 0.00028 * exp(Vm/9.0));
```

**Reference**: Severi et al. 2012 J Physiol 590:4483-4499

---

### Phase 3: TRPM4 (Ca²⁺-Activated Nonselective Cation Current)

**Purpose**: Add Ca²⁺-membrane coupling via nonselective cation channel

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gTRPM4 = 0.005;      % Max conductance (nS/pF) - conservative for stability
KmTRPM4 = 0.005;     % Ca²⁺ EC50 (mM) = 5 μM
nTRPM4 = 2;          % Hill coefficient
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
% Ca²⁺ activation (Hill equation using subsarcolemmal Ca²⁺)
TRPM4_Ca_act = Casub^x.nTRPM4 / (Casub^x.nTRPM4 + x.KmTRPM4^x.nTRPM4);

% Voltage dependence (outward rectification)
TRPM4_V_act = 1 / (1 + exp(-(Vm + 40) / 20));

% Current (reversal at 0 mV for nonselective cation)
ITRPM4 = x.Cm * x.gTRPM4 * Vm * TRPM4_Ca_act * TRPM4_V_act;
```

**References**: Demion et al. 2007, Hof et al. 2013

---

### Phase 4: ISK (Small-Conductance Ca²⁺-Activated K⁺ Current)

**Purpose**: Add SK1-3 channels for Ca²⁺-dependent repolarization

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gSK = 0.002;         % Max conductance (nS/pF) - reduced for balance
KmSK = 0.0005;       % Ca²⁺ EC50 (mM) = 0.5 μM
nSK = 4;             % Hill coefficient (calmodulin cooperativity)
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
% Ca²⁺ activation (Hill equation, n=4 for calmodulin cooperativity)
SK_act = Casub^x.nSK / (Casub^x.nSK + x.KmSK^x.nSK);

% Current (purely Ca²⁺-dependent, no voltage gating)
ISK = x.Cm * x.gSK * SK_act * (Vm - x.EK);
```

**Reference**: Zhang et al. 2005

---

### Phase 5: ICaL Update (Cav1.3 Formulation)

**Purpose**: Shift L-type Ca²⁺ channel activation to reflect SAN Cav1.3 expression

**Changes in `Maltsev2009ODE_extended.m`**:

| Parameter | Original | Cav1.3 |
|-----------|----------|--------|
| dLInf V1/2 | -13.5 mV | -21 mV (shifted -7.5 mV) |

```matlab
% BEFORE (Original Cav1.2):
dLInf=1/(1+exp(-(Vm+13.5)/6));

% AFTER (Cav1.3 - moderate shift):
dLInf=1/(1+exp(-(Vm+21)/6));
```

**Note**: A conservative -7.5 mV shift was used instead of the full -15 mV to maintain model stability.

**Reference**: Mangoni et al. 2003

---

### Phase 6: SK4/IKCa (Intermediate Ca²⁺-Activated K⁺ Current)

**Purpose**: Add KCNN4-encoded intermediate-conductance Ca²⁺-activated K⁺ channel

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gKCa = 0.002;        % Max conductance (nS/pF) - reduced for balance
KdSK4 = 0.0004;      % Ca²⁺ EC50 (mM) = 0.4 μM
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
% Ca²⁺ activation (Hill equation, n=4)
SK4_act = Casub^4 / (Casub^4 + x.KdSK4^4);

% Current
IKCa = x.Cm * x.gKCa * SK4_act * (Vm - x.EK);
```

**Reference**: Haron-Khun et al. 2017

---

### Phase 7: INa (Fast TTX-Sensitive Sodium Current)

**Purpose**: Add fast sodium current for upstroke and peripheral SAN studies

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gNa = 0.05;          % Max conductance (nS/pF) - very low in central SAN
```

**New State Variables** (y0 extended from 29 to 31):
```matlab
y0(30) = 0.01;       % mNa - Na activation gate
y0(31) = 0.9;        % hNa - Na inactivation gate
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
% Extract state variables
mNa = y0(30);
hNa = y0(31);

% Activation
mNaInf = 1 / (1 + exp(-(Vm + 35) / 7.0));
taumNa = 0.05 + 0.1 / (1 + exp((Vm + 35) / 10));

% Inactivation
hNaInf = 1 / (1 + exp((Vm + 70) / 6.0));
tauhNa = 0.5 + 10 / (1 + exp((Vm + 40) / 10));

% Current
INa = x.Cm * x.gNa * mNa^3 * hNa * (Vm - x.ENa);

% Derivatives
dmNadt = (mNaInf - mNa) / taumNa;
dhNadt = (hNaInf - hNa) / tauhNa;
```

**Reference**: Honjo et al. 1996

---

### Phase 8: IKATP (ATP-Sensitive K⁺ Current)

**Purpose**: Add metabolic sensing for hypoxia/ischemia studies

**New Parameters in `runMaltsev_extended.m`**:
```matlab
gKATP = 0.1;         % Max conductance (nS/pF)
KiATP = 0.016;       % ATP IC50 (mM) = 16 μM
ATP = 5;             % Intracellular ATP (mM) - normal conditions
```

**New Current in `Maltsev2009ODE_extended.m`**:
```matlab
% ATP-dependent inhibition
fATP = 1 / (1 + (x.ATP / x.KiATP));

% Current with mild K⁺ dependence
IKATP = x.Cm * x.gKATP * fATP * sqrt(x.Ko / 5.4) * (Vm - x.EK);
```

**Note**: At normal ATP (5 mM), fATP ≈ 0.003, so IKATP is essentially inactive. Opens during metabolic stress when ATP falls.

**Reference**: Han et al. 1996

---

## Updated Membrane Potential Equation

**Original (12 currents)**:
```matlab
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus
         + INaK + INCX + IbCa + IbNa) / x.Cm;
```

**Extended (18 currents)**:
```matlab
dVmdt = -(ICaL + ICaT + If + Ist + IKr + IKs + Ito + Isus
         + INaK + INCX + IbCa + IbNa
         + IKACh + ITRPM4 + ISK + IKCa + INa + IKATP) / x.Cm;
```

---

## Updated Output Vector

**Original**: `dy0dt = zeros(29,1);`

**Extended**: `dy0dt = zeros(31,1);` with:
- `dy0dt(30) = dmNadt;` (INa activation)
- `dy0dt(31) = dhNadt;` (INa inactivation)

---

## Parameter Summary Table

| Channel | Parameter | Value | Units | Notes |
|---------|-----------|-------|-------|-------|
| **IKACh** | gKACh | 0.03 | nS/pF | Max conductance |
| | KdACh | 0.0001 | mM | 0.1 μM |
| | nACh | 2 | - | Hill coefficient |
| | ACh | 0 | mM | Model input |
| **TRPM4** | gTRPM4 | 0.005 | nS/pF | Conservative |
| | KmTRPM4 | 0.005 | mM | 5 μM |
| | nTRPM4 | 2 | - | Hill coefficient |
| **ISK** | gSK | 0.002 | nS/pF | Reduced for balance |
| | KmSK | 0.0005 | mM | 0.5 μM |
| | nSK | 4 | - | Calmodulin cooperativity |
| **SK4** | gKCa | 0.002 | nS/pF | Reduced for balance |
| | KdSK4 | 0.0004 | mM | 0.4 μM |
| **INa** | gNa | 0.05 | nS/pF | Low in central SAN |
| **IKATP** | gKATP | 0.1 | nS/pF | Max conductance |
| | KiATP | 0.016 | mM | 16 μM |
| | ATP | 5 | mM | Normal conditions |

---

## Integration Test Results

```
Baseline firing rate: 193.7 bpm ✓
Maximum Diastolic Potential (MDP): -54.9 mV ✓
Action Potential Amplitude (APA): 63.5 mV
Diastolic Depolarization slope: 220.9 mV/s
Cycle Length: 499.3 ms

All baseline physiological checks passed!
```

---

## Usage

### Run Extended Model
```matlab
cd TEST
runMaltsev_extended
plot(t, y(:,15))  % Plot membrane potential
```

### Test Pharmacological Interventions
```matlab
% ACh (vagal stimulation)
params.ACh = 0.0001;  % 0.1 μM

% Ivabradine (If block)
params.gIf = params.gIf * 0.5;

% TRPM4 block (9-phenanthrol)
params.gTRPM4 = 0;

% Metabolic stress (low ATP)
params.ATP = 0.5;  % mM
```

### Run Integration Tests
```matlab
cd TEST
test_integration
```

---

## Known Limitations & Future Work

1. **Parameter Tuning**: Current conductance values are conservative for stability. Fine-tuning against specific experimental data may improve pharmacological response accuracy.

2. **IKACh Response**: Currently shows unexpected rate increase with ACh. May need rectification adjustments.

3. **TRPM4 Conductance**: Set low (0.005 nS/pF) for stability. Literature suggests higher values may be appropriate with additional model balancing.

4. **Cav1.3 Shift**: Used moderate -7.5 mV shift instead of full -15 mV for stability.

5. **INa Expression**: Set very low for central SAN. Increase gNa for peripheral SAN simulations.

---

## References

- Demion et al. (2007) Cardiovasc Res 73:531-538
- DiFrancesco et al. (1989) J Physiol 417:315-334
- Han et al. (1996) J Physiol 490:337-350
- Haron-Khun et al. (2017) PNAS 114:E10656-E10665
- Hof et al. (2013) Heart Rhythm 10:1683-1689
- Honjo et al. (1996) Am J Physiol 270:H2193-H2203
- Maltsev & Lakatta (2009) Am J Physiol Heart Circ Physiol 296:H594-615
- Mangoni et al. (2003) Circ Res 93:1040-1048
- Noma & Trautwein (1978) Pflügers Arch 377:193-200
- Severi et al. (2012) J Physiol 590:4483-4499
- Zhang et al. (2005) Am J Physiol Heart Circ Physiol 289:H1066-H1074

---

*Document created: January 2025*
