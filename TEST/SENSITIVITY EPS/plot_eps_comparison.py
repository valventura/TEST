"""
Combined plot of EPS=4 and EPS=3.5 simulation cycle length data.
Shows mean ± SD for all 8 scenarios at both epsilon values.
"""
import matplotlib
matplotlib.use('Agg')  # Non-interactive backend
import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
import os

# === EPS=3.5 data (extracted from CL(t)_1.txt files) ===
# Values extracted from "Analaysis for t>6000 ms" section of each file
# Rounded to 1 decimal place
eps_3p5_data = {
    1: {'mean': 457.8, 'sd': 10.5},
    2: {'mean': 483.8, 'sd': 38.9},
    3: {'mean': 332.3, 'sd': 7.2},
    4: {'mean': 360.2, 'sd': 12.1},
    5: {'mean': 296.2, 'sd': 3.8},
    6: {'mean': 280.7, 'sd': 13.6},
    7: {'mean': 273.2, 'sd': 3.1},
    8: {'mean': 238.0, 'sd': 9.2},
}

# === Load EPS=4 data from Excel ===
excel_path = r"C:\Users\venturasubirav2\claude\TEST\Analysis_simulations_dSTORM_paper_v01 (1).xlsx"
df = pd.read_excel(excel_path)

# Extract EPS=4 means and SDs from columns 1-8
eps_4_means = []
eps_4_sds = []
for i in range(1, 9):
    if i in df.columns:
        eps_4_means.append(df[i].iloc[0])
        eps_4_sds.append(df[i].iloc[1])

# Convert EPS=3.5 data to arrays
eps_3p5_means = [eps_3p5_data[i]['mean'] for i in range(1, 9)]
eps_3p5_sds = [eps_3p5_data[i]['sd'] for i in range(1, 9)]

# === Create the plot ===
fig, ax = plt.subplots(figsize=(14, 8))

# Bar positioning
bar_width = 0.35
group_gap = 0.8  # Gap between basal and bAR groups

# X positions for scenarios 1-4 (Basal)
x_basal = np.arange(4)
# X positions for scenarios 5-8 (bAR) with gap
x_bar = np.arange(4, 8) + group_gap

x_scenarios = np.concatenate([x_basal, x_bar])

# Colors for EPS values
color_eps4 = '#1f77b4'    # Blue for EPS=4
color_eps3p5 = '#ff7f0e'  # Orange for EPS=3.5

# Plot EPS=4 bars (left side of each pair)
bars_eps4 = ax.bar(x_scenarios - bar_width/2, eps_4_means, width=bar_width,
                   label='EPS = 4.0', color=color_eps4, alpha=0.8,
                   edgecolor='black', linewidth=1.2)
ax.errorbar(x_scenarios - bar_width/2, eps_4_means, yerr=eps_4_sds,
            fmt='none', color='black', capsize=4, elinewidth=1.5, capthick=1.2)

# Plot EPS=3.5 bars (right side of each pair)
bars_eps3p5 = ax.bar(x_scenarios + bar_width/2, eps_3p5_means, width=bar_width,
                     label='EPS = 3.5', color=color_eps3p5, alpha=0.8,
                     edgecolor='black', linewidth=1.2)
ax.errorbar(x_scenarios + bar_width/2, eps_3p5_means, yerr=eps_3p5_sds,
            fmt='none', color='black', capsize=4, elinewidth=1.5, capthick=1.2)

# Add value labels on top of bars
for i, (pos, mean4, sd4, mean3p5, sd3p5) in enumerate(zip(x_scenarios, eps_4_means, eps_4_sds, eps_3p5_means, eps_3p5_sds)):
    # EPS=4 label
    ax.text(pos - bar_width/2, mean4 + sd4 + 8, f'{mean4:.1f}',
            ha='center', va='bottom', fontsize=9, fontweight='bold', color=color_eps4)
    # EPS=3.5 label
    ax.text(pos + bar_width/2, mean3p5 + sd3p5 + 8, f'{mean3p5:.1f}',
            ha='center', va='bottom', fontsize=9, fontweight='bold', color=color_eps3p5)

# Formatting
ax.set_xlabel('Scenario', fontsize=18, fontweight='bold')
ax.set_ylabel('AP Cycle Length (ms)', fontsize=18, fontweight='bold')
ax.set_title('Mean Cycle Length ± SD: EPS = 4.0 vs EPS = 3.5', fontsize=20, fontweight='bold', pad=16)

# X-axis ticks
ax.set_xticks(x_scenarios)
ax.set_xticklabels([f'{i+1}' for i in range(8)], fontsize=14, fontweight='bold')

ax.set_ylim(0, 550)

# Legend
ax.legend(loc='upper right', fontsize=14, framealpha=0.9)

# Make tick labels bold
ax.tick_params(axis='y', labelsize=12, width=2, length=6)
for tick in ax.get_yticklabels():
    tick.set_fontweight('bold')

# Add dividing line between Basal and bAR
divider_x = (x_basal[-1] + x_bar[0]) / 2
ax.axvline(x=divider_x, color='gray', linestyle='--', alpha=0.5, linewidth=1.5)

# Add group labels
ax.text(np.mean(x_basal), -35, 'Basal', ha='center', fontsize=14, fontweight='bold')
ax.text(np.mean(x_bar), -35, 'bAR', ha='center', fontsize=14, fontweight='bold')

# Grid and background
ax.grid(True, axis='y', linestyle='--', alpha=0.3)
ax.set_axisbelow(True)
ax.set_facecolor('#fafafa')

plt.tight_layout()

# Save figure
save_path = r"C:\Users\venturasubirav2\claude\TEST\SENSITIVITY EPS\outputs\EPS_comparison_4_vs_3p5.png"
plt.savefig(save_path, dpi=300, bbox_inches='tight')
print(f"Figure saved to: {save_path}")
plt.close()

# Print comparison table
print("\n" + "="*70)
print("Comparison: EPS=4.0 vs EPS=3.5")
print("="*70)
print(f"{'Scenario':<10} {'EPS=4 Mean':<12} {'EPS=4 SD':<10} {'EPS=3.5 Mean':<14} {'EPS=3.5 SD':<12} {'Diff':<8}")
print("-"*70)
for i in range(8):
    diff = eps_3p5_means[i] - eps_4_means[i]
    condition = "Basal" if i < 4 else "bAR"
    print(f"{i+1} ({condition}){'':<3} {eps_4_means[i]:<12.1f} {eps_4_sds[i]:<10.1f} {eps_3p5_means[i]:<14.1f} {eps_3p5_sds[i]:<12.1f} {diff:+.1f}")

print("\n" + "="*70)
print("Summary:")
print("-"*70)
print(f"Basal (1-4):  EPS=4 avg = {np.mean(eps_4_means[:4]):.1f} ms, EPS=3.5 avg = {np.mean(eps_3p5_means[:4]):.1f} ms")
print(f"bAR (5-8):    EPS=4 avg = {np.mean(eps_4_means[4:]):.1f} ms, EPS=3.5 avg = {np.mean(eps_3p5_means[4:]):.1f} ms")
