# 09_plot_combined.R

## What this script does

`09_plot_combined.R` combines the gender plot and race plot into one publication-style figure.

It requires two plot objects to already exist in memory:

- `plot_Gender` from `07_plot_gender.R`
- `plot_Race` from `08_plot_race.R`

The script stacks the plots vertically using `patchwork` and collects the plot guides.

## Output

- In memory: `plot_combined`
- File: `out/plot_combined.png`

The saved PNG is 2400 x 2400 pixels.

## Interpretation

The combined figure brings the two primary visual comparisons into a single output suitable for manuscript or presentation use. Panel A summarizes adjusted gender comparisons, and panel B summarizes adjusted race comparisons, both with observed patient-level data overlaid.

The combined interpretation is that neither gender nor race shows a statistically significant adjusted association with days from Ex-fix to ORIF in the final negative binomial model.

