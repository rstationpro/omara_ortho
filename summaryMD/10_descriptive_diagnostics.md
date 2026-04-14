# 10_descriptive_diagnostics.R

## What this script does

`10_descriptive_diagnostics.R` is a standalone exploratory script for reviewing the data before modeling. It is intentionally not included in `run_all.R`, so it can be run manually when you want to inspect the outcome distribution and covariate balance.

The script examines:

- Overall distribution of `exfix_orif`
- Outcome summaries by gender
- Outcome summaries by race
- Outcome summaries by extremity
- Continuous covariates by gender and race
- Categorical covariates by gender and race
- Diagnostic plots for the outcome and covariates

## Output

The script writes these tables:

- `out/10_outcome_overall.csv`
- `out/10_outcome_by_gender.csv`
- `out/10_outcome_by_race.csv`
- `out/10_outcome_by_extremity.csv`
- `out/10_continuous_by_gender.csv`
- `out/10_continuous_by_race.csv`
- `out/10_categorical_by_gender.csv`
- `out/10_categorical_by_race.csv`
- `out/10_descriptive_memo.txt`

It also writes these figures:

- `out/10_hist_exfix_orif.png`
- `out/10_box_exfix_orif_by_gender.png`
- `out/10_box_exfix_orif_by_race.png`
- `out/10_box_exfix_orif_by_extremity.png`
- `out/10_hist_continuous_covariates.png`
- `out/10_bar_categorical_covariates.png`

Key descriptive findings:

- Final analysis sample: 126 patients
- Mean days from Ex-fix to ORIF: 7.77
- Median days from Ex-fix to ORIF: 7
- Range: 0 to 36
- Variance-to-mean ratio: 5.223
- Female patients had a higher crude mean than male patients: 8.96 vs 6.88 days
- White patients had a higher crude mean than Black or African American patients: 8.75 vs 7.24 days
- Femur injuries had the shortest crude time to ORIF: mean 4.70 days

## Interpretation

The diagnostic results support the decision to use a negative binomial model. The outcome is a non-negative count of days, is right-skewed, and has a variance-to-mean ratio far above 1, which is consistent with overdispersion.

The descriptive summaries show some crude differences by gender and race, but those groups also differ on important covariates such as age, insurance, smoking, drug use, diabetes, open fracture status, and extremity distribution. That imbalance supports using adjusted regression rather than relying only on raw group comparisons.

The strongest descriptive difference appears by extremity: femur injuries tend to have fewer days from Ex-fix to ORIF than tibia/fibula or ankle injuries. This agrees with the final negative binomial model, where femur injury is associated with a significantly lower rate ratio for time to ORIF compared with the reference extremity.

Overall, this script helps justify the analysis workflow: inspect the distribution first, confirm overdispersion, evaluate covariate balance, and then interpret the adjusted negative binomial model as the primary inference.

