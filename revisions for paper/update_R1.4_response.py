"""
Run this script after closing reviewer_response_full.docx to update R1.4 response.
"""
import sys
sys.stdout.reconfigure(encoding='utf-8')
from docx import Document

doc = Document('reviewer_response_full.docx')

# Find and update R1.4 response
updated = False
for i, p in enumerate(doc.paragraphs):
    if 'ACTION: TEXT EDIT' in p.text and 'Parameter table' in p.text:
        p.text = '  ACTION: COMPLETED - Parameter table added to Supplementary Materials (S1 Table)'
        print(f'Updated ACTION line at paragraph {i}')
        updated = True

    if 'We agree this improves self-sufficiency' in p.text and 'added a table to the Methods' in p.text:
        p.text = 'We agree this improves self-sufficiency. We have added S1 Table to the Supplementary Materials listing the key parameter values for both conditions. The table includes maximum SR Ca pumping rate (Pup = 0.012 mM/ms basal, 0.024 mM/ms BAR), L-type Ca current conductance (gCaL = 0.464 nS/pF basal, 0.812 nS/pF BAR), delayed rectifier K current (gKr = 0.057 nS/pF basal, 0.085 nS/pF BAR), and funny current half-activation voltage (V_If,1/2 = -64 mV basal, -56.2 mV BAR). These values follow those reported in our previous model (Maltsev et al. 2024, Cells 13:1885) and are now explicitly available to the reader.'
        print(f'Updated response text at paragraph {i}')
        updated = True

if updated:
    doc.save('reviewer_response_full.docx')
    print('\nReviewer response updated successfully!')
else:
    print('\nNo changes made - R1.4 text not found or already updated.')
