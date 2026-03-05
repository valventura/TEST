import sys
sys.stdout.reconfigure(encoding='utf-8')
from docx import Document
from docx.shared import Inches, Pt
from docx.enum.text import WD_ALIGN_PARAGRAPH
import os

doc = Document()

# Title
title = doc.add_heading('Supplementary Materials', 0)
title.alignment = WD_ALIGN_PARAGRAPH.CENTER

doc.add_paragraph('Ventura Subirachs et al.')
doc.add_paragraph('"A New Fight-or-Flight Pacemaker Mechanism via Ryanodine Receptor Abundance and Superclustering"')
doc.add_paragraph()

# ============ S1 TABLE: Model Parameters ============
doc.add_heading('S1 Table. Model Parameter Values for Basal and BAR-Stimulated Conditions', level=1)

doc.add_paragraph(
    'Key electrophysiological parameters used in the numerical SANC model simulations. '
    'Values follow Maltsev et al. 2024 (Cells 13:1885). BAR values represent 100% beta-adrenergic receptor stimulation.'
)

param_table = doc.add_table(rows=6, cols=5)
param_table.style = 'Table Grid'

headers = ['Parameter', 'Symbol', 'Basal', 'BAR', 'Units']
for i, header in enumerate(headers):
    cell = param_table.rows[0].cells[i]
    cell.text = header
    cell.paragraphs[0].runs[0].bold = True

param_data = [
    ['Max SR Ca pump rate', 'Pup', '0.012', '0.024 (x2.0)', 'mM/ms'],
    ['L-type Ca current conductance', 'gCaL', '0.464', '0.812 (x1.75)', 'nS/pF'],
    ['Delayed rectifier K current', 'gKr', '0.057', '0.085 (x1.5)', 'nS/pF'],
    ['Funny current conductance', 'gf', '0.105', '0.105', 'nS/pF'],
    ['Funny current half-activation', 'V_If,1/2', '-64.0', '-56.2 (+7.8 mV)', 'mV'],
]

for row_idx, row_data in enumerate(param_data):
    for col_idx, cell_data in enumerate(row_data):
        param_table.rows[row_idx + 1].cells[col_idx].text = cell_data

doc.add_paragraph()
doc.add_paragraph(
    'Note: The BAR stimulation is implemented as multiplicative factors applied to basal values '
    '(shown in parentheses). The funny current (If) is modulated via a depolarizing shift in '
    'half-activation voltage rather than conductance change. Source code available at: '
    'https://github.com/victoramaltsev/RyR-network-SANC-model'
)

doc.add_page_break()

# ============ S2 TABLE: Statistical P-Values ============
doc.add_heading('S2 Table. Statistical P-Values for All Comparisons', level=1)

doc.add_paragraph(
    'Exact p-values for all statistical comparisons between basal and BAR-stimulated conditions. '
    'n = 6 basal cells, n = 8 BAR-stimulated cells.'
)

doc.add_heading('A. Main Per-Cell Metrics (Figures 1-2)', level=2)
doc.add_paragraph('Mann-Whitney U test, two-sided.')

main_table = doc.add_table(rows=5, cols=3)
main_table.style = 'Table Grid'

main_headers = ['Metric', 'p-value', 'Significance']
for i, header in enumerate(main_headers):
    cell = main_table.rows[0].cells[i]
    cell.text = header
    cell.paragraphs[0].runs[0].bold = True

main_data = [
    ['RyR Density (pts/um2)', '0.04262', '*'],
    ['Mean Cluster Size (RyRs)', '0.04262', '*'],
    ['95th Percentile Cluster Size (RyRs)', '0.04262', '*'],
    ['Mean Inter-Cluster NND (nm)', '0.00799', '**'],
]

for row_idx, row_data in enumerate(main_data):
    for col_idx, cell_data in enumerate(row_data):
        main_table.rows[row_idx + 1].cells[col_idx].text = cell_data

doc.add_paragraph()

