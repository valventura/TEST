# DBSCAN Epsilon Sensitivity Analysis

Analysis of DBSCAN clustering sensitivity to epsilon (EPS) parameter for dSTORM RyR cluster data.

## Overview

This analysis explores how different EPS_SCALE values affect cluster detection in dSTORM super-resolution microscopy data of RyR (Ryanodine Receptor) clusters.

**EPS Calculation Method:**
```
eps = percentile(ms-th NN distances, 5) * EPS_SCALE
```
where `ms` (min_samples) = 3

## Data Source

- **Input Directory:** `C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup\`
- **14 usable cells:** 6 Control (Basal) + 8 ISO

### Control (Basal) Cells
| Cell | File |
|------|------|
| c13 | control_5min_c13_retained_pca.txt |
| c14 | control_5min_c14_retained_pca.txt |
| c15 | control_5min_c15_retained_pca.txt |
| c17 | control_5min_c17_retained_pca.txt |
| c19 | control_5min_c19_retained_pca.txt |
| c21 | control_5min_c21_retained_pca.txt |

### ISO Cells
| Cell | File |
|------|------|
| c2 | iso_5min_c2_retained_pca.txt |
| c3 | iso_5min_c3_retained_pca.txt |
| c5 | iso_5min_c5_retained_pca.txt |
| c6 | iso_5min_c6_retained_pca.txt |
| c7 | iso_5min_c7_retained_pca.txt |
| c10 | iso_5min_c10_retained_pca.txt |
| c11 | iso_5min_c11_retained_pca.txt |
| c12 | iso_5min_c12_retained_pca.txt |

---

## Density Analysis (EPS_SCALE = 4.0)

### Control (Basal) Cells

| Cell | Total Points | Clustered Points | Area (um^2) | Pre-DBSCAN Density (pts/um^2) | Post-DBSCAN Density (pts/um^2) |
|------|--------------|------------------|-------------|-------------------------------|--------------------------------|
| c13 | 31,964 | 31,515 | 327.86 | 97.5 | 96.1 |
| c14 | 2,927 | 2,818 | 171.41 | 17.1 | 16.4 |
| c15 | 18,413 | 17,642 | 373.57 | 49.3 | 47.2 |
| c17 | 19,066 | 18,073 | 254.27 | 75.0 | 71.1 |
| c19 | 20,109 | 19,525 | 157.69 | 127.5 | 123.8 |
| c21 | 16,412 | 15,998 | 312.24 | 52.6 | 51.2 |

**Control Summary:**
- Pre-DBSCAN Density: **69.8 +/- 39.1 pts/um^2**
- Post-DBSCAN Density: **67.7 +/- 38.2 pts/um^2**

### ISO Cells

| Cell | Total Points | Clustered Points | Area (um^2) | Pre-DBSCAN Density (pts/um^2) | Post-DBSCAN Density (pts/um^2) |
|------|--------------|------------------|-------------|-------------------------------|--------------------------------|
| c2 | 27,155 | 26,389 | 290.12 | 93.6 | 91.0 |
| c3 | 47,682 | 45,024 | 287.49 | 165.9 | 156.6 |
| c5 | 45,257 | 43,258 | 358.02 | 126.4 | 120.8 |
| c6 | 38,461 | 36,527 | 290.59 | 132.4 | 125.7 |
| c7 | 30,379 | 29,243 | 353.56 | 85.9 | 82.7 |
| c10 | 47,417 | 45,745 | 283.90 | 167.0 | 161.1 |
| c11 | 40,626 | 38,839 | 318.01 | 127.8 | 122.1 |
| c12 | 22,919 | 22,312 | 240.43 | 95.3 | 92.8 |

**ISO Summary:**
- Pre-DBSCAN Density: **124.3 +/- 31.4 pts/um^2**
- Post-DBSCAN Density: **119.1 +/- 29.4 pts/um^2**

---

## EPS Sensitivity Comparison

### EPS Values Tested
| EPS_SCALE | Description |
|-----------|-------------|
| 2.0 | Tight clustering (more, smaller clusters) |
| 3.5 | Intermediate-tight |
| 4.0 | Baseline |
| 4.5 | Intermediate-loose |
| 8.0 | Loose clustering (fewer, larger clusters) |

### control_c21 Cluster Statistics by EPS

| EPS_SCALE | Actual eps | Total Clusters | Mean Size | Median Size | Clustered Points | Noise Points |
|-----------|------------|----------------|-----------|-------------|------------------|--------------|
| 2.0 | 16.83 | 1,720 | 7.2 | 5 | 12,312 | 4,100 |
| 3.5 | 29.46 | 1,188 | 13.2 | 9 | 15,721 | 691 |
| 4.0 | 33.67 | 1,042 | 15.4 | 10 | 15,998 | 414 |
| 4.5 | 37.87 | 940 | 17.2 | 10 | 16,164 | 248 |
| 8.0 | 67.33 | 655 | 24.3 | 14 | 16,323 | 89 |

### iso_c5 Cluster Statistics by EPS

| EPS_SCALE | Actual eps | Total Clusters | Mean Size | Clustered Points | Noise Points |
|-----------|------------|----------------|-----------|------------------|--------------|
| 2.0 | 13.45 | 3,636 | 8.1 | 29,623 | 15,634 |
| 3.5 | 23.54 | 2,300 | 18.2 | 41,896 | 3,361 |
| 4.0 | 26.91 | 1,946 | 22.2 | 43,258 | 1,999 |
| 4.5 | 30.27 | 1,684 | 26.2 | 44,055 | 1,202 |
| 8.0 | 53.81 | 1,012 | 43.9 | 44,907 | 350 |

---

## Output Files

### Cluster Size Distributions (`outputs/`)

Text files with cluster size histograms (bin width = 1):

**Target cells: iso_c5 and control_c21**

| File | Description |
|------|-------------|
| eps2_tight_*_distribution.txt | EPS_SCALE = 2.0 |
| eps3_sweep_*_distribution.txt | EPS_SCALE = 3.0 |
| eps3p5_sweep_*_distribution.txt | EPS_SCALE = 3.5 |
| eps4_baseline_*_distribution.txt | EPS_SCALE = 4.0 |
| eps4p5_sweep_*_distribution.txt | EPS_SCALE = 4.5 |
| eps5_sweep_*_distribution.txt | EPS_SCALE = 5.0 |
| eps8_loose_*_distribution.txt | EPS_SCALE = 8.0 |

### Cluster Visualizations (`outputs/`)

PNG images showing:
- Black background
- Neon green data points
- Blue density haze
- Red cluster outlines (convex hulls)
- White labels showing cluster size (RyR count)
- 400 nm scale bar

| File Pattern | Description |
|--------------|-------------|
| cluster_viz_*_eps2p0.png | Tight clustering |
| cluster_viz_*_eps3p5.png | Intermediate-tight |
| cluster_viz_*_eps4p0.png | Baseline |
| cluster_viz_*_eps4p5.png | Intermediate-loose |
| cluster_viz_*_eps8p0.png | Loose clustering |
| cluster_viz_*_rep.png | Representative region (control_c21) |

### Comparison Plots

| File | Description |
|------|-------------|
| EPS_comparison_4_vs_3p5.png | Bar chart comparing EPS=4.0 vs EPS=3.5 simulation cycle lengths |

---

## Key Findings

1. **Higher EPS = fewer, larger clusters** with less noise points
2. **Lower EPS = more, smaller clusters** with more noise points
3. **ISO cells have higher density** than Control cells (~124 vs ~70 pts/um^2)
4. **Post-DBSCAN density** is slightly lower than pre-DBSCAN due to noise removal

---

## Scripts

| Script | Description |
|--------|-------------|
| run_eps_sweep.py | Generate cluster size distribution files |
| visualize_clusters.py | Generate cluster visualization images |
| plot_eps_comparison.py | Compare simulation cycle lengths across EPS values |

---

## Date Generated
February 2026
