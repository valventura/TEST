# -*- coding: utf-8 -*-
import sys
import io
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

from docx import Document

doc = Document(r"C:\Users\venturasubirav2\claude\revisions for paper\dSTORM_paper_v31_DRAFT.docx")

changes_made = []

# ============================================
# PHASE 2: LITERATURE-BASED ADDITIONS
# ============================================

new_discussion_paragraphs = """

Our simulations also revealed a potentially important pathological consequence: increasing RyR density without proportional increases in SR Ca pumping can actually slow pacemaking. This mechanism could contribute to sinoatrial node dysfunction (SND) and sick sinus syndrome, conditions characterized by bradycardia and impaired chronotropic reserve. Age-related changes in SERCA expression or SR Ca handling, if accompanied by RyR density changes without matched pump capacity, could shift the source-to-sink balance unfavorably and contribute to the well-documented decline in maximum heart rate with aging. This prediction is testable through dSTORM imaging of SANCs from aged animals combined with SERCA expression quantification.

The substantial increase in RyR density we observed raises the question of mechanism. We propose three non-mutually-exclusive explanations: (1) Redistribution from interior to periphery - SANCs have RyRs throughout their interior as well as at the periphery, and betaAR stimulation could mobilize RyRs from the cell interior toward the submembrane region, increasing the density detectable by TIRF without changing total cellular RyR content. In ventricular myocytes, Fu et al. (2016, Circulation 133:388-397) showed that isoproterenol promotes rapid translocation of phosphorylated RyR2 within 5 minutes. (2) Recruitment from non-junctional pools - Asghari et al. (2020, eLife 9:e51602) demonstrated that phosphorylation increases RyR2 cluster area with tetramers apparently inserting into existing clusters. (3) SAN-specific considerations - since SANCs lack organized t-tubules, the BIN1-mediated recruitment pathway described in ventricular myocytes does not directly apply, and whether analogous scaffolding proteins facilitate RyR redistribution in the subsarcolemmal space of SANCs remains an important question. De novo RyR synthesis within a 5-minute treatment window is implausible; the most parsimonious explanation is redistribution of existing channels.

The timeframe of RyR reorganization is relevant to acute fight-or-flight responses. Evidence from ventricular myocytes suggests cluster expansion occurs within minutes: Scriven et al. (2023, J Gen Physiol 155:e202213109) demonstrated significant cluster expansion after 5 minutes of isoproterenol, and Hiess et al. (2018, Biophys J 114:343-354) observed cluster dynamics on timescales of seconds to minutes. PKA activation is rapid (seconds), but physical translocation of large transmembrane protein complexes likely requires minutes. Our 5-minute protocol captures the acute expansion phase. Whether reorganization begins within single cardiac cycles remains unknown and cannot be resolved with our fixed-cell approach; live-cell super-resolution imaging of SANCs would be needed to resolve the precise timescale.

Our findings extend to SANCs what has been observed in ventricular myocytes. Scriven et al. (2023, J Gen Physiol) found that 5 minutes of isoproterenol increased RyR cluster density from 2.98 to 3.41 per square micrometer in rat ventricular myocytes - closely paralleling our findings. Asghari et al. (2024, J Gen Physiol 156:e202213108) identified PKA phosphorylation at Ser2030 as required for dyad expansion. In contrast, prolonged stimulation causes dispersion: Shen et al. (2022, eLife 11:e77725) showed CaMKII-dependent cluster fragmentation after 30-60 minutes. Key structural differences exist between SAN and ventricular cells: SANCs lack t-tubules, have approximately 14% of the ventricular RyR density (Maltsev et al. 2024, Cells), and rely exclusively on peripheral couplings. Our study provides the first dSTORM evidence that acute betaAR-driven cluster expansion occurs in SAN pacemaker cells.

Our computational model includes betaAR-induced changes in ICaL and If, consistent with the established role of these currents. A recent study by Bhatt et al. (2025, Circ Res, DOI:10.1161/CIRCRESAHA.125.327497) provides complementary evidence for the quantitative contributions of LTCC and HCN channels to heart-rate modulation by catecholamines. Our simulations explicitly demonstrate that maximal APCL shortening occurs when ion current changes are combined with RyR structural changes - supporting synergistic interaction between all these mechanisms. The relative contributions of membrane ion channels versus the Ca clock remain actively debated; our findings suggest that structural reorganization of the RyR network represents an additional, previously unrecognized layer of regulation that works in concert with channel modulation."""

# Find paragraph 60 and append after it
for i, para in enumerate(doc.paragraphs):
    text = para.text
    if "Our results on RyR clustering-superclustering provide a new dimension" in text:
        para.text = text + new_discussion_paragraphs
        changes_made.append(f"Phase 2: Added new Discussion paragraphs after paragraph {i}")
        print(f"Phase 2: Added new Discussion paragraphs (R1.3, R2.2, R2.6, R3.2, R3.9) after paragraph {i}")
        break

# ============================================
# EXPAND LIMITATIONS SECTION (R2.11)
# ============================================

