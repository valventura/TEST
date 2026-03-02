# P-Values Summary for dSTORM Manuscript

**Document created:** 2026-03-02
**Purpose:** Compilation of all statistical p-values for reviewer response (R2.4)

---

## Table 1: Main Findings (Figures 1 & 2)

Mann-Whitney U test, n = 6 Basal cells, 8 BAR cells (5-minute timepoint)

| Metric | p-value | Significant |
|--------|---------|-------------|
| RyR Density (pts/um2) | 0.04262 | * |
| Mean Cluster Size (RyRs) | 0.04262 | * |
| 95th Percentile Cluster Size (RyRs) | 0.04262 | * |
| Mean Inter-Cluster NND (nm) | 0.00799 | ** |

---

## Table 2: Mean NND Within Clusters (Figure 3)

Hierarchical bootstrap (20,000 iterations) at cell level. n = 6 Basal, 8 BAR cells.

| Category | p-value | Significant |
|----------|---------|-------------|
| Small (2-6 RyRs) | 0.0072 | ** |
| Medium-Small (7-10 RyRs) | 0.0007 | *** |
| Medium-Large (11-21 RyRs) | 0.0023 | ** |
| Large (22-76 RyRs) | 0.0031 | ** |
| Supercluster (>76 RyRs) | 0.0030 | ** |

---

## Summary Table (All 9 P-Values)

| Figure | Metric | p-value | Sig |
|--------|--------|---------|-----|
| Fig 1-2 | RyR Density | 0.04262 | * |
| Fig 1-2 | Mean Cluster Size | 0.04262 | * |
| Fig 1-2 | 95th Percentile Size | 0.04262 | * |
| Fig 1-2 | Inter-Cluster NND | 0.00799 | ** |
| Fig 3 | Mean NND - Small | 0.0072 | ** |
| Fig 3 | Mean NND - Medium-Small | 0.0007 | *** |
| Fig 3 | Mean NND - Medium-Large | 0.0023 | ** |
| Fig 3 | Mean NND - Large | 0.0031 | ** |
| Fig 3 | Mean NND - Supercluster | 0.0030 | ** |

**Total: 9 p-values, all significant (p < 0.05)**

---

## Source Files

- Main findings (Mann-Whitney U): `Downloads/Final dSTORM analyis/retained_txt_pca/analysis_outputs/mannwhitney_boxplots_5min_mcs_01_ms_03.csv`
- Mean NND within clusters (Bootstrap): `TEST/HOPKINS TEST/mean_nnd_results/mean_nnd_bootstrap_results.csv`
