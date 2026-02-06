"""
Cluster visualization for dSTORM RyR data.
Shows clustering at different EPS values with:
- Black background
- Neon green points
- Blue density haze
- Red cluster outlines
- Cluster labels with RyR counts
"""
import matplotlib
matplotlib.use('Agg')
import numpy as np
import pandas as pd
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon
from matplotlib.collections import PatchCollection
from sklearn.cluster import DBSCAN
from sklearn.neighbors import NearestNeighbors
from scipy.spatial import ConvexHull
from scipy.ndimage import gaussian_filter
import os

# === Paths ===
INPUT_DIR = r"C:\Users\venturasubirav2\Downloads\Final dSTORM analyis\retained_txt_pca_backup"
OUTPUT_DIR = r"C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\outputs"
os.makedirs(OUTPUT_DIR, exist_ok=True)

# === Parameters ===
MIN_SAMPLES = 3
EPS_SCALES = [3.5, 4.0, 4.5]
WINDOW_SIZE = 1400  # nm

# Target cells
TARGET_CELLS = [
    # ("iso", "c5", "iso_5min_c5_retained_pca.txt"),
    ("control", "c21", "control_5min_c21_retained_pca.txt"),
]


def compute_eps(coords, ms, eps_scale):
    """Compute adaptive eps using ms-th NN rule."""
    coords = np.asarray(coords, dtype=float)
    n = coords.shape[0]
    k = min(max(2, ms + 1), n)
    nn = NearestNeighbors(n_neighbors=k).fit(coords)
    dists, _ = nn.kneighbors(coords)
    base = dists[:, 1:]
    col_idx = min(max(ms - 1, 0), base.shape[1] - 1)
    positive = base[:, col_idx]
    positive = positive[positive > 0]
    if positive.size == 0:
        return 0.0
    eps = float(np.percentile(positive, 5) * eps_scale)
    return max(eps, float(np.nextafter(0.0, 1.0)))


def run_dbscan(coords, eps, min_samples):
    """Run DBSCAN and return labels."""
    return DBSCAN(eps=eps, min_samples=min_samples, metric='euclidean').fit_predict(coords)


def get_cluster_hull(points):
    """Get convex hull of cluster points."""
    if len(points) < 3:
        return None
    try:
        hull = ConvexHull(points)
        return points[hull.vertices]
    except:
        return None


def create_density_image(coords, xlim, ylim, resolution=500, sigma=15):
    """Create a density heatmap for the blue haze effect."""
    x_bins = np.linspace(xlim[0], xlim[1], resolution)
    y_bins = np.linspace(ylim[0], ylim[1], resolution)

    # Filter points within the window
    mask = ((coords[:, 0] >= xlim[0]) & (coords[:, 0] <= xlim[1]) &
            (coords[:, 1] >= ylim[0]) & (coords[:, 1] <= ylim[1]))
    pts = coords[mask]

    if len(pts) == 0:
        return np.zeros((resolution, resolution)), x_bins, y_bins

    # Create 2D histogram
    H, xedges, yedges = np.histogram2d(pts[:, 0], pts[:, 1], bins=[x_bins, y_bins])

    # Apply Gaussian smoothing for the haze effect
    H_smooth = gaussian_filter(H.T, sigma=sigma)

    return H_smooth, x_bins, y_bins


def find_interesting_region(coords, labels, window_size):
    """Find a region with good cluster density for visualization."""
    half_win = window_size / 2

    # Find clusters and their centers
    unique_labels = set(labels)
    unique_labels.discard(-1)

    if len(unique_labels) == 0:
        # No clusters, use densest region of data
        center_x = np.median(coords[:, 0])
        center_y = np.median(coords[:, 1])
    else:
        # Find the largest clusters and center on them
        cluster_info = []
        for label in unique_labels:
            cluster_pts = coords[labels == label]
            cluster_info.append({
                'label': label,
                'center': cluster_pts.mean(axis=0),
                'size': len(cluster_pts)
            })

        # Sort by size, get top clusters
        cluster_info.sort(key=lambda x: x['size'], reverse=True)
        top_clusters = cluster_info[:min(5, len(cluster_info))]

        # Find region that captures the most large clusters
        best_center = None
        best_score = 0

        for anchor in top_clusters:
            test_center = anchor['center']
            xlim_test = (test_center[0] - half_win, test_center[0] + half_win)
            ylim_test = (test_center[1] - half_win, test_center[1] + half_win)

            # Score: sum of cluster sizes within this window
            score = 0
            for c in cluster_info:
                cx, cy = c['center']
                if xlim_test[0] <= cx <= xlim_test[1] and ylim_test[0] <= cy <= ylim_test[1]:
                    score += c['size']

            if score > best_score:
                best_score = score
                best_center = test_center

        if best_center is not None:
            center_x, center_y = best_center
        else:
            center_x = np.median(coords[:, 0])
            center_y = np.median(coords[:, 1])

    # Define window
    xlim = (center_x - half_win, center_x + half_win)
    ylim = (center_y - half_win, center_y + half_win)

    return xlim, ylim


