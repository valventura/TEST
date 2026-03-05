# Manuscript Revision Tracker
## "A New Fight-or-Flight Pacemaker Mechanism via Ryanodine Receptor Abundance and Superclustering"

---

## STATUS LEGEND
- ✅ **COMPLETED** — Change has been applied to manuscript v31
- ⏳ **PENDING** — Still needs to be done
- 🔬 **NEW ANALYSIS** — Requires new computational or data analysis work
- 📝 **FORMATTING** — Minor formatting fix (figure labels, typos, etc.)
- 🗑️ **REMOVED** — Content removed per co-author decision
- 🔄 **SUPERSEDED** — Addressed differently than originally planned

---

## MAJOR REVISION: Hopkins Statistic → Mean NND

**Per author decision, the Hopkins statistic analysis was replaced with Mean Nearest Neighbor Distance (Mean NND) analysis throughout the manuscript.** This change:

1. Addresses R1.1 (Hopkins motivation) by replacing with more intuitive metric
2. Addresses R3.1 (nested statistics) by using hierarchical bootstrap at cell level
3. Provides 100% cluster coverage (vs 52% for Hopkins which required ≥10 RyRs)
4. Shows significant results (p<0.01) that survive proper nested analysis

**Changes made:**
- Results section: Replaced Hopkins analysis with Mean NND (13-21% decrease across all size categories)
- Discussion section: Replaced Hopkins interpretation with NND compaction narrative
- Methods section: Replaced Hopkins calculation with hierarchical bootstrap NND analysis
- Figure 3 legend: Updated to describe Mean NND boxplots with bootstrap statistics

**Analysis details:** See `README_Hopkins_to_MeanNND_Revision.md` in HOPKINS TEST folder

---

## REVIEWER #1 (Minor comments on presentation and discussion)

| # | Comment Summary | Status | Action Taken | Manuscript Location |
|---|---|---|---|---|
| R1.1 | Provide more motivation for Hopkins statistic | 🔄 SUPERSEDED | **Replaced Hopkins with Mean NND** — more intuitive metric (actual distance in nm) that doesn't require motivation explanation | Results, Discussion, Methods, Fig 3 |
| R1.2 | Clarify if Fig 5 data is over all 8 conditions × 5 realizations | ✅ COMPLETED | **Clarified:** Data from all 40 simulations (8 conditions × 5 realizations). Histograms show averaged means; error bars = SD across 5 runs. Data available on GitHub | Fig 5 legend |
| R1.3 | Comment on pathological consequences of density-induced CL prolongation | ✅ COMPLETED | Added paragraph on SND, sick sinus syndrome, age-related decline in max HR | Discussion |
| R1.4 | Provide parameter values for Pup and currents (basal → βAR) | ✅ COMPLETED | Added S1 Table to Supplementary Materials with Pup, gCaL, gKr, gf, V_If values for basal and βAR conditions | S1 Table |

---

## REVIEWER #2 (Queries and clarifications — no major concerns)

| # | Comment Summary | Status | Action Taken | Manuscript Location |
|---|---|---|---|---|
| R2.1 | Ln 96: "Interplay between RyR arrangement" unclear | ✅ COMPLETED | Rephrased to "The interplay between RyR cluster spatial arrangement and Ca release function..." | Introduction |
| R2.2 | How can overall RyR density increase? | ✅ COMPLETED | Added paragraph on mechanisms: redistribution from interior, non-junctional pool recruitment, SAN-specific considerations. Cited Fu et al. 2016, Asghari et al. 2020 | Discussion |
| R2.3 | Ln 124: redundant density number | ✅ COMPLETED | Removed repeated "119.11 RyR/μm²" | Results |
| R2.4 | State actual p-values for each metric | ✅ COMPLETED | Compiled all 9 p-values into `P_VALUES_SUMMARY.md`: 4 main findings (Fig 1-2) + 5 Mean NND within clusters (Fig 3). All significant. | Results; S1 Table |
| R2.5 | "surprisingly" and "intuitively" | ✅ COMPLETED | Removed "surprisingly"; revised "intuitively" sentence to balanced phrasing | Results, Discussion |
| R2.6 | Timeframe of RyR reorganization | ✅ COMPLETED | Added paragraph citing Scriven 2023, Hiess 2018; noted 5-min captures acute phase; acknowledged uncertainty about sub-second dynamics | Discussion |
| R2.7 | Missing "in" before "SR" | ✅ COMPLETED | Corrected typo | Line 256 |
| R2.8 | Ln 304: mixes general discussion with specific numbers | ✅ COMPLETED | Revised sentence structure, separated general principle from specific values | Discussion |
| R2.9 | Surface clusters only — coupling to membrane? | ✅ COMPLETED | Added text explaining TIRF targets functionally relevant submembrane population; all RyR-NCX-ICaL coupling occurs there in SANCs | Limitations |
| R2.10 | "does not simulate interactions of individual RyRs" | ✅ COMPLETED | Clarified CRU agent model: properties scale with RyR count, no stochastic individual channel gating | Methods |
| R2.11 | Expand on imaging limitations / NRyR confidence | ✅ COMPLETED | Added paragraph on labeling efficiency, tetramer overcounting, DBSCAN dependence, validity of relative comparisons | Limitations |