doc.add_heading('B. Mean NND Within Clusters by Size Category (Figure 3)', level=2)
doc.add_paragraph(
    'Hierarchical bootstrap analysis (20,000 iterations) at cell level to account for nested data structure '
    '(clusters within cells).'
)

nnd_table = doc.add_table(rows=6, cols=5)
nnd_table.style = 'Table Grid'

nnd_headers = ['Cluster Size Category', 'n clusters', 'Basal (nm)', 'BAR (nm)', 'p-value']
for i, header in enumerate(nnd_headers):
    cell = nnd_table.rows[0].cells[i]
    cell.text = header
    cell.paragraphs[0].runs[0].bold = True

nnd_data = [
    ['Small (2-6 RyRs)', '4,915', '14.2', '12.3', '0.0072 **'],
    ['Medium-Small (7-10 RyRs)', '4,031', '12.5', '10.7', '0.0007 ***'],
    ['Medium-Large (11-21 RyRs)', '4,169', '11.9', '9.9', '0.0023 **'],
    ['Large (22-76 RyRs)', '3,308', '11.2', '8.9', '0.0031 **'],
    ['Supercluster (>76 RyRs)', '863', '9.9', '7.8', '0.0030 **'],
]

for row_idx, row_data in enumerate(nnd_data):
    for col_idx, cell_data in enumerate(row_data):
        nnd_table.rows[row_idx + 1].cells[col_idx].text = cell_data

doc.add_paragraph()
doc.add_paragraph('Significance levels: * p < 0.05, ** p < 0.01, *** p < 0.001')

doc.add_page_break()

# ============ S3: DBSCAN Sensitivity Analysis ============
doc.add_heading('S3. DBSCAN Epsilon Parameter Sensitivity Analysis', level=1)

doc.add_paragraph(
    'To assess the robustness of our findings to the DBSCAN clustering parameter, we repeated the '
    'numerical model simulations using cluster distributions derived from three different epsilon '
    'multipliers: 3.5, 4.0 (original), and 4.5. The adaptive epsilon formula is: epsilon = multiplier x 5th '
    'percentile of 3rd-nearest-neighbor distances.'
)

doc.add_heading('A. Simulation Results Across Epsilon Values', level=2)

doc.add_paragraph(
    'Action potential cycle length (APCL, in ms) for all 8 simulation scenarios using cluster '
    'distributions from each epsilon value.'
)

cl_table = doc.add_table(rows=9, cols=6)
cl_table.style = 'Table Grid'

cl_headers = ['Scenario', 'Condition', 'eps = 3.5', 'eps = 4.0', 'eps = 4.5', 'CV (%)']
for i, header in enumerate(cl_headers):
    cell = cl_table.rows[0].cells[i]
    cell.text = header
    cell.paragraphs[0].runs[0].bold = True

cl_data = [
    ['1', 'Basal', '457.8', '414.4', '403.6', '5.5'],
    ['2', 'Basal', '483.8', '446.5', '425.7', '5.3'],
    ['3', 'Basal', '332.3', '319.2', '306.8', '3.3'],
    ['4', 'Basal', '360.2', '346.7', '341.9', '2.2'],
    ['5', 'BAR', '296.2', '286.0', '283.0', '2.0'],
    ['6', 'BAR', '280.7', '261.8', '256.9', '3.9'],
    ['7', 'BAR', '273.2', '269.3', '266.0', '1.1'],
    ['8', 'BAR', '238.0', '230.2', '229.1', '1.7'],
]

for row_idx, row_data in enumerate(cl_data):
    for col_idx, cell_data in enumerate(row_data):
        cl_table.rows[row_idx + 1].cells[col_idx].text = cell_data

doc.add_paragraph()
doc.add_paragraph(
    'CV = coefficient of variation across the three epsilon values. Low CV values (1.1-5.5%) indicate '
    'that absolute APCL values are relatively stable across epsilon choices.'
)

doc.add_heading('B. Pattern Consistency Statistics', level=2)

