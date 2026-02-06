import os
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
    ("control", 5, 23),
    ("iso", 5, 1),
}

# Target cells for output (only these 2)
TARGET_CELLS = [
    ('control', '5min', 'c21', 'control_5min_c21_retained_pca.txt'),
    ('iso', '5min', 'c5', 'iso_5min_c5_retained_pca.txt'),
]

# EPS_SCALE values to sweep (this is the multiplier, NOT the raw eps)
# The notebook uses EPS_SCALE=4.0 as baseline
# Already generated: 2.0 (tight), 4.0 (baseline), 8.0 (loose)
# New values requested:
SCALE_VALUES = [3.0, 3.5, 4.5, 5.0]

# DBSCAN min_samples (same as notebook: DBSCAN_MIN_SAMPLES = 3)
MIN_SAMPLES = 3

# Binning
BIN_WIDTH = 1


def is_blacklisted(group, minutes, cell_num):
    return (group.lower(), int(minutes), int(cell_num)) in BLACKLIST


def dbscan_labels_ms_rule(coords, ms, eps_scale):
    """
    Adaptive eps rule from dSTORM FINAL notebook.
    eps = eps_scale * 5th percentile of positive ms-th nearest-neighbor distances.
    """
    coords = np.asarray(coords, dtype=float)
    n = len(coords)
    if n < 2:
        return np.zeros(1, dtype=int), 0.0

    k = min(max(2, ms + 1), n)  # including self
    nn = NearestNeighbors(n_neighbors=k).fit(coords)
    dists, _ = nn.kneighbors(coords)
    base = dists[:, 1:]  # drop self (col 0)
    col_idx = min(max(ms - 1, 0), base.shape[1] - 1)
    positive = base[:, col_idx]
    positive = positive[positive > 0]
    if positive.size == 0:
        return np.zeros(n, dtype=int), 0.0

    eps = float(np.percentile(positive, 5) * eps_scale)
    eps = max(eps, float(np.nextafter(0.0, 1.0)))
    labels = DBSCAN(eps=eps, min_samples=ms, metric='euclidean').fit_predict(coords)
    return labels.astype(int), eps


def get_cluster_size_distribution(labels, bin_width=1):
    valid_labels = labels[labels >= 0]
    if len(valid_labels) == 0:
        return np.array([]), np.array([]), np.array([])

    unique_labels, counts_per_cluster = np.unique(valid_labels, return_counts=True)
    max_size = counts_per_cluster.max()
    bins = np.arange(1, max_size + 2, bin_width)
    hist, bin_edges = np.histogram(counts_per_cluster, bins=bins)
    bin_centers = (bin_edges[:-1]).astype(int)
    return bin_centers, hist, counts_per_cluster


def save_distribution(filepath, group, cell_id, eps_actual, eps_scale,
                      clustering_type, bin_centers, counts, cluster_sizes):
    total_clusters = len(cluster_sizes)
    total_points = cluster_sizes.sum() if len(cluster_sizes) > 0 else 0

    with open(filepath, 'w') as f:
        f.write(f"# DBSCAN Parameter Sweep Results\n")
        f.write(f"# Cell: {group}_{cell_id}\n")
        f.write(f"# EPS_SCALE: {eps_scale}\n")
        f.write(f"# Actual Epsilon Used: {eps_actual:.4f}\n")
        f.write(f"# Clustering Type: {clustering_type}\n")
        f.write(f"# Min Samples: {MIN_SAMPLES}\n")
        f.write(f"# Bin Width: {BIN_WIDTH}\n")
        f.write(f"# Total Clusters: {total_clusters}\n")
        f.write(f"# Total Clustered Points: {total_points}\n")
        f.write(f"#\n")
        f.write(f"# ClusterSize\tCount\n")

        for size, count in zip(bin_centers, counts):
            if count > 0:
                f.write(f"{size}\t{count}\n")

    print(f"Saved: {filepath}")


# Validate target cells are not blacklisted
for group, time, cell_id, filename in TARGET_CELLS:
    cell_num = int(cell_id.replace('c', ''))
    minutes = int(time.replace('min', ''))
    if is_blacklisted(group, minutes, cell_num):
        raise ValueError(f"Target cell {group}_{cell_id} is blacklisted!")
    print(f"OK: {group}_{cell_id} is valid (not blacklisted)")

# Process each target cell
for group, time, cell_id, filename in TARGET_CELLS:
    filepath = os.path.join(INPUT_DIR, filename)

    if not os.path.exists(filepath):
        print(f"ERROR: File not found: {filepath}")
        continue

    df = pd.read_csv(filepath, sep='\t')
    coords = df[['x', 'y']].values

    print(f"\n{'='*60}")
    print(f"Processing: {group} {cell_id} ({len(coords)} points)")
    print(f"{'='*60}")

    for eps_scale in SCALE_VALUES:
        print(f"\n  EPS_SCALE = {eps_scale}...")

        labels, eps_actual = dbscan_labels_ms_rule(coords, ms=MIN_SAMPLES, eps_scale=eps_scale)

        print(f"    Actual eps used: {eps_actual:.4f}")

        bin_centers, counts, cluster_sizes = get_cluster_size_distribution(labels, bin_width=BIN_WIDTH)

        n_clusters = len(cluster_sizes)
        n_noise = (labels == -1).sum()
        n_clustered = (labels >= 0).sum()

        print(f"    Clusters: {n_clusters}")
        print(f"    Clustered points: {n_clustered}")
        print(f"    Noise points: {n_noise}")
        if n_clusters > 0:
            print(f"    Mean cluster size: {cluster_sizes.mean():.2f}")
            print(f"    Max cluster size: {cluster_sizes.max()}")

        # Format eps_scale for filename: 3.0->"3", 3.5->"3p5"
        if eps_scale == int(eps_scale):
            eps_str = str(int(eps_scale))
        else:
            eps_str = str(eps_scale).replace('.', 'p')
        out_filename = f"eps{eps_str}_sweep_{group}_{cell_id}_distribution.txt"
        out_path = os.path.join(OUTPUT_DIR, out_filename)

        save_distribution(out_path, group, cell_id, eps_actual, eps_scale,
                         "Sweep", bin_centers, counts, cluster_sizes)

print(f"\n{'='*60}")
print(f"COMPLETE! All distributions saved to: {OUTPUT_DIR}")
print(f"{'='*60}")

# Verify output files
print("\nGenerated files:")
for f in sorted(os.listdir(OUTPUT_DIR)):
    if f.endswith('.txt'):
        fpath = os.path.join(OUTPUT_DIR, f)
        size = os.path.getsize(fpath)
        print(f"  {f} ({size} bytes)")
