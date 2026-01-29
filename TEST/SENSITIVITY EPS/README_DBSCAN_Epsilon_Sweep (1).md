# DBSCAN Epsilon Parameter Sweep Instructions

## Objective

Run a parameter sweep on DBSCAN epsilon (eps) to compare cluster size distributions under:
- **Tight clustering** (smaller eps → more, smaller clusters)
- **Loose clustering** (larger eps → fewer, larger clusters)

Current eps = 4. Test values on both ends of the spectrum.

---

## Target Cells for Output

Only output distributions for these 2 cells:

| Group | Cell ID | File |
|-------|---------|------|
| **Control** | c21 | `control_5min_c21_retained_pca.txt` |
| **Iso** | c5 | `iso_5min_c5_retained_pca.txt` |

---

## File Locations

| Item | Path |
|------|------|
| **Source Data (14 usable cells)** | `C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup\` |
| **Notebook to Run** | `C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\dSTORM FINAL.ipynb` |
| **Output Directory** | `C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\outputs\` |

**IMPORTANT:** Use the `retained_txt_pca_backup` directory, NOT the main `retained_txt_pca` directory (which only has 11 cells with renumbered IDs and is missing 3 ISO cells).

---

## The 14 Usable Cells

Files are named `{condition}_5min_c{N}_retained_pca.txt` (tab-separated, columns: x, y, photons, precision, frame).

### Control Group (6 cells)

| # | File | Cell ID |
|---|------|---------|
| 1 | `control_5min_c13_retained_pca.txt` | c13 |
| 2 | `control_5min_c14_retained_pca.txt` | c14 |
| 3 | `control_5min_c15_retained_pca.txt` | c15 |
| 4 | `control_5min_c17_retained_pca.txt` | c17 |
| 5 | `control_5min_c19_retained_pca.txt` | c19 |
| 6 | `control_5min_c21_retained_pca.txt` | **c21** ← TARGET |

### Iso Group (8 cells)

| # | File | Cell ID |
|---|------|---------|
| 7 | `iso_5min_c2_retained_pca.txt` | c2 |
| 8 | `iso_5min_c3_retained_pca.txt` | c3 |
| 9 | `iso_5min_c5_retained_pca.txt` | **c5** ← TARGET |
| 10 | `iso_5min_c6_retained_pca.txt` | c6 |
| 11 | `iso_5min_c7_retained_pca.txt` | c7 |
| 12 | `iso_5min_c10_retained_pca.txt` | c10 |
| 13 | `iso_5min_c11_retained_pca.txt` | c11 |
| 14 | `iso_5min_c12_retained_pca.txt` | c12 |

---

## Blacklisted Cells (DO NOT USE)

These 2 cells must be excluded:

```python
BLACKLIST = {
    ("control", 5, 23),  # control_5min_c23_retained_pca.txt
    ("iso", 5, 1),       # iso_5min_c1_retained_pca.txt
}
```

---

## Area/Density Info

Cell area and density information comes from `_filter_report.txt` files in the same backup directory (NOT `_area_periphery` files).

---

## Parameter Values to Test

| Parameter | Current | Tight Clustering | Loose Clustering |
|-----------|---------|------------------|------------------|
| **eps** | 4.0 | **2.0** | **8.0** |

**Note:** Adjust these if needed based on your data scale. The key is:
- Tight (eps=2): Smaller neighborhood → more stringent clustering → more small clusters
- Loose (eps=8): Larger neighborhood → more permissive clustering → fewer large clusters

---

## Required Output Files (4 total)

**Binning = 1** (each bin represents exactly 1 RyR per cluster)

| Filename | Description |
|----------|-------------|
| `eps2_tight_control_c21_distribution.txt` | Control c21, eps=2 (tight clustering) |
| `eps2_tight_iso_c5_distribution.txt` | Iso c5, eps=2 (tight clustering) |
| `eps8_loose_control_c21_distribution.txt` | Control c21, eps=8 (loose clustering) |
| `eps8_loose_iso_c5_distribution.txt` | Iso c5, eps=8 (loose clustering) |

---

## Output File Format

Each text file should contain cluster size bins and counts with **bin width = 1**:

```
# DBSCAN Parameter Sweep Results
# Cell: control_c21 (or iso_c5)
# Epsilon: 2.0 (or 8.0)
# Clustering Type: Tight (or Loose)
# Bin Width: 1
# Total Clusters: [N]
# Total Clustered Points: [N]
#
# Bin (Cluster Size)    Count
1    45
2    23
3    18
4    12
5    8
6    5
...
```

---

## Step-by-Step Instructions for Claude Code

### Step 1: Setup

```python
import os
import re
import numpy as np
import pandas as pd
from sklearn.cluster import DBSCAN
from sklearn.neighbors import NearestNeighbors