---

## REVIEWER #3 (More substantive concerns)

| # | Comment Summary | Status | Action Taken | Manuscript Location |
|---|---|---|---|---|
| R3.1 | Nested statistics? | 🔄 SUPERSEDED | **Addressed via Mean NND replacement** — hierarchical bootstrap at cell level properly accounts for nested structure (clusters within cells). 20,000 bootstrap iterations. | Methods (Mean NND section) |
| R3.2 | Compare with prior RyR clustering studies | ✅ COMPLETED | Added paragraph comparing to Scriven 2023, Asghari 2020/2024, Shen 2022; emphasized SAN differences (no t-tubules, lower density) | Discussion |
| R3.3 | Uncertainty in cluster sizes from processing | ✅ COMPLETED | Added detailed text on processing pipeline (localization filtering, grouping, blink filter, DBSCAN). Optional sensitivity analysis not performed but text addresses concern. | Methods/Limitations |
| R3.4 | Distance from clusters to membrane | ✅ COMPLETED | Explained TIRF z-constraint (~100 nm evanescent field); all detected RyRs are by definition within submembrane layer. Lateral distance analysis deemed unnecessary. | Limitations |
| R3.5 | Model parameter justification | ✅ COMPLETED | Added paragraph on Ca diffusion parameters (Shannon 2004, Stern 2014), SERCA distribution, reference to validated parent model | Limitations |
| R3.6 | Model validation | ✅ COMPLETED | Clarified model extends validated Maltsev 2024 model; reproduces physiological APCL ranges | Methods |
| R3.7 | RyR distance-to-membrane in model | ✅ COMPLETED | Clarified all CRUs in submembrane space, consistent with TIRF and SANC architecture (no t-tubules) | Methods |
| R3.8 | Athletic bradycardia in abstract | 🗑️ REMOVED | Removed from Abstract; removed sports medicine paragraph entirely | Abstract, Clinical Relevance |
| R3.9 | LTCC/HCN contributions (Bhatt 2025) | ✅ COMPLETED | Added paragraph noting model includes ICaL/If changes; cited Bhatt et al. 2025; emphasized synergy between channel modulation and RyR structural changes | Discussion |
| R3.minor | Fig 4C lacks scale/color bars | ⏳ PENDING | Need to update figure | Figure 4C |

---

## SUMMARY STATISTICS (Updated)

| Category | Count |
|---|---|
| ✅ Completed | 23 |
| 🔄 Superseded (Hopkins → NND) | 2 (R1.1, R3.1) |
| 🗑️ Removed | 1 (R3.8) |
| ⏳ Still pending | 1 (R3.minor) |

---

## STILL PENDING

### Figure fixes:
- R3.minor: Add scale bar and color bar to Fig 4C

---

## FILES PRODUCED

1. `Working edits/dSTORM paper v31_revised.docx` — Clean revised manuscript (with exact p-values and parameter values)
2. `Working edits/dSTORM paper v31_TRACKED_CHANGES.docx` — Tracked changes version showing all edits vs v30
3. `Working edits/reviewer_response_full.docx` — Point-by-point response
4. `apply_phase2.py` — Helper script (can be deleted)
5. `P_VALUES_SUMMARY.md` — All 9 p-values compiled for R2.4
6. `S_Tables_and_Figures.docx` — Supplementary materials containing:
   - S1 Table: Model parameter values (R1.4)
   - S2 Table: Statistical p-values (R2.4)
   - S3: DBSCAN sensitivity analysis (R3.3)
7. `figures for paper revised PLOS/` — Sensitivity analysis figures (eps 3.5, 4.0, 4.5)

---

## REVISION HISTORY

| Date | Version | Changes |
|---|---|---|
| 2026-02-26 | v31 | Applied Phase 1 fixes, Hopkins→NND replacement, Phase 2 literature additions, Fig 5 legend correction |
| 2026-03-02 | — | Compiled p-values summary (R2.4); verified R2.7, R2.8, R3.3, R3.4 completed; created S_Tables_and_Figures.docx with parameter table (R1.4), p-values (R2.4), and DBSCAN sensitivity analysis (R3.3) |
| 2026-03-05 | — | Added exact p-values (0.04262, 0.00799) to Results paragraph 27 in both manuscripts; Added parameter values (Pup, gCaL, gKr, If) to Methods paragraph 157/166 in both manuscripts |
