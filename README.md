# External Fixation to ORIF: Predictors of Time to Definitive Surgery

This project analyzes predictors of the number of days from external fixation (ex-fix) to open reduction and internal fixation (ORIF) in orthopedic trauma patients. The primary statistical model is a negative binomial regression, selected after formal overdispersion screening ruled out standard Poisson regression.

## Getting Started

1. Open `omara_ortho_rob.Rproj` in RStudio (sets the working directory automatically).
2. Restore the package environment:
   ```r
   install.packages("renv")
   renv::restore()
   ```
3. Run the full pipeline:
   ```r
   source("scripts/run_all.R")
   ```

All outputs are written to the `out/` directory.

## Project Structure

```
omara_ortho_rob/
├── data/                          # Raw Excel data (not tracked in git)
├── scripts/
│   ├── 00_setup.R                 # Load all required R packages
│   ├── 01_data.R                  # Import, clean, recode, and filter data
│   ├── 02_overdispersion_check.R  # Assess overdispersion in Poisson model;
│   │                                compare Poisson, quasi-Poisson, and NB fits
│   ├── 03_final_model.R           # Fit the final negative binomial model;
│   │                                produce IRR coefficient table
│   ├── 04_sensitivity_analysis.R  # Side-by-side comparison of Poisson,
│   │                                quasi-Poisson, and NB results; flag terms
│   │                                where conclusions differ across families
│   ├── 06_posthoc.R               # Pairwise post-hoc contrasts via emmeans:
│   │                                Female vs Male and Black vs White,
│   │                                stratified by extremity
│   ├── 07_plot_gender.R           # Figure panel A: predicted days to ORIF
│   │                                by gender, faceted by extremity
│   ├── 08_plot_race.R             # Figure panel B: predicted days to ORIF
│   │                                by race, faceted by extremity
│   ├── 09_plot_combined.R         # Combine gender and race panels into a
│   │                                single publication-ready figure
│   └── run_all.R                  # Master runner; sources all scripts in order
├── out/                           # Generated outputs
│   ├── 02_model_comparison.csv
│   ├── 02_overdispersion_memo.txt
│   ├── 03_final_model_results.csv
│   ├── 03_final_model_notes.txt
│   ├── 04_sensitivity_comparison.csv
│   ├── 04_sensitivity_wide.csv
│   ├── 04_sensitivity_flags.csv
│   ├── posthoc_gender.csv
│   ├── posthoc_race.csv
│   ├── excluded.csv
│   ├── plot_Gender.png
│   ├── plot_Race.png
│   └── plot_combined.png
├── renv/                          # renv package library
├── renv.lock                      # Locked package versions
└── omara_ortho_rob.Rproj          # RStudio project file
```

## Methods

- **Outcome**: Days from external fixation to ORIF (count variable).
- **Model**: Negative binomial regression with a log link (`MASS::glm.nb`).
- **Covariates**: Gender, Race, ISS (mean-centered), GCS, open fracture status, extremity, age (mean-centered), smoking, drug use, alcohol use, cirrhosis, CHF, and diabetes.
- **Overdispersion**: The Pearson dispersion statistic from an initial Poisson model was 4.39, indicating substantial overdispersion. A likelihood ratio test confirmed the negative binomial model fits significantly better (p < 0.001; delta AIC = 177.5).
- **Post-hoc contrasts**: Estimated marginal means (`emmeans`) were used to compute pairwise rate ratios for gender and race, holding all other covariates at reference values.
- **Sensitivity analysis**: Poisson, quasi-Poisson, and negative binomial results were compared to assess robustness. Several associations that appeared significant under Poisson were attenuated after accounting for overdispersion.

## Key Findings

- **Femur fractures** were associated with significantly shorter time to ORIF compared to tibia/fibula fractures (IRR = 0.66, 95% CI 0.45--0.96, p = 0.030).
- **Gender** was not significantly associated with time to ORIF after adjusting for covariates (Male IRR = 0.83, 95% CI 0.63--1.08, p = 0.162). This association appeared significant under the Poisson model (p = 0.010) but was attenuated after correcting for overdispersion.
- **Race** was not significantly associated with time to ORIF (White vs Black IRR = 1.11, 95% CI 0.81--1.52, p = 0.516).
- **Open fracture status** was not significant in the negative binomial model (IRR = 1.25, 95% CI 0.94--1.66, p = 0.125), though it appeared significant under Poisson (p = 0.009).
- No other covariates (ISS, GCS, age, smoking, drug use, alcohol use, cirrhosis, CHF, diabetes) were significantly associated with time to ORIF in the final model.
- The sensitivity analysis confirmed that the direction of associations was generally consistent across model families, but statistical significance was attenuated when overdispersion was properly accounted for, underscoring the importance of appropriate model selection.

## Analytic Sample

- N = 126 patients after excluding deceased patients, outliers (>= 60 days), and categories with near-zero cell counts (Other Race, Other Extremity, Other Insurance, Renal failure = Yes).
- Excluded patients are logged in `out/excluded.csv`.
