# Sensitivity Analysis: 4 Novel Mechanisms
## SOCE, IP3R, SK Channels, PIEZO Channels

**Date:** January 16, 2026
**Model:** Maltsev-Lakatta 2009 + Severi If + Extensions

---

## Executive Summary

| Mechanism | Baseline Effect | 10x Enhancement | Knockout Effect | Primary Role |
|-----------|-----------------|-----------------|-----------------|--------------|
| **SOCE** | Minimal (+1%) | +8.5% rate | -1.0% rate | SR depletion response |
| **IP3R** | None (IP3=0) | 0% (inactive) | 0% | Requires IP3 ligand |
| **SK** | Moderate | Pacing stops | -2.1% rate | Repolarization reserve |
| **PIEZO** | None (stretch=1) | +60.6% rate | 0% | Mechanoelectric feedback |

**Key Finding:** These 4 mechanisms are modulatory, not primary pacemaking drivers. The core coupled-clock (ICaL/ICaT/If + SERCA/RyR) remains dominant.

---

## 1. Baseline Characterization

### Default Conductances

| Parameter | Value | Units |
|-----------|-------|-------|
| gSOCE | 0.003 | nS/pF |
| kIP3 | 0.08 | release rate |
| gSK | 0.008 | nS/pF |
| gPIEZO | 0.005 | nS/pF |
| stretch | 1.0 | ratio |

### Baseline Model Output

| Metric | Value |
|--------|-------|
| Rate | 133.4 bpm |
| Cycle Length | 449.8 ms |
| MDP | -44.6 mV |
| APA | 51.5 mV |
| dV/dt_max | 1.13 V/s |

### Individual Knockout Results

| Condition | Rate (bpm) | MDP (mV) | APA (mV) | Rate Change |
|-----------|------------|----------|----------|-------------|
| Baseline | 133.4 | -44.6 | 51.5 | - |
| **No SOCE** | 132.0 | -44.6 | 51.6 | **-1.0%** |
| **No IP3R** | 133.4 | -44.6 | 51.5 | **0.0%** |
| **No SK** | 130.6 | -45.2 | 57.1 | **-2.1%** |
| **No PIEZO** | 133.4 | -44.6 | 51.5 | **0.0%** |
| **All 4 KO** | 129.6 | -45.3 | 57.2 | **-2.8%** |

**Interpretation:** Knocking out all 4 mechanisms only reduces rate by 2.8%, confirming they are modulatory, not essential for pacemaking.

---

## 2. Parameter Sweeps

### 2.1 SOCE (Store-Operated Ca²⁺ Entry)

| Scale | gSOCE | Rate (bpm) | MDP (mV) | Rate Change |
|-------|-------|------------|----------|-------------|
| 0× | 0.000 | 132.0 | -44.6 | -1.0% |
| 0.5× | 0.0015 | 132.7 | -44.6 | -0.5% |
| 1× | 0.003 | 133.4 | -44.6 | 0% |
| 2× | 0.006 | 134.8 | -44.6 | +1.0% |
| 5× | 0.015 | 138.9 | -44.5 | +4.1% |
| 10× | 0.030 | 144.8 | -44.4 | **+8.5%** |

**Mechanism:** SOCE provides Ca²⁺ entry when SR is depleted. At baseline, SR is well-loaded, so SOCE has minimal effect. Under conditions of SR depletion (e.g., caffeine, high-frequency stimulation), SOCE would become more important.

**Physiological Role:**
- Refills SR during sustained activity
- Protects against Ca²⁺ depletion
- Activated inversely to SR Ca²⁺ content

---

### 2.2 IP3R (IP3 Receptors)

| Scale | kIP3 | Rate (bpm) | MDP (mV) | Rate Change |
|-------|------|------------|----------|-------------|
| 0× | 0.00 | 133.4 | -44.6 | 0% |
| 0.5× | 0.04 | 133.4 | -44.6 | 0% |
| 1× | 0.08 | 133.4 | -44.6 | 0% |
| 2× | 0.16 | 133.4 | -44.6 | 0% |
| 5× | 0.40 | 133.4 | -44.6 | 0% |
| 10× | 0.80 | 133.4 | -44.6 | **0%** |

**Why No Effect?** The IP3 ligand concentration is set to 0 at baseline. Without IP3, the IP3R channel cannot activate regardless of kIP3 value.

