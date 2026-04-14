# 08_plot_race.R

## What this script does

`08_plot_race.R` creates figure panel B, showing model-predicted days from Ex-fix to ORIF by race, faceted by extremity.

The script:

- Builds a prediction grid varying `Race` and `Extremity`.
- Holds other covariates at reference values.
- Uses `mod_final` to predict expected days and 95% confidence intervals.
- Overlays raw patient-level data with beeswarm points.
- Adds large white circles for model-predicted means.
- Labels each predicted mean directly on the plot.

## Output

- In memory: `plot_Race`
- File: `out/plot_Race.png`

The saved PNG is 2400 x 1500 pixels.

## Interpretation

This plot presents adjusted race comparisons alongside the raw data distribution. The final model and post-hoc results do not show a statistically significant race difference in time from Ex-fix to ORIF.

The plot should be read as an adjusted visualization of model predictions by race and extremity, with the beeswarm points showing the spread of observed patient outcomes.

