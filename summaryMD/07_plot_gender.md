# 07_plot_gender.R

## What this script does

`07_plot_gender.R` creates figure panel A, showing model-predicted days from Ex-fix to ORIF by gender, faceted by extremity.

The script:

- Builds a prediction grid varying `Gender` and `Extremity`.
- Holds other covariates at reference values.
- Uses `mod_final` to predict expected days and 95% confidence intervals.
- Overlays raw patient-level data with beeswarm points.
- Adds large white circles for model-predicted means.
- Labels each predicted mean directly on the plot.

## Output

- In memory: `plot_Gender`
- File: `out/plot_Gender.png`

The saved PNG is 2400 x 1500 pixels.

## Interpretation

This plot presents gender comparisons visually while preserving the observed data distribution. The raw points show patient-level variation, while the white circles show adjusted model predictions.

The underlying post-hoc contrast estimates indicate no statistically significant Female vs Male difference in time to ORIF. The figure is best interpreted as an adjusted visual summary, not as evidence of a significant gender effect.