**Activation Equation:**
```
IP3_act = IP3^nIP3 / (IP3^nIP3 + KdIP3^nIP3)
```
When IP3 = 0: IP3_act = 0 → No IP3R release

**To Activate IP3R:** Would require:
1. Setting params.IP3 > 0 (e.g., 0.001 mM)
2. Or coupling to PLC/Gq signaling (not currently modeled)

**Physiological Role (when active):**
- Additional Ca²⁺ release pathway from SR
- Synergizes with RyR during CICR
- Important in α-adrenergic or endothelin signaling

---

### 2.3 SK Channels (Ca²⁺-Activated K⁺)

| Scale | gSK | Rate (bpm) | MDP (mV) | APA (mV) | Rate Change |
|-------|-----|------------|----------|----------|-------------|
| 0× | 0.000 | 130.6 | -45.2 | 57.1 | -2.1% |
| 0.5× | 0.004 | 133.1 | -44.9 | 54.4 | -0.2% |
| 1× | 0.008 | 133.4 | -44.6 | 51.5 | 0% |
| 2× | 0.016 | 95.2 | -43.5 | 43.6 | **-28.6%** |
| 5× | 0.040 | - | - | - | **PACING STOPS** |
| 10× | 0.080 | - | - | - | **PACING STOPS** |

**Critical Finding:** SK channels have the strongest impact of the 4 novel mechanisms:
- **2× enhancement:** 28.6% rate reduction
- **5× enhancement:** Pacing fails (too much repolarizing current)

**Mechanism:**
```
SK_act = Casub^nSK / (Casub^nSK + KmSK^nSK)
ISK = Cm · gSK · SK_act · (Vm - EK)
```
- SK channels activate during Ca²⁺ transient
- Provide outward K⁺ current → hyperpolarization
- Too much SK → excessive repolarization → pacing failure

**Paradoxical Effect:** SK knockout DECREASES rate (-2.1%):
- Without SK, APA increases (57.1 vs 51.5 mV)
- Larger APs take longer to complete
- MDP becomes slightly more negative

**Physiological Role:**
- Repolarization reserve
- Ca²⁺-dependent feedback on excitability
- Important in arrhythmia protection

---

### 2.4 PIEZO Channels (Mechanosensitive)

| Scale | gPIEZO | Rate (bpm) | MDP (mV) | APA (mV) | Rate Change |
|-------|--------|------------|----------|----------|-------------|
| 0× | 0.000 | 133.4 | -44.6 | 51.5 | -22.9%* |
| 0.5× | 0.0025 | 153.9 | -44.2 | 50.1 | -11.1%* |
| 1× | 0.005 | 173.1 | -43.7 | 48.6 | 0%* |
| 2× | 0.010 | 201.2 | -42.7 | 45.7 | **+16.2%*** |
| 5× | 0.025 | 250.3 | -38.7 | 35.8 | **+44.6%*** |
| 10× | 0.050 | 278.0 | -23.5 | 15.1 | **+60.6%*** |

*Relative to baseline WITH stretch=1.15 (which activates PIEZO)

**Activation Requirement:** stretch > 1.0
```
if stretch > 1.0
    PIEZO_act = (stretch-1)^n / ((stretch-1)^n + (Kstretch-1)^n)
else
    PIEZO_act = 0
end
```

**Strong Effect:** PIEZO has the largest potential rate modulation:
- 10× enhancement with stretch=1.15 → +60.6% rate
- This represents significant mechanoelectric feedback

**Physiological Role:**
- Bainbridge reflex (stretch → ↑HR)
- Volume loading response
- Mechanotransduction in SAN

**Caution:** At 10× gPIEZO:
- MDP becomes very depolarized (-23.5 mV)
- APA becomes very small (15.1 mV)
- Model approaching non-physiological behavior

---

## 3. Combined Effects

| Condition | Rate (bpm) | MDP (mV) | APA (mV) | Rate Change |
|-----------|------------|----------|----------|-------------|
| Baseline | 133.4 | -44.6 | 51.5 | - |
| 2× IP3R + 2× SOCE | 134.8 | -44.6 | 51.4 | +1.0% |
| 5× SK | - | - | - | STOPS |
| Stretch 1.2 + 2× PIEZO | 207.7 | -42.3 | 44.8 | **+55.7%** |
| All 2× (with stretch) | 196.8 | -41.4 | 37.0 | +47.5% |
| 3× SOCE + 3× IP3R + 3× SK | - | - | - | STOPS |

