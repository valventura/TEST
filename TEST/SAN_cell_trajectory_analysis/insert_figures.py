"""
Insert figures with captions into FlexMix_ANOVA_Methods_Results_COMPLETE.docx
Places figures after their relevant sections.
"""
import sys, os
sys.stdout.reconfigure(encoding='utf-8')

from docx import Document
from docx.shared import Pt, Inches
from docx.enum.text import WD_ALIGN_PARAGRAPH
from lxml import etree

doc = Document('FlexMix_ANOVA_Methods_Results_COMPLETE.docx')

BASE = os.path.dirname(os.path.abspath(__file__))
FLEXMIX_DIR = os.path.join(BASE, 'outputs_FlexMix_OptionA')
ANOVA_DIR = os.path.join(BASE, 'outputs_3pop_ANOVA')

# ============================================================
# Helper: insert a figure + caption AFTER a target paragraph
# ============================================================
def find_paragraph_index(doc, search_text):
    """Find first paragraph containing search_text."""
    for i, p in enumerate(doc.paragraphs):
        if search_text in p.text:
            return i
    return None

def insert_figure_after(doc, para_index, image_path, caption_text, width=Inches(6.0)):
    """Insert an image and caption paragraph after the given paragraph index."""
    target = doc.paragraphs[para_index]._element

    # Create image paragraph
    img_para = doc.add_paragraph()
    img_para.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = img_para.add_run()
    run.add_picture(image_path, width=width)

    # Create caption paragraph
    cap_para = doc.add_paragraph()
    cap_run = cap_para.add_run(caption_text)
    cap_run.font.size = Pt(10)
    cap_run.font.name = 'Calibri'
    cap_run.italic = True
    cap_para.alignment = WD_ALIGN_PARAGRAPH.CENTER

    # Spacer
    spacer = doc.add_paragraph()
    spacer_run = spacer.add_run('')
    spacer_run.font.size = Pt(6)

    # Move elements: they were appended at end, relocate after target
    # Move spacer first (will end up last), then caption, then image
    body = doc.element.body
    body.remove(spacer._element)
    target.addnext(spacer._element)
    body.remove(cap_para._element)
    target.addnext(cap_para._element)
    body.remove(img_para._element)
    target.addnext(img_para._element)

    print(f"  Inserted: {os.path.basename(image_path)} after paragraph {para_index}")


# ============================================================
# FLEXMIX FIGURES
# ============================================================
print("=== Inserting FlexMix figures ===")

# Figure 1: BIC curve — after "* Optimal model selected by minimum BIC"
idx = find_paragraph_index(doc, "Optimal model selected by minimum BIC")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(FLEXMIX_DIR, 'FlexMix_OptionA_BIC.png'),
        'Figure 1. Bayesian Information Criterion (BIC) as a function of cluster number (k) '
        'for the concomitant variable model (Option A). BIC is minimized at k = 5, indicating '
        'five distinct trajectory populations. The steep decline from k = 2 to k = 4 reflects '
        'substantial gains in model fit; the plateau at k = 5\u20136 suggests diminishing returns '
        'from additional clusters.',
        width=Inches(4.0))
else:
    print("  WARNING: Could not find BIC anchor paragraph")

# Figure 2: 3-panel trajectories — after "Cluster 5 (highlighted) is the only cluster..."
idx = find_paragraph_index(doc, "Cluster 5 (highlighted) is the only cluster")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(FLEXMIX_DIR, 'FlexMix_OptionA_3panel.png'),
        'Figure 2. FlexMix Option A results (k = 5). Left: Mean cluster trajectories (\u00b1 SEM) '
        'showing four declining clusters (Clusters 1\u20134, negative \u0394Hz) and one activating cluster '
        '(Cluster 5, positive \u0394Hz). Center: Individual cell trajectories colored by cluster assignment, '
        'with bold lines showing cluster means. Right: Cross-tabulation of FlexMix clusters vs biological '
        'classification. All 17 dormant-activated cells map to Cluster 5 (100% recall).',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find 3-panel anchor paragraph")

