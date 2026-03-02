# Revision Verification: R1.4, R3.5, R3.6

**Document created:** 2026-03-02
**Purpose:** Verify completion status and provide resources for pending items

---

## R3.5 — Model Parameter Justification

**Reviewer comment:** "It is unclear how Ca diffusion, SERCA distribution, and other parameters were configured. Careful justification and uncertainty quantification are needed."

**STATUS: COMPLETED**

**Verification:** Text found in manuscript (Limitations section, paragraph 64):
> "Regarding model parameters: Ca diffusion coefficients (Dcyt approximately 150 square micrometers per second, Dsub approximately 70 square micrometers per second) follow established values from the cardiac modeling literature (Shannon et al. 2004, Biophys J; Stern et al. 2014, J Gen Physiol). SERCA is modeled as a spatially uniform pump distributed along the free SR membrane, with maximum pumping rate calibrated in our previous SANC model (Maltsev et al. 2024, Cells). A comprehensive parameter sensitivity analysis is beyond the scope of this study but is an important direction for future work."

---

## R3.6 — Model Validation

**Reviewer comment:** "The computational model is described as novel, but thorough validation appears to be lacking."

**STATUS: COMPLETED**

**Verification:** Text found in manuscript (Methods section, paragraph 143):
> "Numerical simulations were performed using a SANC model featuring a functional network of individual RyRs, extending our previously validated agent-based model (Maltsev et al. 2024, Cells 13:1885; source code publicly available on GitHub). The parent model was validated against experimental data for SANC electrophysiology, Ca transient morphology, and betaAR-induced chronotropic response..."
>
> "The model reproduces physiological APCL ranges for rabbit SANCs (~300-400 ms basal, ~200-280 ms during betaAR stimulation), the expected direction and magnitude of betaAR-induced APCL shortening, and appropriate LCR-NCX coupling behavior."

---

## R1.4 — Parameter Values for Basal → βAR

**Reviewer comment:** "For self consistency that does not require the reader to find another paper, please provide the parameter value changes for the pumping rate and currents from the basal to BAR stimulation condition."

**STATUS: PENDING — Reviewer response says table added, but NO table found in manuscript**

### Parameter Values from GitHub Model and Maltsev et al. 2024 (Cells 13:1885)

**Source:** https://github.com/victoramaltsev/RyR-network-SANC-model
**Reference:** https://pmc.ncbi.nlm.nih.gov/articles/PMC11592670/

| Parameter | Description | Basal | βAR Stimulation | Fold Change |
|-----------|-------------|-------|-----------------|-------------|
| **Pup** | Max SR Ca pump rate (mM/ms) | 0.012 | 0.024 | ×2.0 |
| **gCaL** | L-type Ca current conductance (nS/pF) | 0.464 | 0.812 | ×1.75 |
| **gKr** | Delayed rectifier K current conductance (nS/pF) | 0.0568 | 0.0852 | ×1.5 |
| **gf (gh)** | Funny current conductance (nS/pF) | 0.105 | 0.105 | ×1.0 |
| **V_If,1/2** | Funny current half-activation voltage (mV) | -64.0 | -56.2 | +7.8 mV shift |

### βAR Stimulation Implementation (from code):

```pascal
// Applied at βAR onset (bAR_percent = 0 to 100)
gCaL := gCaL * (1 + (1.75-1) * bAR_percent/100);
gKr := gKr * (1 + (1.5-1) * bAR_percent/100);
Pup := Pup * (1 + (2-1) * bAR_percent/100);
V_Ih12 := -64 + 7.8 * bAR_percent/100;
```

### Action Required for R1.4:

The reviewer response document states: "We have added a table to the Methods section listing the key parameter values for both conditions."

**However, NO table was found in the manuscript (dSTORM paper v31_revised.docx).**

**Options:**
1. Add a table to the Methods section with the parameters above
2. Add the parameters inline in the text describing the model
3. Reference the existing text in Methods (paragraph 143) and add specific values

### Suggested Table for Methods Section:

**Table X. Key model parameter values for basal and βAR-stimulated conditions.**

| Parameter | Symbol | Basal | βAR | Units |
|-----------|--------|-------|-----|-------|
| Max SR Ca pump rate | Pup | 0.012 | 0.024 | mM/ms |
| L-type Ca current conductance | gCaL | 0.464 | 0.812 | nS/pF |
| Delayed rectifier K current | gKr | 0.057 | 0.085 | nS/pF |
| Funny current half-activation | V_If,1/2 | -64 | -56.2 | mV |

*Parameters follow Maltsev et al. 2024 (Cells 13:1885). βAR values represent 100% stimulation.*

---

## Summary

| Revision | Status | Verified In Manuscript |
|----------|--------|------------------------|
| R3.5 | COMPLETED | Yes - Limitations section |
| R3.6 | COMPLETED | Yes - Methods section |
| R1.4 | **PENDING** | No - table not found |

---

## Sources

- GitHub Model: https://github.com/victoramaltsev/RyR-network-SANC-model
- Maltsev et al. 2024: https://pmc.ncbi.nlm.nih.gov/articles/PMC11592670/
