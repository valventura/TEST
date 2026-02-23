"""
Generate combined posterior probability Excel sheet
Includes results from both FlexMix models (with and without concomitant)
"""

import pandas as pd
import numpy as np
import os

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))

# Load data from both models
print("Loading posterior data from both models...")

# Model 1: With concomitant
df_concom = pd.read_excel('outputs_FlexMix_OptionA/FlexMix_Posterior_Probabilities.xlsx',
                          sheet_name='Cell_Posteriors')

# Model 2: Without concomitant
df_noconcom = pd.read_excel('outputs_FlexMix_NoConcomitant/FlexMix_NoConcomitant_Posteriors.xlsx',
                            sheet_name='Cell_Posteriors')

# The 7 functionally DA cells
FUNCTIONALLY_DA_CELLS = [
    '2025_09_17_1', '2025_06_04_13', '2025_12_03_1', '2024_10_24_1',
    '2024_12_12_19', '2025_05_28_4', '2024_10_24_7'
]

# True DA cells (Control = 0)
TRUE_DA_CELLS = df_concom[df_concom['Bio_Label'] == 'Dormant_Activated']['Cell'].tolist()

print(f"True DA cells: {len(TRUE_DA_CELLS)}")
print(f"Functionally DA cells: {len(FUNCTIONALLY_DA_CELLS)}")

# Create combined dataframe
# Start with concomitant model data
combined = df_concom[['Cell', 'Rabbit', 'Control_Freq', 'Control', '0.1 uM', '1 uM', '10 uM']].copy()

# Add DA classification
combined['DA_Category'] = combined['Cell'].apply(
    lambda x: 'True_DA' if x in TRUE_DA_CELLS
    else ('Functional_DA' if x in FUNCTIONALLY_DA_CELLS else 'Classical')
)

# Add concomitant model posteriors (DA cluster = 4)
combined['Concom_DA_Posterior'] = df_concom['Cluster_4_Posterior']
combined['Concom_Assigned_Cluster'] = df_concom['Assigned_Cluster']
combined['Concom_In_DA_Cluster'] = df_concom['Assigned_Cluster'] == 4

# Add no-concomitant model posteriors (DA cluster = 5 based on the R output)
# Merge by Cell
noconcom_subset = df_noconcom[['Cell', 'Assigned_Cluster', 'Mean_Max_Posterior']].copy()
noconcom_subset.columns = ['Cell', 'NoConcom_Assigned_Cluster', 'NoConcom_Max_Posterior']

# Find the DA cluster in no-concom model
da_cluster_noconcom = df_noconcom[df_noconcom['DA_Category'].isin(['True_DA', 'Functional_DA'])]['Assigned_Cluster'].mode()[0]
print(f"No-concomitant DA cluster: {da_cluster_noconcom}")

# Get the DA cluster posterior column
da_post_col = f'Cluster_{da_cluster_noconcom}_Posterior'
if da_post_col in df_noconcom.columns:
    noconcom_subset['NoConcom_DA_Posterior'] = df_noconcom[da_post_col].values
else:
    # Calculate from assigned cluster
    noconcom_subset['NoConcom_DA_Posterior'] = df_noconcom['Mean_Max_Posterior'].where(
        df_noconcom['Assigned_Cluster'] == da_cluster_noconcom, 0
    )

combined = combined.merge(noconcom_subset, on='Cell', how='left')
combined['NoConcom_In_DA_Cluster'] = combined['NoConcom_Assigned_Cluster'] == da_cluster_noconcom

# Calculate % change from control
combined['Pct_Change_0.1uM'] = np.where(
    combined['Control'] > 0,
    (combined['0.1 uM'] - combined['Control']) / combined['Control'] * 100,
    np.nan
)

# Sort by DA category and posterior
combined['Sort_Order'] = combined['DA_Category'].map({
    'True_DA': 0, 'Functional_DA': 1, 'Classical': 2
})
combined = combined.sort_values(['Sort_Order', 'Concom_DA_Posterior'], ascending=[True, False])
combined = combined.drop('Sort_Order', axis=1)

