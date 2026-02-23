"""
Update FlexMix_OptionA_Methods_Results.docx:
  - Keep existing FlexMix write-up (paragraphs 0-63)
  - Replace stub paragraphs 64-67 with full Mixed ANOVA methods & results
  - Add distinction between the two analyses
"""
import sys
sys.stdout.reconfigure(encoding='utf-8')

from docx import Document
from docx.shared import Pt, Inches, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from copy import deepcopy

doc = Document('FlexMix_OptionA_Methods_Results.docx')

# ============================================================
# Remove stub paragraphs 64-67 (Mixed ANOVA stubs)
# ============================================================
# Delete from the end so indices don't shift
for i in sorted([64, 65, 66, 67], reverse=True):
    if i < len(doc.paragraphs):
        p = doc.paragraphs[i]
        p._element.getparent().remove(p._element)

print(f"Removed stub paragraphs. Remaining: {len(doc.paragraphs)}")

# ============================================================
# Helper functions
# ============================================================
def add_heading(doc, text, level):
    return doc.add_heading(text, level=level)

def add_normal(doc, text, bold=False, italic=False):
    p = doc.add_paragraph()
    run = p.add_run(text)
    run.bold = bold
    run.italic = italic
    run.font.size = Pt(11)
    run.font.name = 'Calibri'
    return p

def add_mixed_para(doc, segments):
    """Add a paragraph with mixed formatting.
    segments = [(text, bold, italic), ...]
    """
    p = doc.add_paragraph()
    for text, bold, italic in segments:
        run = p.add_run(text)
        run.bold = bold
        run.italic = italic
        run.font.size = Pt(11)
        run.font.name = 'Calibri'
    return p

def add_equation(doc, text):
    """Add centered equation-style text."""
    p = doc.add_paragraph()
    p.alignment = WD_ALIGN_PARAGRAPH.CENTER
    run = p.add_run(text)
    run.italic = True
    run.font.size = Pt(11)
    run.font.name = 'Cambria Math'
    return p