# Paths
INPUT_DIR = r"C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup"
OUTPUT_DIR = r"C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\outputs"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# Blacklisted cells - DO NOT USE
BLACKLIST = {
    ("control", 5, 23),  # control_5min_c23_retained_pca.txt
    ("iso", 5, 1),       # iso_5min_c1_retained_pca.txt
}

# The 14 usable cells (for reference/validation)
VALID_CELLS = [
    # Control (6 cells)
    ('control', '5min', 'c13'),
    ('control', '5min', 'c14'),
    ('control', '5min', 'c15'),
    ('control', '5min', 'c17'),
    ('control', '5min', 'c19'),
    ('control', '5min', 'c21'),
    # Iso (8 cells)
    ('iso', '5min', 'c2'),
    ('iso', '5min', 'c3'),
    ('iso', '5min', 'c5'),
    ('iso', '5min', 'c6'),
    ('iso', '5min', 'c7'),
    ('iso', '5min', 'c10'),
    ('iso', '5min', 'c11'),
    ('iso', '5min', 'c12'),
]

# Target cells for output (only these 2)
TARGET_CELLS = [
    ('control', '5min', 'c21', 'control_5min_c21_retained_pca.txt'),
    ('iso', '5min', 'c5', 'iso_5min_c5_retained_pca.txt'),
]

# Epsilon values to test
EPS_VALUES = {
    'tight': 2.0,   # Smaller eps → tighter clustering
    'loose': 8.0,   # Larger eps → looser clustering
}

# DBSCAN min_samples (keep same as original analysis)
MIN_SAMPLES = 3

# Binning
BIN_WIDTH = 1
```

### Step 2: Blacklist Check Function

```python
def is_blacklisted(group, minutes, cell_num):
    """Check if a cell is in the blacklist."""
    return (group.lower(), int(minutes), int(cell_num)) in BLACKLIST

def parse_filename(filename):
    """Parse cell info from filename. Returns (group, time, cell_id, cell_num) or None."""
    match = re.match(r'^(iso|control)_(\d+)min_c(\d+)_retained_pca\.txt$', filename, re.IGNORECASE)
    if match:
        group = match.group(1).lower()
        minutes = int(match.group(2))
        cell_num = int(match.group(3))
        cell_id = f"c{cell_num}"
        time = f"{minutes}min"
        return group, time, cell_id, cell_num
    return None
```

### Step 3: Define DBSCAN Function

```python
def run_dbscan(coords, eps, min_samples):
    """
    Run DBSCAN with specified parameters.
    Returns cluster labels (-1 = noise).
    """
    db = DBSCAN(eps=eps, min_samples=min_samples, metric='euclidean')
    labels = db.fit_predict(coords)
    return labels

def get_cluster_size_distribution(labels, bin_width=1):
    """
    Get cluster size distribution with specified bin width.
    Returns (bins, counts, cluster_sizes) where bins are cluster sizes.
    """
    # Filter out noise (label = -1)
    valid_labels = labels[labels >= 0]
    
    if len(valid_labels) == 0:
        return np.array([]), np.array([]), np.array([])
    
    # Count points per cluster
    unique_labels, counts_per_cluster = np.unique(valid_labels, return_counts=True)
    
    # Create histogram of cluster sizes with bin_width = 1
    max_size = counts_per_cluster.max()
    bins = np.arange(1, max_size + 2, bin_width)  # 1, 2, 3, ..., max_size+1
    
    hist, bin_edges = np.histogram(counts_per_cluster, bins=bins)
    
    # Bin centers (cluster sizes)
    bin_centers = (bin_edges[:-1]).astype(int)
    
    return bin_centers, hist, counts_per_cluster
```

### Step 4: Process Each Target Cell at Each Epsilon

```python
def save_distribution(filepath, group, cell_id, eps, clustering_type, 
                      bin_centers, counts, cluster_sizes):
    """Save distribution to text file with metadata header."""
    
    total_clusters = len(cluster_sizes)
    total_points = cluster_sizes.sum() if len(cluster_sizes) > 0 else 0
    
    with open(filepath, 'w') as f:
        f.write(f"# DBSCAN Parameter Sweep Results\n")
        f.write(f"# Cell: {group}_{cell_id}\n")
        f.write(f"# Epsilon: {eps}\n")
        f.write(f"# Clustering Type: {clustering_type}\n")
        f.write(f"# Min Samples: {MIN_SAMPLES}\n")
        f.write(f"# Bin Width: {BIN_WIDTH}\n")
        f.write(f"# Total Clusters: {total_clusters}\n")
        f.write(f"# Total Clustered Points: {total_points}\n")
        f.write(f"#\n")
        f.write(f"# ClusterSize\tCount\n")
        
        for size, count in zip(bin_centers, counts):
            if count > 0:  # Only write non-zero bins
                f.write(f"{size}\t{count}\n")
    
    print(f"Saved: {filepath}")


