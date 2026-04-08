# =============================================================================
# run_all.R
#
# Purpose:
#   Master runner — sources all scripts in the correct order.
#
# Setup (first time only):
#   install.packages("renv")
#   renv::restore()
#
# Usage:
#   1. Open omara_ortho_rob.Rproj in RStudio or VS Code
#      (this sets the working directory to the project root)
#   2. In the R terminal:
#      source("scripts/run_all.R")
#
# Pipeline:
#   00  Load all packages
#   01  Load and clean data          →  orif
#   02  Overdispersion assessment    →  out/02_*
#   03  Final NB model               →  mod_final, out/03_*
#   04  Sensitivity analysis         →  out/04_*
#   05  Post-hoc contrasts           →  out/posthoc_*.csv
#   07  Gender figure                →  out/plot_Gender.png
#   08  Race figure                  →  out/plot_Race.png
#   09  Combined figure              →  out/plot_combined.png
# =============================================================================

message("=== Starting analysis pipeline ===\n")

# --- Setup ---
source("scripts/00_setup.R")

# --- Data ---
source("scripts/01_data.R")

# --- Modeling (reviewer-response pipeline) ---
source("scripts/02_overdispersion_check.R")
source("scripts/03_final_model.R")
source("scripts/04_sensitivity_analysis.R")

# --- Post-hoc & Figures ---
source("scripts/06_posthoc.R")
source("scripts/07_plot_gender.R")
source("scripts/08_plot_race.R")
source("scripts/09_plot_combined.R")

message("\n=== Pipeline complete. All outputs written to out/ ===")