def add_table(doc, headers, rows, col_widths=None):
    """Add a formatted table with borders."""
    from docx.oxml.ns import qn, nsdecls
    from docx.oxml import parse_xml

    table = doc.add_table(rows=1 + len(rows), cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER

    # Add borders to the table
    tbl = table._tbl
    tblPr = tbl.tblPr if tbl.tblPr is not None else parse_xml(f'<w:tblPr {nsdecls("w")}/>')
    borders = parse_xml(
        f'<w:tblBorders {nsdecls("w")}>'
        '  <w:top w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '  <w:left w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '  <w:bottom w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '  <w:right w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '  <w:insideH w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '  <w:insideV w:val="single" w:sz="4" w:space="0" w:color="000000"/>'
        '</w:tblBorders>'
    )
    tblPr.append(borders)

    # Header row - bold with light gray shading
    for j, h in enumerate(headers):
        cell = table.rows[0].cells[j]
        cell.text = h
        # Add shading
        shading = parse_xml(f'<w:shd {nsdecls("w")} w:fill="D9E2F3" w:val="clear"/>')
        cell._tc.get_or_add_tcPr().append(shading)
        for paragraph in cell.paragraphs:
            for run in paragraph.runs:
                run.bold = True
                run.font.size = Pt(10)
                run.font.name = 'Calibri'

    # Data rows
    for i, row_data in enumerate(rows):
        for j, val in enumerate(row_data):
            cell = table.rows[i + 1].cells[j]
            cell.text = str(val)
            for paragraph in cell.paragraphs:
                for run in paragraph.runs:
                    run.font.size = Pt(10)
                    run.font.name = 'Calibri'

    return table


# ============================================================
# ADD: Distinction Between Analyses (before ANOVA methods)
# ============================================================
doc.add_page_break()

add_heading(doc, 'Distinction Between the Two Analytical Approaches', 1)

add_mixed_para(doc, [
    ('The FlexMix unsupervised clustering and the mixed-effects ANOVA address ', False, False),
    ('complementary but distinct questions', True, False),
    (' about the SAN cell populations. Their combination provides stronger evidence than either alone.', False, False),
])

add_heading(doc, 'Mixed ANOVA (Supervised, Hypothesis-Testing)', 2)

add_normal(doc,
    'The mixed ANOVA begins with an a priori biological classification: cells are labeled as '
    'Classical (Control > 0 Hz) or Dormant-Activated (Control = 0 Hz, activates under Carbachol) '
    'based on observable physiological criteria. It then tests whether these predefined groups '
    'exhibit statistically different dose-response trajectories after accounting for the nested '
    'data structure (cells within rabbits). The ANOVA quantifies effect sizes, provides p-values '
    'for specific contrasts, and estimates the magnitude of between-group differences at each dose.')

add_mixed_para(doc, [
    ('Question answered: ', True, False),
    ('"Given these biologically defined groups, do they respond differently to Carbachol?"', False, True),
])

add_heading(doc, 'FlexMix Unsupervised Clustering (Data-Driven, Discovery)', 2)

add_normal(doc,
    'FlexMix receives no population labels. It discovers trajectory clusters from the data alone, '
    'asking whether natural groupings exist in the dose-response patterns. The concomitant variable '
    '(Was_Firing) influences cluster assignment probability but does not define the clusters. If FlexMix '
    'independently recovers the same populations that the biological classification identifies, this '
    'constitutes independent validation that the groups represent real structure in the data rather than '
    'artifacts of an arbitrary threshold.')

add_mixed_para(doc, [
    ('Question answered: ', True, False),
    ('"Do distinct trajectory populations exist in the data, independent of our classification?"', False, True),
])

add_heading(doc, 'Why Both Are Needed', 2)

add_normal(doc,
    'The biological classification depends on a threshold (Control < 0.1 Hz). A reviewer could argue '
    'that any threshold will create apparent groups, and that the ANOVA merely confirms what the threshold '
    'forced. The FlexMix analysis resolves this concern: because the algorithm receives no labels and '
    'discovers clusters from trajectory shape alone, its recovery of the same 17 dormant-activated cells '
    '(100% recall) demonstrates that these populations exist as natural clusters in the data, not as '
    'artifacts of threshold selection. Conversely, FlexMix alone cannot provide the inferential '
    'statistics (p-values, effect sizes, contrasts) that the ANOVA delivers. Together, the ANOVA '
    'provides the quantitative test and the FlexMix provides the structural validation.')


# ============================================================
# ADD: Mixed ANOVA Methods
# ============================================================
doc.add_page_break()

add_heading(doc, 'Mixed-Effects ANOVA Analysis', 1)

add_heading(doc, 'What This Analysis Tests', 2)

add_normal(doc,
    'Do Classical, Dormant-Activated Sustained, and Dormant-Activated Transient cells exhibit '
    'different dose-response trajectories under Carbachol, after accounting for the hierarchical '
    'structure of cells nested within rabbits?')

add_normal(doc,
    'The three-population framework extends the original two-population model by subdividing the '
    'Dormant-Activated cells into two subtypes based on their behavior at higher Carbachol '
    'concentrations: Sustained cells activate and maintain firing, while Transient cells activate '
    'but decline back toward silence. This distinction tests whether the reserve population is '
    'homogeneous or comprises functionally distinct subgroups.')

add_heading(doc, 'Methods', 1)

add_heading(doc, 'Cell Classification', 2)

add_normal(doc,
    'Cells were classified into three populations based on their firing rate trajectories:')

add_mixed_para(doc, [
    ('Classical', True, False),
    (' (n = 389, 89.4%): Control firing rate > 0.1 Hz. These cells were spontaneously active at '
     'baseline and exhibited the expected dose-dependent decline under Carbachol.', False, False),
])

add_mixed_para(doc, [
    ('Dormant-Activated Sustained', True, False),
    (' (n = 5, 1.1%): Control = 0 Hz, activated under Carbachol, and retained ', False, False),
    ('\u2265 50%', False, False),
    (' of peak firing rate at the highest available dose. These cells activate slowly and maintain '
     'firing despite increasing Carbachol concentration.', False, False),
])

add_mixed_para(doc, [
    ('Dormant-Activated Transient', True, False),
    (' (n = 12, 2.8%): Control = 0 Hz, activated under Carbachol, but retained ', False, False),
    ('< 50%', False, False),
    (' of peak firing rate at the highest available dose. These cells spike rapidly at low doses '
     'then decline toward silence at higher concentrations.', False, False),
])

add_normal(doc,
    'Permanently Dormant cells (n = 7; Control = 0 Hz, no activation at any dose) and cells '
    'without a Control measurement (n = 22) were excluded, yielding 402 cells from 30 rabbits '
    'for the primary analysis.')

add_heading(doc, 'Outcome Variable', 3)

add_normal(doc,
    'The primary outcome was absolute change in firing rate from Control '
    '(\u0394Hz = Freq \u2212 Control_Freq) at each Carbachol concentration (0.1, 1, and 10 \u00b5M). '
    'Absolute change was used rather than raw firing rate to avoid circularity: because population '
    'labels are defined by Control frequency (= 0 vs > 0), testing raw firing rate at Control '
    'would be tautological. By using \u0394Hz at drug doses only, the outcome is independent of '
    'the classification criterion.')

add_heading(doc, 'Model Specification', 3)

add_normal(doc,
    'A linear mixed-effects model was fit with the following structure:')

add_equation(doc,
    '\u0394Hz\u1d62\u2c7c = \u03b2\u2080 + \u03b2\u2081\u00b7Dose\u1d62\u2c7c + \u03b2\u2082\u00b7Population\u1d62 '
    '+ \u03b2\u2083\u00b7(Dose\u1d62\u2c7c \u00d7 Population\u1d62) + u\u2c7c + \u03b5\u1d62\u2c7c')

add_normal(doc, 'where:')

add_normal(doc,
    '\u2022  i indexes cells, j indexes the rabbit from which the cell was recorded')
add_normal(doc,
    '\u2022  Dose is a categorical factor with three levels (0.1, 1, 10 \u00b5M)')
add_normal(doc,
    '\u2022  Population is a categorical factor with three levels (Classical [reference], '
    'DA_Sustained, DA_Transient)')
add_normal(doc,
    '\u2022  u\u2c7c ~ N(0, \u03c4\u00b2) is a random intercept for rabbit, accounting for the '
    'non-independence of cells recorded from the same animal')
add_normal(doc,
    '\u2022  \u03b5\u1d62\u2c7c ~ N(0, \u03c3\u00b2) is the residual error')

add_normal(doc,
    'The Dose \u00d7 Population interaction tests whether the three populations differ in their '
    'dose-response trajectory shape \u2014 the central question of this analysis. Models were fit '
    'using restricted maximum likelihood (REML) via the statsmodels MixedLM implementation in Python.')

add_heading(doc, 'Simple Effects and Pairwise Contrasts', 3)

add_normal(doc,
    'To decompose significant interactions, pairwise contrasts between populations were computed '
    'at each dose level using separate linear mixed-effects models with the same random-effects '
    'structure. P-values were derived from the z-statistics of the population coefficient in each '
    'dose-specific model.')

add_heading(doc, 'DA Subgroup Model', 3)

add_normal(doc,
    'To directly test whether the two DA subtypes differ, a separate mixed model was fit using '
    'only the 17 Dormant-Activated cells (5 Sustained + 12 Transient):')

add_equation(doc,
    '\u0394Hz\u1d62\u2c7c = \u03b2\u2080 + \u03b2\u2081\u00b7Dose\u1d62\u2c7c + \u03b2\u2082\u00b7Subtype\u1d62 '
    '+ \u03b2\u2083\u00b7(Dose\u1d62\u2c7c \u00d7 Subtype\u1d62) + u\u2c7c + \u03b5\u1d62\u2c7c')

add_normal(doc,
    'where Subtype is binary (Sustained [reference] vs Transient). A significant Dose \u00d7 Subtype '
    'interaction confirms that the two DA subtypes follow fundamentally different trajectories '
    'rather than differing only in magnitude.')

add_heading(doc, 'Permutation Test', 3)

add_normal(doc,
    'To validate the parametric results against potential violations of distributional assumptions, '
    'a non-parametric permutation test was conducted. At each dose, population labels were shuffled '
    'within rabbits (preserving the nesting structure) and the F-statistic for the population effect '
    'was recomputed. This was repeated 10,000 times to generate a null distribution. The permutation '
    'p-value is the proportion of null F-statistics exceeding the observed value.')

add_heading(doc, 'Effect Sizes', 3)

add_normal(doc,
    'Cohen\'s d was computed for each pairwise comparison at each dose, using pooled standard '
    'deviations. Effect sizes were interpreted as small (d = 0.2), medium (d = 0.5), or large '
    '(d \u2265 0.8).')

add_heading(doc, 'Intraclass Correlation Coefficient', 3)

add_normal(doc,
    'The ICC was computed as the proportion of total variance attributable to the rabbit-level '
    'random effect:')

add_equation(doc,
    'ICC = \u03c4\u00b2 / (\u03c4\u00b2 + \u03c3\u00b2)')

add_normal(doc,
    'An ICC substantially above zero justifies the inclusion of random effects to account for '
    'within-rabbit clustering.')


# ============================================================
# ADD: Mixed ANOVA Results
# ============================================================
add_heading(doc, 'Results', 1)

add_heading(doc, 'Cell Disposition and Descriptive Statistics', 2)

add_normal(doc,
    'Of 435 SAN cells recorded from 31 rabbits, 402 met inclusion criteria for the three-population '
    'analysis (389 Classical, 5 DA_Sustained, 12 DA_Transient). The mixed model used 962 observations '
    'across three drug doses from 30 rabbits. Not every cell was measured at every concentration \u2014 '
    'Rabbits 1\u20138 were not tested at 10 \u00b5M, and individual cells occasionally lacked measurements '
    'at specific doses. The mixed model accommodates this unbalanced design.')

add_normal(doc, '')
add_normal(doc, 'Table 5. Descriptive statistics: absolute change from Control (\u0394Hz)', bold=True)

add_table(doc,
    ['Population', 'Dose', 'n', 'Mean \u0394Hz', 'SD', 'SEM'],
    [
        ['Classical', '0.1 \u00b5M', '360', '\u22120.655', '0.470', '0.025'],
        ['Classical', '1 \u00b5M', '337', '\u22121.338', '0.474', '0.026'],
        ['Classical', '10 \u00b5M', '220', '\u22121.616', '0.493', '0.033'],
        ['DA_Sustained', '0.1 \u00b5M', '5', '+0.273', '0.374', '0.167'],
        ['DA_Sustained', '1 \u00b5M', '5', '+0.533', '0.108', '0.048'],
        ['DA_Sustained', '10 \u00b5M', '2', '+0.391', '0.022', '0.016'],
        ['DA_Transient', '0.1 \u00b5M', '12', '+1.345', '0.804', '0.232'],
        ['DA_Transient', '1 \u00b5M', '11', '+0.626', '0.445', '0.134'],
        ['DA_Transient', '10 \u00b5M', '10', '+0.176', '0.262', '0.083'],
    ]
)

add_normal(doc, '')
add_normal(doc,
    'Classical cells showed monotonic dose-dependent decline (\u22120.66 to \u22121.62 \u0394Hz), '
    'retaining only 18% of their 0.1 \u00b5M firing rate at 10 \u00b5M. DA_Transient cells exhibited '
    'a spike-and-crash pattern: strong activation at 0.1 \u00b5M (+1.34 \u0394Hz) declining to near '
    'zero at 10 \u00b5M (+0.18 \u0394Hz; 13% retention). DA_Sustained cells showed a distinct ramp-up '
    'pattern: modest activation at 0.1 \u00b5M (+0.27 \u0394Hz), peak at 1 \u00b5M (+0.53 \u0394Hz), '
    'with 143% of the 0.1 \u00b5M rate retained at 10 \u00b5M.')


add_heading(doc, 'Main Model: Three-Population Mixed ANOVA', 2)

add_normal(doc,
    'The three-population model converged successfully (note: the two-population model, collapsing '
    'Sustained and Transient, did not converge, suggesting the three-population framework better '
    'captures the data structure). The ICC was 0.174, indicating 17.4% of variance resided at the '
    'rabbit level and justifying the random intercept.')

add_normal(doc, '')
add_normal(doc, 'Table 6. Mixed-effects model results: \u0394Hz ~ Dose \u00d7 Population + (1|Rabbit)', bold=True)

add_table(doc,
    ['Fixed Effect', 'Coef.', 'SE', 'z', 'p'],
    [
        ['Intercept (Classical at 0.1 \u00b5M)', '\u22120.662', '0.045', '\u221214.63', '< 0.001'],
        ['Dose: 1 \u00b5M', '\u22120.674', '0.033', '\u221220.20', '< 0.001'],
        ['Dose: 10 \u00b5M', '\u22120.947', '0.038', '\u221224.92', '< 0.001'],
        ['DA_Sustained', '+0.813', '0.203', '4.01', '< 0.001'],
        ['DA_Transient', '+2.041', '0.130', '15.70', '< 0.001'],
        ['1 \u00b5M \u00d7 DA_Sustained', '+0.933', '0.278', '3.36', '0.001'],
        ['10 \u00b5M \u00d7 DA_Sustained', '+1.071', '0.371', '2.88', '0.004'],
        ['1 \u00b5M \u00d7 DA_Transient', '\u22120.041', '0.185', '\u22120.22', '0.827'],
        ['10 \u00b5M \u00d7 DA_Transient', '\u22120.227', '0.191', '\u22121.19', '0.234'],
    ]
)

add_normal(doc, '')
add_normal(doc, 'Random effects: Rabbit variance = 0.040, Residual variance = 0.191, ICC = 0.174.', italic=True)

add_normal(doc, '')
add_normal(doc,
    'Both DA subtypes differed significantly from Classical at the reference dose (0.1 \u00b5M): '
    'DA_Sustained by +0.81 \u0394Hz (p < 0.001) and DA_Transient by +2.04 \u0394Hz (p < 0.001). '
    'The Dose \u00d7 Population interaction was significant for DA_Sustained at both 1 \u00b5M '
    '(p = 0.001) and 10 \u00b5M (p = 0.004), indicating that Sustained cells diverge increasingly '
    'from Classical cells at higher doses. The interaction was not significant for DA_Transient '
    '(1 \u00b5M: p = 0.827; 10 \u00b5M: p = 0.234), meaning Transient cells decline in parallel '
    'with Classical cells after their initial activation.')

add_heading(doc, 'Simple Effects: Pairwise Contrasts at Each Dose', 2)

add_normal(doc, '')
add_normal(doc, 'Table 7. Pairwise contrasts between populations at each Carbachol concentration', bold=True)

add_table(doc,
    ['Dose', 'Comparison', '\u0394\u0394Hz', 'p', 'Cohen\'s d'],
    [
        ['0.1 \u00b5M', 'Classical vs DA_Sustained', '+0.928', '< 0.001', '1.98'],
        ['0.1 \u00b5M', 'Classical vs DA_Transient', '+2.000', '< 0.001', '4.14'],
        ['0.1 \u00b5M', 'DA_Sustained vs DA_Transient', '+1.072', '0.004', '1.50'],
        ['1 \u00b5M', 'Classical vs DA_Sustained', '+1.871', '< 0.001', '3.97'],
        ['1 \u00b5M', 'Classical vs DA_Transient', '+1.964', '< 0.001', '4.15'],
        ['1 \u00b5M', 'DA_Sustained vs DA_Transient', '+0.093', '0.651', '0.24'],
        ['10 \u00b5M', 'Classical vs DA_Sustained', '+2.007', '< 0.001', '4.08'],
        ['10 \u00b5M', 'Classical vs DA_Transient', '+1.792', '< 0.001', '3.69'],
        ['10 \u00b5M', 'DA_Sustained vs DA_Transient', '\u22120.215', '0.312', '0.86'],
    ]
)

add_normal(doc, '')
add_normal(doc,
    'At 0.1 \u00b5M, all three populations differed significantly from each other (all p < 0.005). '
    'DA_Transient cells showed the largest positive \u0394Hz (+1.34), DA_Sustained showed modest '
    'activation (+0.27), and Classical showed inhibition (\u22120.66). By 1 \u00b5M, the two DA subtypes '
    'converged (p = 0.651, d = 0.24), and remained statistically indistinguishable at 10 \u00b5M '
    '(p = 0.312). Both DA subtypes remained significantly different from Classical at all doses '
    '(all p < 0.001, all d > 1.98).')


add_heading(doc, 'DA Subgroup Analysis: Sustained vs Transient', 2)

add_normal(doc,
    'The DA-only model (n = 45 observations from 17 cells, 11 rabbits) confirmed that Sustained '
    'and Transient cells follow fundamentally different trajectory shapes, not merely different '
    'magnitudes:')

add_normal(doc, '')
add_normal(doc, 'Table 8. DA subgroup model: \u0394Hz ~ Dose \u00d7 Subtype + (1|Rabbit)', bold=True)

add_table(doc,
    ['Fixed Effect', 'Coef.', 'SE', 'z', 'p'],
    [
        ['Intercept (Sustained at 0.1 \u00b5M)', '+0.235', '0.243', '0.97', '0.334'],
        ['Dose: 1 \u00b5M', '+0.260', '0.289', '0.90', '0.368'],
        ['Dose: 10 \u00b5M', '+0.192', '0.403', '0.48', '0.634'],
        ['Transient', '+1.102', '0.282', '3.90', '< 0.001'],
        ['1 \u00b5M \u00d7 Transient', '\u22120.981', '0.346', '\u22122.84', '0.005'],
        ['10 \u00b5M \u00d7 Transient', '\u22121.370', '0.449', '\u22123.05', '0.002'],
    ]
)

add_normal(doc, '')
add_normal(doc,
    'The significant Dose \u00d7 Subtype interactions at 1 \u00b5M (p = 0.005) and 10 \u00b5M '
    '(p = 0.002) confirm that the two DA subtypes follow divergent trajectories. At the reference '
    'dose (0.1 \u00b5M), Transient cells fire +1.10 \u0394Hz more than Sustained cells (p < 0.001), '
    'reflecting their rapid initial activation. But this advantage reverses at higher doses: the '
    'negative interaction terms show Transient cells declining by \u22120.98 \u0394Hz (1 \u00b5M) and '
    '\u22121.37 \u0394Hz (10 \u00b5M) relative to Sustained cells, which maintain their firing rate. '
    'Sustained cells show no significant dose effect (all p > 0.33), consistent with dose-resistant '
    'activation.')


add_heading(doc, 'Permutation Test Validation', 2)

add_normal(doc,
    'Non-parametric permutation tests (10,000 within-rabbit label shuffles) confirmed that the '
    'three-population structure was not an artifact of distributional assumptions or nesting:')

add_normal(doc, '')
add_normal(doc, 'Table 9. Permutation test results (10,000 iterations, within-rabbit shuffling)', bold=True)

add_table(doc,
    ['Dose', 'Observed F', 'Null Mean F', 'Null SD', 'Z-score', 'Perm. p'],
    [
        ['0.1 \u00b5M', '107.97', '2.51', '2.63', '40.1', '< 0.0001'],
        ['1 \u00b5M', '129.13', '5.32', '3.81', '32.5', '< 0.0001'],
        ['10 \u00b5M', '81.03', '1.87', '2.11', '37.4', '< 0.0001'],
    ]
)

add_normal(doc, '')
add_normal(doc,
    'At all three doses, the observed F-statistic exceeded the null distribution by more than '
    '30 standard deviations (Z-scores: 32.5\u201340.1). No permuted dataset produced an F-statistic '
    'approaching the observed values. The permutation p-values were < 0.0001 at all doses, '
    'confirming that the three-population differences are robust to the nested data structure.')


add_heading(doc, 'Key Findings', 2)

add_normal(doc, '')

add_mixed_para(doc, [
    ('1. ', True, False),
    ('The three-population model converged ', False, False),
    ('while the two-population model (collapsing DA subtypes) did not, suggesting that the '
     'Sustained/Transient distinction resolves heterogeneity that prevented convergence.', False, False),
])

add_mixed_para(doc, [
    ('2. ', True, False),
    ('Both DA subtypes differ from Classical at all doses ', False, False),
    ('(all p < 0.001, Cohen\'s d = 1.98\u20134.15), confirming the fundamental Classical/Reserve '
     'division.', False, False),
])

add_mixed_para(doc, [
    ('3. ', True, False),
    ('DA_Sustained and DA_Transient follow distinct trajectory shapes. ', False, False),
    ('DA_Transient cells activate rapidly at 0.1 \u00b5M (+1.34 \u0394Hz) but crash to near-zero by '
     '10 \u00b5M (13% retention). DA_Sustained cells activate slowly, peak at 1 \u00b5M (+0.53 \u0394Hz), '
     'and retain 143% of their 0.1 \u00b5M rate at 10 \u00b5M. The Dose \u00d7 Subtype interactions '
     '(p = 0.005 and p = 0.002) confirm these are genuinely different trajectories.', False, False),
])

add_mixed_para(doc, [
    ('4. ', True, False),
    ('DA_Sustained cells maintain firing at a mean of 0.45 Hz ', False, False),
    ('(range 0.37\u20130.56 Hz) at the highest available dose, retaining on average 73% of their peak '
     'rate (range 55\u2013100%).', False, False),
])

add_mixed_para(doc, [
    ('5. ', True, False),
    ('All results survive non-parametric validation. ', False, False),
    ('Permutation tests with within-rabbit label shuffling yielded p < 0.0001 at every dose, with '
     'observed F-statistics exceeding the null by 24\u201343\u00d7.', False, False),
])

add_mixed_para(doc, [
    ('6. ', True, False),
    ('ICC = 0.174: ', False, False),
    ('17.4% of variance resided at the rabbit level, justifying the mixed-effects structure.', False, False),
])


# ============================================================
# SAVE
# ============================================================
output_path = 'FlexMix_ANOVA_Methods_Results_COMPLETE.docx'
doc.save(output_path)
print(f"\nSaved updated document: {output_path}")
print("Done.")