# Validate target cells are not blacklisted
for group, time, cell_id, filename in TARGET_CELLS:
    cell_num = int(cell_id.replace('c', ''))
    minutes = int(time.replace('min', ''))
    if is_blacklisted(group, minutes, cell_num):
        raise ValueError(f"Target cell {group}_{cell_id} is blacklisted!")
    print(f"✓ {group}_{cell_id} is valid (not blacklisted)")

# Process each target cell
for group, time, cell_id, filename in TARGET_CELLS:
    # Load data
    filepath = os.path.join(INPUT_DIR, filename)
    
    if not os.path.exists(filepath):
        print(f"ERROR: File not found: {filepath}")
        continue
    
    # Read tab-separated file (columns: x, y, photons, precision, frame)
    df = pd.read_csv(filepath, sep='\t')
    coords = df[['x', 'y']].values
    
    print(f"\n{'='*60}")
    print(f"Processing: {group} {cell_id} ({len(coords)} points)")
    print(f"{'='*60}")
    
    # Run DBSCAN at each epsilon
    for clustering_type, eps in EPS_VALUES.items():
        print(f"\n  Epsilon = {eps} ({clustering_type} clustering)...")
        
        # Run DBSCAN
        labels = run_dbscan(coords, eps=eps, min_samples=MIN_SAMPLES)
        
        # Get distribution
        bin_centers, counts, cluster_sizes = get_cluster_size_distribution(labels, bin_width=BIN_WIDTH)
        
        # Summary stats
        n_clusters = len(cluster_sizes)
        n_noise = (labels == -1).sum()
        n_clustered = (labels >= 0).sum()
        
        print(f"    Clusters: {n_clusters}")
        print(f"    Clustered points: {n_clustered}")
        print(f"    Noise points: {n_noise}")
        if n_clusters > 0:
            print(f"    Mean cluster size: {cluster_sizes.mean():.2f}")
            print(f"    Max cluster size: {cluster_sizes.max()}")
        
        # Save to file
        out_filename = f"eps{int(eps)}_{clustering_type}_{group}_{cell_id}_distribution.txt"
        out_path = os.path.join(OUTPUT_DIR, out_filename)
        
        save_distribution(out_path, group, cell_id, eps, clustering_type.capitalize(),
                         bin_centers, counts, cluster_sizes)

print(f"\n{'='*60}")
print(f"COMPLETE! All distributions saved to: {OUTPUT_DIR}")
print(f"{'='*60}")
```

### Step 4: Verify Output Files

```python
# List all output files
print("\nGenerated files:")
for f in sorted(os.listdir(OUTPUT_DIR)):
    if f.endswith('.txt'):
        fpath = os.path.join(OUTPUT_DIR, f)
        size = os.path.getsize(fpath)
        print(f"  {f} ({size} bytes)")
```

---

## Alternative: Modify Existing Notebook

If running the existing notebook `dSTORM FINAL.ipynb`, modify these parameters:

### Find and Change Epsilon

Look for this line (around line 273 in your original code):
```python
EPS_SCALE = 4.00
```

Or in the DBSCAN call:
```python
DBSCAN(eps=eps, min_samples=ms, metric='euclidean')
```

### Run Twice

1. **First run:** Set eps-related parameter to produce TIGHT clustering (eps=2)
   - Save outputs with "tight" or "eps2" in filename

2. **Second run:** Set eps-related parameter to produce LOOSE clustering (eps=8)
   - Save outputs with "loose" or "eps8" in filename

---

## Expected Results Comparison

| Metric | Tight (eps=2) | Loose (eps=8) |
|--------|---------------|---------------|
| Number of clusters | **More** | **Fewer** |
| Mean cluster size | **Smaller** | **Larger** |
| Max cluster size | **Smaller** | **Larger** |
| Noise points | **More** | **Fewer** |

---

## Summary of Output Files

After running, you should have **4 text files** in the output directory:

```
C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\outputs\
    ├── eps2_tight_control_c21_distribution.txt
    ├── eps2_tight_iso_c5_distribution.txt
    ├── eps8_loose_control_c21_distribution.txt
    └── eps8_loose_iso_c5_distribution.txt
```

Each file contains:
- Header with metadata (eps value, cell ID, clustering type)
- Two columns: `ClusterSize` and `Count`
- **Bin width = 1** (each row is exactly 1 RyR per cluster)

---

## Notes

- **min_samples** is kept at 3 (same as original analysis)
- **Bin width = 1** means each row represents clusters of exactly that size (1 RyR, 2 RyR, 3 RyR, etc.)
- The distributions can be directly compared or plotted as histograms
- Larger eps differences (e.g., eps=1 vs eps=10) will show more dramatic differences if eps=2 vs eps=8 doesn't show enough variation