# Figure 3: k=2 sensitivity — after "consistent with the Maltsev framework"
idx = find_paragraph_index(doc, "consistent with the Maltsev framework")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(FLEXMIX_DIR, 'FlexMix_OptionA_k2_sensitivity.png'),
        'Figure 3. Sensitivity analysis: forced k = 2 clustering (Maltsev two-population framework). '
        'Cluster 1 (blue, n = 352) captures the classical declining population; Cluster 2 (red, n = 30) '
        'captures the reserve activating population. Shaded regions show \u00b1 SEM. All 17 biologically '
        'classified dormant-activated cells are assigned to Cluster 2 (100% recall, 54.8% purity). '
        'The clear separation above and below the zero line confirms that the fundamental Classical/Reserve '
        'division is robust even under the simplest model.',
        width=Inches(5.0))
else:
    print("  WARNING: Could not find k=2 anchor paragraph")


# ============================================================
# ANOVA FIGURES
# ============================================================
print("\n=== Inserting Mixed ANOVA figures ===")

# Figure 4: 8-panel ANOVA — after the descriptive stats narrative paragraph
idx = find_paragraph_index(doc, "143% of the 0.1")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(ANOVA_DIR, '3pop_ANOVA_8panel.png'),
        'Figure 4. Three-population mixed ANOVA: comprehensive results. '
        '(A) Mean firing rate trajectories (\u00b1 SEM) for Classical, DA_Sustained, and DA_Transient populations. '
        '(B) Absolute change from Control (\u0394Hz \u00b1 95% CI): Classical cells decline while both DA subtypes '
        'show positive \u0394Hz. '
        '(C) DA_Sustained individual trajectories (n = 5): slow ramp-up, peak at 1 \u00b5M, sustained firing. '
        '(D) DA_Transient individual trajectories (n = 12): rapid spike at 0.1 \u00b5M, crash by 10 \u00b5M. '
        '(E) DA subtype overlay showing divergent trajectory shapes. '
        '(F) Activation rates by subtype and dose. '
        '(G) Permutation test null distribution (10,000 within-rabbit label shuffles) at 0.1 \u00b5M: '
        'observed F = 107.97 far exceeds the null (p < 0.0001). '
        '(H) Mean \u0394Hz by population and dose with error bars (\u00b1 SEM).',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find 8-panel anchor paragraph")

# Figure 5: Sustained vs Transient — after DA subgroup model narrative
idx = find_paragraph_index(doc, "consistent with dose-resistant activation")
if idx is not None:
    insert_figure_after(doc, idx,
        os.path.join(ANOVA_DIR, '3pop_sustained_vs_transient.png'),
        'Figure 5. Direct comparison of DA_Sustained (green, n = 5) vs DA_Transient (red, n = 12) '
        'trajectories. Left: Individual cell trajectories with population means (bold). DA_Transient '
        'cells spike to 1.34 Hz at 0.1 \u00b5M then crash; DA_Sustained cells ramp slowly, peaking '
        'at 0.53 Hz at 1 \u00b5M. Center: \u0394Hz from Control (\u00b1 95% CI) showing crossover at ~1 \u00b5M '
        'where Transient cells are declining while Sustained cells are still rising. Right: Dose-response '
        'retention (% of peak rate): DA_Sustained retains 55\u2013100% of peak at the highest dose '
        '(all above the 50% threshold), while DA_Transient retains 0\u201345% (all below). The Dose \u00d7 Subtype '
        'interaction is significant at 1 \u00b5M (p = 0.005) and 10 \u00b5M (p = 0.002).',
        width=Inches(6.5))
else:
    print("  WARNING: Could not find sustained/transient anchor paragraph")


# ============================================================
# SAVE
# ============================================================
output_path = 'FlexMix_ANOVA_Methods_Results_COMPLETE.docx'
doc.save(output_path)
print(f"\nSaved: {output_path}")
print("Done.")
