# =============================================================================
# 00_setup.R
# Purpose : Load all required packages for the project in one place.
#           Run this script first (or let run_all.R handle it).
# Note    : If any package is missing run: install.packages("package_name")
#           or restore the full environment with: renv::restore()
# =============================================================================

library(dplyr)        # data wrangling
library(ggplot2)      # plotting
library(stringr)      # string operations
library(tidyr)        # reshaping data
library(forcats)      # factor handling
library(purrr)        # functional programming
library(readxl)       # read Excel files
library(table1)       # descriptive Table 1
library(sjPlot)       # model summary tables (tab_model)
library(emmeans)      # estimated marginal means and pairwise contrasts
library(MASS)         # negative binomial GLM (glm.nb)
library(ggbeeswarm)   # beeswarm jitter for plots
library(ggsignif)     # significance brackets on ggplots
library(patchwork)    # combine ggplot panels
