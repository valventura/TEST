"""
Update the COMPLETE docx:
  1. Remove Figure 3 (k=2 sensitivity plot + caption + spacer)
  2. Remove Option C / sensitivity text paragraphs
  3. Insert 3 new figures: posterior by rabbit, population distribution, cluster by rabbit
"""
import sys, os
sys.stdout.reconfigure(encoding='utf-8')

from docx import Document
from docx.shared import Pt, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import nsdecls
from docx.oxml import parse_xml

doc = Document('FlexMix_ANOVA_Methods_Results_COMPLETE.docx')

BASE = os.path.dirname(os.path.abspath(__file__))
FLEXMIX_DIR = os.path.join(BASE, 'outputs_FlexMix_OptionA')

# ============================================================
# Step 1: Identify and remove paragraphs to delete
# ============================================================
# Scan all paragraphs to find targets
to_remove = []
for i, p in enumerate(doc.paragraphs):
    text = p.text.strip()
    # Remove Figure 3 (k=2 sensitivity image + caption + spacer)
    if 'Figure 3. Sensitivity analysis: forced k = 2' in text:
        to_remove.append(i)
        # Also remove the image paragraph before it and spacer after
        # Check previous paragraph for image
        if i > 0 and doc.paragraphs[i-1].text.strip() == '':
            # This is likely the image paragraph
            to_remove.append(i-1)
        # Check next paragraph for spacer
        if i+1 < len(doc.paragraphs) and doc.paragraphs[i+1].text.strip() == '':
            to_remove.append(i+1)
        print(f"  Found Figure 3 caption at paragraph {i}")

    # Remove Option C sensitivity text
    if 'Without concomitant variable (Option C' in text:
        to_remove.append(i)
        print(f"  Found Option C text at paragraph {i}")

    # Remove "Sensitivity Analyses Confirmed Robustness" heading
    if text == 'Sensitivity Analyses Confirmed Robustness':
        to_remove.append(i)
        print(f"  Found sensitivity heading at paragraph {i}")

    # Remove Forced k=2 text
    if 'Forced  = 2 (Maltsev framework)' in text or 'Forced k = 2 (Maltsev framework)' in text:
        to_remove.append(i)
        print(f"  Found k=2 text at paragraph {i}")

    # Remove Table 4 reference (recovery across approaches)
    if 'Table 4. Recovery of dormant-activated cells across approaches' in text:
        to_remove.append(i)
        print(f"  Found Table 4 ref at paragraph {i}")

    # Remove "Option A achieves the best combination" text
    if 'Option A achieves the best combination of purity' in text:
        to_remove.append(i)
        print(f"  Found Option A comparison text at paragraph {i}")

    # Remove sensitivity analysis heading in FlexMix methods
    if text == 'Sensitivity Analysis':
        to_remove.append(i)
        print(f"  Found sensitivity methods heading at paragraph {i}")

    # Remove sensitivity methods text mentioning Option C
    if 'Option C: Freq ~ Dose, clustering on raw firing rates' in text:
        to_remove.append(i)
        print(f"  Found sensitivity methods text at paragraph {i}")

# Also find and remove Table 3 (recovery across approaches) if it exists
tables_to_remove = []
for t_idx, table in enumerate(doc.tables):
    first_row = [cell.text for cell in table.rows[0].cells]
    if 'Recall' in first_row and 'Approach' in first_row:
        tables_to_remove.append(t_idx)
        print(f"  Found Table 4 (approaches comparison) at table index {t_idx}")

# Remove paragraphs (from end to preserve indices)
removed_count = 0
for i in sorted(set(to_remove), reverse=True):
    if i < len(doc.paragraphs):
        p = doc.paragraphs[i]
        p._element.getparent().remove(p._element)
        removed_count += 1

# Remove approach comparison table
for t_idx in sorted(tables_to_remove, reverse=True):
    if t_idx < len(doc.tables):
        table = doc.tables[t_idx]
        table._element.getparent().remove(table._element)
        print(f"  Removed comparison table {t_idx}")

print(f"\nRemoved {removed_count} paragraphs")

# ============================================================
# Step 2: Insert new figures
# ============================================================
def find_paragraph_index(doc, search_text):
    for i, p in enumerate(doc.paragraphs):
        if search_text in p.text:
            return i
    return None