# Create summary statistics
summary_data = []

# True DA
true_da = combined[combined['DA_Category'] == 'True_DA']
summary_data.append({
    'Category': 'True DA',
    'N': len(true_da),
    'Avg_Control': true_da['Control'].mean(),
    'Concom_Recall': (true_da['Concom_In_DA_Cluster'].sum() / len(true_da) * 100) if len(true_da) > 0 else 0,
    'NoConcom_Recall': (true_da['NoConcom_In_DA_Cluster'].sum() / len(true_da) * 100) if len(true_da) > 0 else 0,
    'Avg_Concom_Posterior': true_da['Concom_DA_Posterior'].mean(),
    'Avg_NoConcom_Posterior': true_da['NoConcom_DA_Posterior'].mean() if 'NoConcom_DA_Posterior' in true_da.columns else np.nan
})

# Functional DA
func_da = combined[combined['DA_Category'] == 'Functional_DA']
summary_data.append({
    'Category': 'Functional DA',
    'N': len(func_da),
    'Avg_Control': func_da['Control'].mean(),
    'Concom_Recall': (func_da['Concom_In_DA_Cluster'].sum() / len(func_da) * 100) if len(func_da) > 0 else 0,
    'NoConcom_Recall': (func_da['NoConcom_In_DA_Cluster'].sum() / len(func_da) * 100) if len(func_da) > 0 else 0,
    'Avg_Concom_Posterior': func_da['Concom_DA_Posterior'].mean(),
    'Avg_NoConcom_Posterior': func_da['NoConcom_DA_Posterior'].mean() if 'NoConcom_DA_Posterior' in func_da.columns else np.nan
})

# Classical
classical = combined[combined['DA_Category'] == 'Classical']
classical_in_da = classical[classical['Concom_In_DA_Cluster']]
summary_data.append({
    'Category': 'Classical',
    'N': len(classical),
    'Avg_Control': classical['Control'].mean(),
    'Concom_Recall': f'{len(classical_in_da)} in DA cluster',
    'NoConcom_Recall': f'{classical["NoConcom_In_DA_Cluster"].sum()} in DA cluster',
    'Avg_Concom_Posterior': classical['Concom_DA_Posterior'].mean(),
    'Avg_NoConcom_Posterior': classical['NoConcom_DA_Posterior'].mean() if 'NoConcom_DA_Posterior' in classical.columns else np.nan
})

summary = pd.DataFrame(summary_data)

# Save to Excel with multiple sheets
output_path = os.path.join(OUTPUT_DIR, 'outputs_FlexMix_OptionA', 'FlexMix_Combined_Posteriors.xlsx')

with pd.ExcelWriter(output_path, engine='openpyxl') as writer:
    # Full data
    combined.to_excel(writer, sheet_name='All_Cells', index=False)

    # DA cells only
    da_only = combined[combined['DA_Category'].isin(['True_DA', 'Functional_DA'])]
    da_only.to_excel(writer, sheet_name='DA_Cells_Only', index=False)

    # Summary
    summary.to_excel(writer, sheet_name='Summary', index=False)

    # The 7 Functional DA cells
    func_da_detail = combined[combined['DA_Category'] == 'Functional_DA'][[
        'Cell', 'Control', '0.1 uM', '1 uM', '10 uM',
        'Concom_DA_Posterior', 'NoConcom_DA_Posterior', 'Pct_Change_0.1uM'
    ]]
    func_da_detail.to_excel(writer, sheet_name='7_Functional_DA', index=False)

print(f'Saved: {output_path}')

# Print summary
print('\n' + '='*70)
print('COMBINED POSTERIOR PROBABILITY SUMMARY')
print('='*70)
print(summary.to_string(index=False))

print('\n--- The 7 Functionally DA Cells ---')
print(func_da[['Cell', 'Control', 'Concom_DA_Posterior', 'NoConcom_DA_Posterior', 'Pct_Change_0.1uM']].to_string(index=False))