expanded_limitations = """Our dSTORM analysis provides high-resolution structural snapshots but does not capture the dynamic behavior of RyR clusters. How specifically these clusters rearrange in time and space in response to betaAR stimulation remains an important question that could be explored with live-cell super-resolution imaging techniques.

Key sources of uncertainty in absolute RyR counts include: (a) Antibody labeling efficiency is inherently below 100%, as some RyR tetramers will not bind the primary antibody (C3-33 monoclonal), leading to potential undercounting. (b) RyR2 is a homotetramer (~29 nm square face), and multiple epitopes per tetramer could yield multiple localizations; our grouping parameters and the 6-blinks or more stability filter mitigate this, but residual overcounting cannot be excluded. (c) DBSCAN cluster sizes depend on the epsilon parameter. Despite these uncertainties, the same antibody, imaging protocol, and analysis pipeline were applied uniformly to both conditions, so systematic biases affect basal and betaAR groups equally, preserving the validity of between-group differences. Our basal density (~68 RyR per square micrometer) is consistent with independent estimates from confocal immunofluorescence (Bhargava et al. 2013; Stern et al. 2014), providing external corroboration.

Our TIRF imaging specifically targets the functionally most relevant RyR population: those within ~100 nm of the cell surface membrane, where all RyR-NCX-ICaL coupling occurs in SANCs. Since SANCs lack t-tubules, all local Ca release generation and NCX-driven diastolic depolarization occurs at these peripheral couplings. The submembrane RyR population we image is therefore the population that directly governs pacemaker rate. RyR organization in the cell interior remains uncharacterized.

Regarding model parameters: Ca diffusion coefficients (Dcyt approximately 150 square micrometers per second, Dsub approximately 70 square micrometers per second) follow established values from the cardiac modeling literature (Shannon et al. 2004, Biophys J; Stern et al. 2014, J Gen Physiol). SERCA is modeled as a spatially uniform pump distributed along the free SR membrane, with maximum pumping rate calibrated in our previous SANC model (Maltsev et al. 2024, Cells). A comprehensive parameter sensitivity analysis is beyond the scope of this study but is an important direction for future work."""

for i, para in enumerate(doc.paragraphs):
    text = para.text
    if "Our dSTORM analysis provides high-resolution structural snapshots but does not capture the dynamic behavior" in text:
        para.text = expanded_limitations
        changes_made.append(f"Phase 2: Expanded Limitations section (paragraph {i})")
        print(f"Phase 2: Expanded Limitations section with R2.11, R2.9, R3.5 (paragraph {i})")
        break

# ============================================
# EXPAND NUMERICAL MODEL SIMULATIONS SECTION (R2.10, R3.6, R3.7)
# ============================================

expanded_model_methods = """Numerical simulations were performed using a SANC model featuring a functional network of individual RyRs, extending our previously validated agent-based model (Maltsev et al. 2024, Cells 13:1885; source code publicly available on GitHub). The parent model was validated against experimental data for SANC electrophysiology, Ca transient morphology, and betaAR-induced chronotropic response. The innovation in the present study is upgrading from CRU sizes constrained to multiples of ~16 RyRs to single-RyR resolution, allowing direct incorporation of dSTORM-measured distributions. All other model components (ion currents, SR Ca handling, NCX, coupled-clock framework) are inherited from the validated parent model.

In this model, each Ca Release Unit (CRU) is treated as an agent whose properties (Ca release flux, activation threshold, refractory period) scale with its RyR count - derived directly from the dSTORM cluster size distributions. CRUs interact with each other via Ca diffusion in the submembrane space (CICR propagation). The model does not simulate stochastic gating of individual RyR channels within a CRU, nor cooperative interactions between individual RyR tetramers; these intra-CRU processes are the domain of detailed stochastic models (e.g., Stern et al. 2013, J Gen Physiol) that typically simulate a single dyad. Our agent-based approach is necessary to simulate a full SANC with hundreds of CRUs over many seconds of activity.

The model places all CRUs in the submembrane space, each interacting with local NCX and ICaL via a restricted-diffusion submembrane Ca domain. This assumption is justified because: (1) our TIRF imaging specifically detects the submembrane population, (2) SANCs lack organized t-tubules so all RyR-membrane coupling occurs at peripheral couplings beneath the surface membrane, and (3) the pacemaker-relevant Ca clock mechanism operates through LCR generation in the submembrane space activating NCX. The model reproduces physiological APCL ranges for rabbit SANCs (~300-400 ms basal, ~200-280 ms during betaAR stimulation), the expected direction and magnitude of betaAR-induced APCL shortening, and appropriate LCR-NCX coupling behavior."""

for i, para in enumerate(doc.paragraphs):
    text = para.text
    if "Numerical simulations were performed using a new SANC model featuring a functional network" in text:
        para.text = expanded_model_methods
        changes_made.append(f"Phase 2: Expanded Model Methods section (paragraph {i})")
        print(f"Phase 2: Expanded Model Methods with R2.10, R3.6, R3.7 (paragraph {i})")
        break

# Save the document
doc.save(r"C:\Users\venturasubirav2\claude\revisions for paper\dSTORM_paper_v31_DRAFT.docx")
print(f"\n=== Saved with {len(changes_made)} Phase 2 changes ===")
for c in changes_made:
    print(f"  - {c}")