def insert_figure_after(doc, para_index, image_path, caption_text, width=Inches(6.0)):
    target = doc.paragraphs[para_index]._element

    img_para = doc.add_paragraph()
    img_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = img_para.add_run()
    run.add_picture(image_path, width=width)

    cap_para = doc.add_paragraph()
    cap_run = cap_para.add_run(caption_text)
    cap_run.font.size = Pt(10)
    cap_run.font.name = 'Calibri'
    cap_run.italic = True
    cap_para.alignment = WD_ALIGN_PARAGRAPH.CENTER

    spacer = doc.add_paragraph()
    spacer_run = spacer.add_run('')
    spacer_run.font.size = Pt(6)

    body = doc.element.body
    body.remove(spacer._element)
    target.addnext(spacer._element)
    body.remove(cap_para._element)
    target.addnext(cap_para._element)
    body.remove(img_para._element)
    target.addnext(img_para._element)

    print(f"  Inserted: {os.path.basename(image_path)} after paragraph {para_index}")


# --- Figure 3 (new): Posterior probability by rabbit ---
# Insert after the FlexMix cross-tab discussion
idx = find_paragraph_index(doc, "borderline cases between the classical and reserve")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(FLEXMIX_DIR, 'FlexMix_posterior_by_rabbit.png'),
        'Figure 3. Posterior probability of FlexMix cluster assignment by rabbit. Each dot represents '
        'one cell, colored by assigned cluster. Dashed line: 90% confidence threshold; dotted red line: '
        '75% stability threshold. Reserve cluster cells (Cl.2, purple) consistently show high posterior '
        'probabilities (> 0.95), indicating confident assignment. Classical cells in Clusters 1\u20134 show '
        'greater variability, with some borderline assignments between adjacent trajectory phenotypes. '
        'Rabbits are ordered by total cell count (left to right).',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find posterior anchor")

# --- Figure 4 (new): Population distribution by rabbit ---
# Insert after the new posterior figure — find it by its caption
idx = find_paragraph_index(doc, "Figure 3. Posterior probability")
if idx is not None:
    # Insert after the spacer that follows Figure 3 caption (idx + 1 is spacer)
    insert_idx = idx + 1 if idx + 1 < len(doc.paragraphs) else idx
    insert_figure_after(doc, insert_idx,
        os.path.join(FLEXMIX_DIR, 'Population_distribution_by_rabbit.png'),
        'Figure 4. Distribution of biologically classified cell populations across rabbits. '
        'Left: Absolute cell counts per rabbit, showing that DA_Transient (red) and DA_Sustained (green) '
        'cells are distributed across multiple rabbits rather than concentrated in a single animal. '
        'Right: Proportional composition, demonstrating that DA cells constitute a small but consistent '
        'fraction (typically < 15%) of the total population per rabbit. Most rabbits contribute '
        'predominantly Classical cells (blue). Permanently Dormant cells (grey) appear in a subset of rabbits.',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find Figure 3 caption for chaining")

# --- Figure 5 (new): FlexMix cluster composition by rabbit ---
idx = find_paragraph_index(doc, "Figure 4. Distribution of biologically classified")
if idx is not None:
    insert_idx = idx + 1 if idx + 1 < len(doc.paragraphs) else idx
    insert_figure_after(doc, insert_idx,
        os.path.join(FLEXMIX_DIR, 'FlexMix_clusters_by_rabbit.png'),
        'Figure 5. FlexMix unsupervised cluster composition by rabbit. Stacked bars show the proportion '
        'of each rabbit\u2019s cells assigned to each of the five trajectory clusters. All five clusters are '
        'represented across most rabbits, indicating that cluster assignments reflect cell-level trajectory '
        'phenotypes rather than rabbit-level batch effects. The Reserve cluster (Cl.2, purple) appears in '
        'a subset of rabbits, consistent with the sparse nature of dormant-activated cells.',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find Figure 4 caption for chaining")

# ============================================================
# Renumber remaining ANOVA figures
# ============================================================
# The ANOVA 8-panel was Figure 4 -> now Figure 6
# The sustained vs transient was Figure 5 -> now Figure 7
for i, p in enumerate(doc.paragraphs):
    if 'Figure 4. Three-population mixed ANOVA' in p.text:
        for run in p.runs:
            run.text = run.text.replace('Figure 4.', 'Figure 6.')
        print(f"  Renumbered Figure 4 -> Figure 6 at paragraph {i}")
    if 'Figure 5. Direct comparison of DA_Sustained' in p.text:
        for run in p.runs:
            run.text = run.text.replace('Figure 5.', 'Figure 7.')
        print(f"  Renumbered Figure 5 -> Figure 7 at paragraph {i}")


# ============================================================
# SAVE
# ============================================================
output_path = 'FlexMix_ANOVA_Methods_Results_COMPLETE.docx'
doc.save(output_path)
print(f"\nSaved: {output_path}")
print("Done.")