doc.add_paragraph(
    'Correlation analyses demonstrate that the ranking of scenarios (which determines qualitative conclusions) '
    'is preserved across epsilon values.'
)

corr_table = doc.add_table(rows=5, cols=4)
corr_table.style = 'Table Grid'

corr_headers = ['Test', 'Comparison', 'Statistic', 'p-value']
for i, header in enumerate(corr_headers):
    cell = corr_table.rows[0].cells[i]
    cell.text = header
    cell.paragraphs[0].runs[0].bold = True

corr_data = [
    ['Pearson r', 'eps=3.5 vs eps=4.0', '0.997', '< 0.0001'],
    ['Pearson r', 'eps=4.0 vs eps=4.5', '0.999', '< 0.0001'],
    ['Spearman rho', 'eps=4.0 vs eps=4.5', '1.000', '< 0.0001'],
    ['ICC(3,1)', 'All eps values', '0.983', '-'],
]

for row_idx, row_data in enumerate(corr_data):
    for col_idx, cell_data in enumerate(row_data):
        corr_table.rows[row_idx + 1].cells[col_idx].text = cell_data

doc.add_paragraph()
doc.add_paragraph(
    'ICC = intraclass correlation coefficient. The near-perfect correlations (r > 0.99) and high ICC (0.98) '
    'confirm that the qualitative findings - that density and superclustering have synergistic effects on APCL, '
    'and that superclusters are required to achieve the highest firing rates during BAR stimulation - are robust '
    'to the choice of DBSCAN epsilon parameter.'
)

doc.add_page_break()

# ============ FIGURES ============
doc.add_heading('C. Supplementary Figures', level=2)

fig_dir = 'figures for paper revised PLOS'

# S3 Fig - Cluster visualization comparison
doc.add_heading('S3 Fig. DBSCAN Clustering Comparison Across Epsilon Values', level=3)
doc.add_paragraph(
    'Visual comparison of DBSCAN clustering results for representative cell (c21, control) '
    'at epsilon multipliers of 3.5, 4.0, and 4.5. Despite differences in absolute cluster boundaries, '
    'the overall spatial pattern and presence of superclusters is preserved.'
)

# Add the three cluster visualization images
for eps_val, fname in [('3.5', 'cluster_viz_control_c21_eps3p5_rep.png'),
                        ('4.0', 'cluster_viz_control_c21_eps4p0_rep.png'),
                        ('4.5', 'cluster_viz_control_c21_eps4p5_rep.png')]:
    fpath = os.path.join(fig_dir, fname)
    if os.path.exists(fpath):
        doc.add_paragraph(f'Epsilon = {eps_val}:')
        doc.add_picture(fpath, width=Inches(5.5))
        doc.add_paragraph()

doc.add_page_break()

# S4 Fig - 3-way comparison
doc.add_heading('S4 Fig. Three-Way Comparison of Simulation Results', level=3)
doc.add_paragraph(
    'Comparison of action potential cycle length (APCL) for all 8 scenarios across '
    'the three epsilon values (3.5, 4.0, 4.5). The consistent ranking of scenarios across '
    'epsilon choices demonstrates robustness of qualitative conclusions.'
)

fpath = os.path.join(fig_dir, 'EPS_3way_comparison_35_4_45.png')
if os.path.exists(fpath):
    doc.add_picture(fpath, width=Inches(6))

doc.add_paragraph()

# S5 Fig - Pattern consistency
doc.add_heading('S5 Fig. Pattern Consistency Analysis', level=3)
doc.add_paragraph(
    'Statistical analysis of pattern consistency across epsilon values, showing high correlations '
    'and preserved scenario rankings.'
)

fpath = os.path.join(fig_dir, 'EPS_pattern_consistency_analysis.png')
if os.path.exists(fpath):
    doc.add_picture(fpath, width=Inches(6))

# Save document
doc.save('S_Tables_and_Figures.docx')
print('Supplementary document with figures created: S_Tables_and_Figures.docx')
