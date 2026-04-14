# 01_data.R

## What this script does

`01_data.R` imports the raw Excel dataset from `data/Ex-fix to ORIF 4.23.25.xlsx`, cleans and recodes variables, applies exclusion criteria, and creates the analysis-ready data frame named `orif`.

The script:

- Reads the Excel sheet and removes trailing blank rows.
- Keeps a raw copy as `orif_original`.
- Renames the two timing outcomes to `admission_exfix` and `exfix_orif`.
- Removes patients who died and patients with extreme ORIF timing values of 60 days or more.
- Recodes race, extremity, insurance, GCS, open fracture status, smoking, drugs, alcohol, and comorbidities.
- Selects the variables needed for analysis.
- Drops rows with remaining missingness and removes sparse/problematic categories.
- Writes an audit file of excluded patients.

## Output

- In memory: `orif`, the cleaned analysis dataset.
- In memory: `orif_original`, the unmodified raw dataset.
- File: `out/excluded.csv`

The final analysis sample contains 126 patients. The exclusion audit file contains 69 excluded data rows.

## Interpretation

This script defines the population used by every downstream model and figure. The analysis is limited to living patients with non-extreme timing values, complete data, and sufficiently populated categories. Sparse categories such as `Other Race`, `Other` insurance, `Other` extremity, and renal failure cases are removed to avoid unstable model estimates.

Because this script determines who enters the model, changes here would affect every later coefficient, contrast, and plot.

