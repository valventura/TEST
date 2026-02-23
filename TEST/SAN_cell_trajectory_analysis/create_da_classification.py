"""Create complete DA cell classification Excel for final consolidated folder"""

import pandas as pd
import os

OUTPUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'outputs_FINAL_CONSOLIDATED')

# All 24 DA cells with their classification
da_cells_data = [
    # True DA Sustained (5)
    {'Cell': '2024_11_13_4', 'Type': 'True_DA', 'Subtype': 'Sustained', 'Control': 0.000, '0.1uM': 0.000, '1uM': 0.557, '10uM': None},
    {'Cell': '2024_12_12_17_R', 'Type': 'True_DA', 'Subtype': 'Sustained', 'Control': 0.000, '0.1uM': 0.686, '1uM': 0.529, '10uM': None},
    {'Cell': '2025_03_12_13', 'Type': 'True_DA', 'Subtype': 'Sustained', 'Control': 0.000, '0.1uM': 0.000, '1uM': 0.673, '10uM': 0.375},
    {'Cell': '2025_03_12_7', 'Type': 'True_DA', 'Subtype': 'Sustained', 'Control': 0.000, '0.1uM': 0.000, '1uM': 0.536, '10uM': 0.406},
    {'Cell': '2025_12_19_7', 'Type': 'True_DA', 'Subtype': 'Sustained', 'Control': 0.000, '0.1uM': 0.680, '1uM': 0.371, '10uM': None},

    # Functionally DA Sustained (2)
    {'Cell': '2025_06_04_13', 'Type': 'Functional_DA', 'Subtype': 'Sustained', 'Control': 0.433, '0.1uM': 1.456, '1uM': 0.739, '10uM': None, 'FlexMix_Posterior': 1.00},
    {'Cell': '2024_10_24_7', 'Type': 'Functional_DA', 'Subtype': 'Sustained', 'Control': 0.999, '0.1uM': 1.069, '1uM': 1.035, '10uM': None, 'FlexMix_Posterior': 0.978},

    # True DA Transient (12)
    {'Cell': '2024_10_24_5', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 0.619, '1uM': 0.000, '10uM': None},
    {'Cell': '2025_01_15_20', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.609, '1uM': 0.000, '10uM': 0.000},
    {'Cell': '2025_02_19_1', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.619, '1uM': 0.341, '10uM': 0.142},
    {'Cell': '2025_02_19_21', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.325, '1uM': None, '10uM': 0.000},
    {'Cell': '2025_02_26_18', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.192, '1uM': 0.830, '10uM': 0.540},
    {'Cell': '2025_02_26_3', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.480, '1uM': 1.156, '10uM': 0.398},
    {'Cell': '2025_02_26_4', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 0.000, '1uM': 0.407, '10uM': 0.000},
    {'Cell': '2025_03_19_12', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 2.224, '1uM': 1.274, '10uM': 0.677},
    {'Cell': '2025_09_11_5', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.907, '1uM': 0.943, '10uM': 0.000},
    {'Cell': '2025_09_17_6', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 0.000, '1uM': 0.364, '10uM': 0.000},
    {'Cell': '2025_12_19_1', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 1.529, '1uM': 1.016, '10uM': 0.000},
    {'Cell': '2025_12_19_3', 'Type': 'True_DA', 'Subtype': 'Transient', 'Control': 0.000, '0.1uM': 2.633, '1uM': 0.554, '10uM': None},

    # Functionally DA Transient (5)
    {'Cell': '2025_09_17_1', 'Type': 'Functional_DA', 'Subtype': 'Transient', 'Control': 0.455, '0.1uM': 1.700, '1uM': 0.480, '10uM': 0.000, 'FlexMix_Posterior': 1.00},
    {'Cell': '2025_12_03_1', 'Type': 'Functional_DA', 'Subtype': 'Transient', 'Control': 0.437, '0.1uM': 1.308, '1uM': 0.000, '10uM': 0.000, 'FlexMix_Posterior': 1.00},
    {'Cell': '2024_10_24_1', 'Type': 'Functional_DA', 'Subtype': 'Transient', 'Control': 0.487, '0.1uM': 1.153, '1uM': 0.441, '10uM': None, 'FlexMix_Posterior': 1.00},
    {'Cell': '2024_12_12_19', 'Type': 'Functional_DA', 'Subtype': 'Transient', 'Control': 0.129, '0.1uM': 0.145, '1uM': 0.000, '10uM': 0.000, 'FlexMix_Posterior': 1.00},
    {'Cell': '2025_05_28_4', 'Type': 'Functional_DA', 'Subtype': 'Transient', 'Control': 0.774, '0.1uM': 1.447, '1uM': 0.287, '10uM': None, 'FlexMix_Posterior': 0.996},
]

df = pd.DataFrame(da_cells_data)

# Sort by Subtype then Type
df['Sort'] = df['Subtype'].map({'Sustained': 0, 'Transient': 1})
df['Sort2'] = df['Type'].map({'True_DA': 0, 'Functional_DA': 1})
df = df.sort_values(['Sort', 'Sort2', 'Cell']).drop(['Sort', 'Sort2'], axis=1)

# Create summary sheet
summary_data = [
    {'Category': 'DA Sustained', 'True_DA': 5, 'Functional_DA': 2, 'Total': 7},
    {'Category': 'DA Transient', 'True_DA': 12, 'Functional_DA': 5, 'Total': 17},
    {'Category': 'TOTAL', 'True_DA': 17, 'Functional_DA': 7, 'Total': 24},
]
summary = pd.DataFrame(summary_data)

# Save to Excel
output_path = os.path.join(OUTPUT_DIR, 'DA_cell_classification.xlsx')
with pd.ExcelWriter(output_path, engine='openpyxl') as writer:
    df.to_excel(writer, sheet_name='All_DA_Cells', index=False)
    summary.to_excel(writer, sheet_name='Summary', index=False)

    # Separate sheets for each subtype
    df[df['Subtype'] == 'Sustained'].to_excel(writer, sheet_name='DA_Sustained', index=False)
    df[df['Subtype'] == 'Transient'].to_excel(writer, sheet_name='DA_Transient', index=False)

print(f'Saved: {output_path}')
print(f'\nDA Cell Counts:')
print(f'  Sustained: {len(df[df["Subtype"] == "Sustained"])} cells')
print(f'  Transient: {len(df[df["Subtype"] == "Transient"])} cells')
print(f'  Total:     {len(df)} cells')
