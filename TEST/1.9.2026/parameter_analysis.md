# Maltsev 2009 Model Extension: Parameter Analysis

## Problem Summary

| Mechanism | Expected | Observed | Status |
|-----------|----------|----------|--------|
| IP3R stimulation | ↑ rate | ↓ rate (-2.4%) | **Needs fix** |
| SOCE | Compensatory | -22% rate | Likely OK* |

*SOCE rate drop is due to 70% SERCA reduction, not SOCE failure.

---

## 1. IP3R Analysis — Why It's Slowing Instead of Accelerating

### Current Implementation (from `Maltsev2009ODE.m`)

```matlab
IP3_act = x.IP3^x.nIP3 / (x.IP3^x.nIP3 + x.KdIP3^x.nIP3);
IP3_Ca_act = Casub^2 / (Casub^2 + x.KmIP3Ca^2);
IP3_Ca_inh = x.kiIP3Ca^2 / (Casub^2 + x.kiIP3Ca^2);
jIP3rel = x.kIP3 * IP3_act * IP3_Ca_act * IP3_Ca_inh * (CajSR - Casub);
```

### Current Parameters (from `runMaltsev.m`)

| Parameter | Value | Meaning |
|-----------|-------|---------|
| `kIP3` | 0.1 ms⁻¹ | Release rate |
| `KdIP3` | 0.0001 mM (0.1 µM) | IP3 affinity |
| `KmIP3Ca` | 0.0002 mM (0.2 µM) | Ca activation EC50 |
| `kiIP3Ca` | 0.005 mM (5 µM) | Ca inhibition constant |

### The Problem: Continuous Diastolic SR Leak

At resting Casub (~0.14 µM from y0SS), let's calculate IP3R activity:

```
IP3_Ca_act = (0.00014)² / ((0.00014)² + (0.0002)²)
           = 1.96e-8 / 5.96e-8
           ≈ 0.33  ← 33% activation during diastole!
```

**Hypothesis:** The Ca-activation threshold (`KmIP3Ca = 0.2 µM`) is too close to resting Casub (~0.14 µM), causing:

1. **Continuous SR Ca leak during diastole** (not just during Ca transient)
2. **SR depletion** → weaker spontaneous local Ca releases (LCRs)
3. **Weakened "Ca clock"** → slower diastolic depolarization
4. **Paradoxical rate reduction** instead of acceleration

The IP3R should primarily enhance Ca release *during* the systolic transient, not cause continuous leak.

---

## 2. Suggested Parameter Adjustments for IP3R

### Option A: Raise Ca Activation Threshold (Recommended)

Make IP3R require higher Ca to open — restricts activity to systolic phase:

```matlab
% BEFORE
KmIP3Ca = 0.0002;    % 0.2 µM — too close to resting Ca

% AFTER
KmIP3Ca = 0.0008;    % 0.8 µM — requires higher Ca for activation
```

**Effect:** At rest (0.14 µM), IP3_Ca_act drops from 0.33 → 0.03

### Option B: Reduce Release Rate

```matlab
% BEFORE
kIP3 = 0.1;

% AFTER  
kIP3 = 0.02;         % 5x smaller — less SR depletion
```

### Option C: Combined Adjustment (Best)

```matlab
% Refined IP3R parameters
kIP3 = 0.05;         % Moderate release rate
KmIP3Ca = 0.0006;    % 0.6 µM — higher Ca threshold
kiIP3Ca = 0.003;     % 3 µM — more Ca inhibition at high levels
nIP3 = 3;            % Steeper IP3 dependence
```

### Option D: Add Voltage/Phase Dependence (Advanced)

The current model lacks phase-dependence. A more realistic formulation:

```matlab
% Only active during late diastole / early systole
% Add voltage-dependent gating term
Vm_act = 1 / (1 + exp(-(Vm + 40)/10));  % Active above -40 mV
jIP3rel = x.kIP3 * IP3_act * IP3_Ca_act * IP3_Ca_inh * Vm_act * (CajSR - Casub);
```

---

## 3. SOCE Analysis — Probably Working Correctly

### Current Implementation

```matlab
SOCE_act = x.KdSOCE^x.nSOCE / (CanSR^x.nSOCE + x.KdSOCE^x.nSOCE);
ISOCE = x.Cm * x.gSOCE * SOCE_act * (Vm - x.ESOCE);
```

### Activation Profile

| CanSR (mM) | SOCE_act | Interpretation |
|------------|----------|----------------|
| 1.5 (normal) | 0.04 | Minimal — correct |
| 0.5 | 0.26 | Partial activation |
| 0.3 | 0.50 | Half-maximal |
| 0.1 | 0.90 | Near-maximal |

**This is physiologically appropriate** — SOCE only activates when stores are depleted.

### Why the 22% Rate Drop?

The test reduced SERCA to 30% → severe SR depletion → weakened Ca clock.
SOCE is providing **compensatory** Ca entry. Without it, rate would likely drop more or automaticity would fail.

### Verification Test

To confirm SOCE is helping, run with SERCA at 30% **and** gSOCE = 0:

```matlab
params_test = params;
params_test.Pup = params.Pup * 0.3;  % SERCA 30%
params_test.gSOCE = 0;                % Block SOCE
```

If rate drops more (or fails), SOCE is doing its job.

---

## 4. Summary of Recommended Changes

### For IP3R (Primary Fix)

```matlab
% In runMaltsev.m, replace:
kIP3 = 0.1;
KdIP3 = 0.0001;
KmIP3Ca = 0.0002;
kiIP3Ca = 0.005;
nIP3 = 2;

% With:
kIP3 = 0.05;          % Reduced release rate
KdIP3 = 0.0001;       % Keep same
KmIP3Ca = 0.0006;     % Higher Ca threshold (0.6 µM)
kiIP3Ca = 0.003;      % More Ca inhibition
nIP3 = 2;             % Keep same
```

### For SOCE (Optional Tuning)

Current parameters seem reasonable. If you want stronger compensation:

```matlab
gSOCE = 0.005;        % Increase from 0.003
KdSOCE = 0.4;         % Slightly higher threshold
```

---

## 5. Quick Test Script

Add this to verify the fix:

```matlab
%% Test IP3R with adjusted parameters
fprintf('Testing IP3R with adjusted parameters...\n');

params_IP3_fixed = params;
params_IP3_fixed.IP3 = 0.001;        % 1 µM IP3
params_IP3_fixed.kIP3 = 0.05;        % Reduced rate
params_IP3_fixed.KmIP3Ca = 0.0006;   % Higher Ca threshold

[t_fix, y_fix] = ode15s(@(t,y) Maltsev2009ODE(t,y,params_IP3_fixed), [0 5000], y0);
IP3_fixed_rate = calculate_firing_rate(t_fix, y_fix(:,15));

fprintf('IP3 stimulation (fixed): %.1f bpm (%.1f%% change)\n', ...
    IP3_fixed_rate, 100*(IP3_fixed_rate-baseline_rate)/baseline_rate);
```

---

## 6. Physiological Rationale

Per Section 5.8, IP3R should accelerate rate by:

1. Enhancing local Ca releases during late diastole
2. Boosting subsarcolemmal Ca → more INCX inward current
3. Accelerating diastolic depolarization

The key is that IP3R must **augment** the existing Ca clock, not **drain** the SR through continuous leak. Raising `KmIP3Ca` ensures IP3R only fires when Casub is already elevated (during/after Ca transient), creating a positive feedback loop rather than chronic depletion.