**Key Observations:**
1. **Enhanced Ca entry (SOCE+IP3R):** Minimal effect (+1%) because IP3R is inactive
2. **PIEZO dominates:** Stretch-induced rate increase is the strongest effect
3. **SK is rate-limiting:** Too much SK stops pacing, even if other Ca mechanisms are enhanced

---

## 4. Ca²⁺ Transient Analysis

| Condition | Peak Casub (mM) | Mean Casub (mM) | Peak CajSR (mM) |
|-----------|-----------------|-----------------|-----------------|
| Baseline | 0.00117 | 0.000385 | 0.260 |
| No SOCE | 0.00117 | 0.000384 | 0.259 |
| No IP3R | 0.00117 | 0.000385 | 0.260 |
| No SK | 0.00128 | 0.000424 | 0.269 |
| 2× SOCE | 0.00117 | 0.000389 | 0.260 |
| 2× IP3R | 0.00117 | 0.000385 | 0.260 |
| 2× SK | 0.00105 | 0.000376 | 0.245 |

**SK Channel Effect on Ca²⁺:**
- No SK → Higher Ca²⁺ transients (+9% peak, +10% mean)
- 2× SK → Lower Ca²⁺ transients (-10% peak)
- Mechanism: SK-mediated hyperpolarization reduces ICaL activation

---

## 5. Summary Table

| Mechanism | Default g | Active? | Rate Sensitivity | MDP Sensitivity | Key Role |
|-----------|-----------|---------|------------------|-----------------|----------|
| **SOCE** | 0.003 | Yes | Low (+8.5% at 10×) | Minimal | SR refilling |
| **IP3R** | 0.08 | **No** (IP3=0) | None | None | Ligand-gated release |
| **SK** | 0.008 | Yes | **High** (stops at 5×) | Moderate | Repol. reserve |
| **PIEZO** | 0.005 | **No** (stretch=1) | **Very High** (+61% at 10×) | High | Mechanotransduction |

---

## 6. Recommendations

### 6.1 For Future Studies

1. **IP3R Activation:**
   - Set `params.IP3 = 0.0005` to 0.001 mM to activate
   - Or implement PLC/Gq coupling for physiological activation

2. **PIEZO Studies:**
   - Use `params.stretch = 1.1` to 1.2 for physiological range
   - Higher stretch values may cause non-physiological behavior

3. **SK Channel Studies:**
   - Keep gSK ≤ 2× baseline to maintain stable pacing
   - SK is a good target for studying repolarization reserve

### 6.2 Parameter Ranges for Stable Pacing

| Parameter | Safe Range | Notes |
|-----------|------------|-------|
| gSOCE | 0 - 0.03 | Wide range tolerated |
| kIP3 | Any (inactive) | Need IP3 > 0 to test |
| gSK | 0 - 0.016 | >0.02 may stop pacing |
| gPIEZO | 0 - 0.025 | With stretch ≤ 1.2 |

---

## 7. Conclusions

1. **SOCE:** Provides Ca²⁺ refilling capability but has minimal effect at baseline because SR is not depleted. Would be more important under stress conditions.

2. **IP3R:** Currently inactive (IP3=0). To study IP3R effects, the IP3 concentration must be set > 0 or PLC signaling must be implemented.

3. **SK Channels:** Most impactful of the 4 mechanisms. Provides critical repolarization reserve. Enhancement > 2× can stop pacing, demonstrating the balance between depolarizing and repolarizing currents.

4. **PIEZO:** Inactive at rest (stretch=1.0). When activated by stretch, provides powerful rate modulation (+60% at 10×), representing the mechanoelectric feedback (Bainbridge reflex).

5. **Overall:** These 4 mechanisms are **modulatory**, not primary pacemaking drivers. Knocking out all 4 only reduces rate by 2.8%. The core coupled-clock mechanism (M-clock: ICaL, ICaT, If + Ca-clock: SERCA, RyR) remains the dominant pacemaking system.

---

*Analysis completed: January 16, 2026*