def plot_cluster_visualization(coords, labels, xlim, ylim, eps_scale, actual_eps,
                                cell_name, output_path):
    """Create the cluster visualization plot."""

    fig, ax = plt.subplots(figsize=(10, 10))
    ax.set_facecolor('black')
    fig.patch.set_facecolor('black')

    # Filter points within window
    mask = ((coords[:, 0] >= xlim[0]) & (coords[:, 0] <= xlim[1]) &
            (coords[:, 1] >= ylim[0]) & (coords[:, 1] <= ylim[1]))

    window_coords = coords[mask]
    window_labels = labels[mask]

    # Create and plot density haze (blue)
    density, x_bins, y_bins = create_density_image(coords, xlim, ylim, resolution=400, sigma=12)

    # Normalize and apply blue colormap
    if density.max() > 0:
        density_norm = density / density.max()
        # Create custom blue colormap from black to blue
        from matplotlib.colors import LinearSegmentedColormap
        colors_blue = [(0, 0, 0), (0, 0, 0.3), (0, 0.2, 0.6), (0, 0.4, 1.0)]
        blue_cmap = LinearSegmentedColormap.from_list('blue_haze', colors_blue)

        ax.imshow(density_norm, extent=[xlim[0], xlim[1], ylim[0], ylim[1]],
                  origin='lower', cmap=blue_cmap, alpha=0.9, aspect='equal')

    # Plot points in neon green
    ax.scatter(window_coords[:, 0], window_coords[:, 1],
               c='#39FF14', s=3, alpha=0.9, zorder=3)

    # Find clusters in window and draw outlines
    unique_labels = set(window_labels)
    unique_labels.discard(-1)

    cluster_info = []

    for label in unique_labels:
        cluster_mask = window_labels == label
        cluster_pts = window_coords[cluster_mask]
        n_points = len(cluster_pts)

        if n_points >= 3:
            # Get convex hull
            hull_pts = get_cluster_hull(cluster_pts)

            if hull_pts is not None:
                # Draw red outline
                hull_closed = np.vstack([hull_pts, hull_pts[0]])
                ax.plot(hull_closed[:, 0], hull_closed[:, 1],
                       color='red', linewidth=1.5, alpha=0.9, zorder=4)

                # Store info for labeling (label clusters with 10+ points)
                if n_points >= 10:
                    center = cluster_pts.mean(axis=0)
                    cluster_info.append((center, n_points, label))

    # Add labels for larger clusters
    for center, n_points, label in cluster_info:
        ax.text(center[0], center[1] + 30, f'{n_points} RyR',
                color='white', fontsize=10, fontweight='bold',
                ha='center', va='bottom', zorder=5)

    # Add scale bar (400 nm)
    scale_bar_length = 400
    scale_bar_x = xlim[0] + 100
    scale_bar_y = ylim[0] + 80
    ax.plot([scale_bar_x, scale_bar_x + scale_bar_length], [scale_bar_y, scale_bar_y],
            color='white', linewidth=3, zorder=6)
    ax.text(scale_bar_x + scale_bar_length/2, scale_bar_y - 40, '400 nm',
            color='white', fontsize=12, ha='center', va='top', fontweight='bold', zorder=6)

    # Set limits and remove axes
    ax.set_xlim(xlim)
    ax.set_ylim(ylim)
    ax.set_aspect('equal')
    ax.axis('off')

    # Add title
    title = f'{cell_name} | EPS_SCALE = {eps_scale}'
    ax.set_title(title, color='white', fontsize=14, fontweight='bold', pad=10)

    plt.tight_layout()
    plt.savefig(output_path, dpi=300, bbox_inches='tight', facecolor='black')
    plt.close()

    print(f"  Saved: {os.path.basename(output_path)}")
    return len(unique_labels), len(window_coords)


# === Main processing ===
print("="*60)
print("Cluster Visualization Generator")
print("="*60)

# Use same windows as previous runs for consistency
FIXED_WINDOWS = {
    'iso_c5': ((35459, 36859), (41599, 42999)),
    'control_c21': ((13063, 14463), (10461, 11861)),  # More representative region
}

for group, cell_id, filename in TARGET_CELLS:
    filepath = os.path.join(INPUT_DIR, filename)

    if not os.path.exists(filepath):
        print(f"ERROR: File not found: {filepath}")
        continue

    df = pd.read_csv(filepath, sep='\t')
    coords = df[['x', 'y']].values
    cell_name = f"{group}_{cell_id}"

    print(f"\n{'='*60}")
    print(f"Processing: {cell_name} ({len(coords)} total points)")
    print(f"{'='*60}")

    # Use fixed windows for consistency across all EPS values
    if cell_name in FIXED_WINDOWS:
        xlim, ylim = FIXED_WINDOWS[cell_name]
    else:
        # Fallback: find the window using EPS=4.0
        eps_4 = compute_eps(coords, MIN_SAMPLES, 4.0)
        labels_4 = run_dbscan(coords, eps_4, MIN_SAMPLES)
        xlim, ylim = find_interesting_region(coords, labels_4, WINDOW_SIZE)

    print(f"  Window: x=[{xlim[0]:.0f}, {xlim[1]:.0f}], y=[{ylim[0]:.0f}, {ylim[1]:.0f}]")

    # Generate visualization for each EPS value
    for eps_scale in EPS_SCALES:
        print(f"\n  EPS_SCALE = {eps_scale}...")

        actual_eps = compute_eps(coords, MIN_SAMPLES, eps_scale)
        labels = run_dbscan(coords, actual_eps, MIN_SAMPLES)

        print(f"    Actual eps = {actual_eps:.2f}")

        # Format eps for filename
        eps_str = str(eps_scale).replace('.', 'p')
        output_path = os.path.join(OUTPUT_DIR,
                                   f"cluster_viz_{cell_name}_eps{eps_str}_rep.png")

        n_clusters, n_points = plot_cluster_visualization(
            coords, labels, xlim, ylim, eps_scale, actual_eps, cell_name, output_path)

        print(f"    Clusters in window: {n_clusters}, Points: {n_points}")

print(f"\n{'='*60}")
print("COMPLETE! Visualizations saved to outputs folder.")
print("="*60)
