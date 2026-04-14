# 00_setup.R

## What this script does

`00_setup.R` is the package-loading script for the project. It centralizes all R package dependencies needed for data cleaning, modeling, post-hoc comparisons, and plotting.

It loads packages for:

- Data handling: `dplyr`, `tidyr`, `stringr`, `forcats`, `purrr`, `readxl`
- Tables and model summaries: `table1`, `sjPlot`
- Modeling and contrasts: `MASS`, `emmeans`
- Visualization: `ggplot2`, `ggbeeswarm`, `ggsignif`, `patchwork`

## Output

This script does not write files to disk. Its output is the active R session state after all required packages are loaded.

## Interpretation

This script is the dependency foundation for the analysis pipeline. It should be sourced before any other script, unless `scripts/run_all.R` is used. If a package is missing, the project notes suggest either installing the package directly or restoring the project environment with `renv::restore()`.

