# run_all.R

## What this script does

`run_all.R` is the master pipeline runner. It sources every analysis script in the correct order so the required objects exist before downstream steps use them.

The pipeline order is:

1. `00_setup.R`
2. `01_data.R`
3. `02_overdispersion_check.R`
4. `03_final_model.R`
5. `04_sensitivity_analysis.R`
6. `06_posthoc.R`
7. `07_plot_gender.R`
8. `08_plot_race.R`
9. `09_plot_combined.R`

## Output

`run_all.R` itself does not create unique output files beyond the files written by the scripts it sources. Running it should produce the full set of analysis outputs in `out/`, including:

- `out/excluded.csv`
- `out/02_model_comparison.csv`
- `out/02_overdispersion_memo.txt`
- `out/03_final_model_results.csv`
- `out/03_final_model_notes.txt`
- `out/04_sensitivity_comparison.csv`
- `out/04_sensitivity_wide.csv`
- `out/04_sensitivity_flags.csv`
- `out/posthoc_gender.csv`
- `out/posthoc_race.csv`
- `out/plot_Gender.png`
- `out/plot_Race.png`
- `out/plot_combined.png`

## Interpretation

This is the easiest way to reproduce the entire analysis from a clean R session. It ensures the data object, model object, post-hoc outputs, and plot objects are created in the required sequence.

The full pipeline supports a reviewer-response workflow: it documents why Poisson regression is not adequate, fits a negative binomial final model, checks sensitivity across model families, and produces manuscript-facing tables and figures.

