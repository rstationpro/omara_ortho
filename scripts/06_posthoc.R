# =============================================================================
# 06_posthoc.R
#
# Purpose:
#   Pairwise post-hoc contrasts from the fitted negative binomial model.
#   Computes Female vs Male and Black vs White contrasts, stratified by
#   Extremity, at clinically meaningful reference covariate values.
#   Results are saved as CSVs and consumed by the plot scripts.
#
# Assumes:
#   - `orif` exists (from 01_data.R)
#   - `mod_final` exists (from 03_final_model.R)
#
# Outputs:
#   - out/posthoc_gender.csv
#   - out/posthoc_race.csv
# =============================================================================

if (!exists("orif")) {
  stop("Dataset `orif` not found. Run 01_data.R first.")
}

if (!exists("mod_final")) {
  stop("Object `mod_final` not found. Run 03_final_model.R first.")
}

out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)


# =============================================================================
# Reference covariate values
#
#   These fix all non-focal predictors at a "typical" patient profile so that
#   the contrasts reflect clinically meaningful comparisons.
#   ISS and Age are set at their sample means; they are mean-centered inside
#   the model formula so passing the raw mean produces a centred value of 0.
# =============================================================================

ref_for_gender <- list(
  Race      = "Black or African American",
  ISS       = mean(orif$ISS),
  GCS       = "15",
  Open      = "Yes",
  Age       = mean(orif$Age),
  Smoke     = "No",
  Drugs     = "No",
  Alcohol   = "No",
  Cirrhosis = "No",
  CHF       = "No",
  Diabetes  = "No"
)

ref_for_race <- list(
  Gender    = "Male",
  ISS       = mean(orif$ISS),
  GCS       = "15",
  Open      = "Yes",
  Age       = mean(orif$Age),
  Smoke     = "No",
  Drugs     = "No",
  Alcohol   = "No",
  Cirrhosis = "No",
  CHF       = "No",
  Diabetes  = "No"
)


# =============================================================================
# Gender contrasts: Female vs Male, within each Extremity
# =============================================================================

emm_gender <- emmeans(
  mod_final,
  pairwise ~ Gender | Extremity,
  type = "response",
  at   = ref_for_gender
)

cat("\n--- Gender estimated marginal means ---\n")
print(emm_gender$emmeans)


# =============================================================================
# Race contrasts: Black or African American vs White, within each Extremity
# =============================================================================

emm_race <- emmeans(
  mod_final,
  pairwise ~ Race | Extremity,
  type = "response",
  at   = ref_for_race
)

cat("\n--- Race estimated marginal means ---\n")
print(emm_race$emmeans)


# =============================================================================
# Format contrast tables
#   Recompute 95% CI on log scale for accuracy with ratio estimates.
# =============================================================================

format_contrasts <- function(emm_obj) {
  summary(emm_obj$contrasts, infer = c(TRUE, TRUE)) %>%
    dplyr::mutate(
      log_lower    = log(ratio) - 1.96 * SE,
      log_upper    = log(ratio) + 1.96 * SE,
      lower.CL     = round(exp(log_lower), 2),
      upper.CL     = round(exp(log_upper), 2),
      `Rate Ratio` = round(ratio, 2),
      `95% CI`     = paste0(lower.CL, " \u2013 ", upper.CL),
      `p-value`    = ifelse(
        p.value < 0.001,
        "<0.001",
        format(round(p.value, 3), nsmall = 3)
      )
    ) %>%
    dplyr::select(
      Extremity,
      Contrast = contrast,
      `Rate Ratio`,
      `95% CI`,
      `p-value`
    )
}

contrasts_gender <- format_contrasts(emm_gender)
contrasts_race   <- format_contrasts(emm_race)


# =============================================================================
# Save and print
# =============================================================================

write.csv(contrasts_gender, file.path(out_dir, "posthoc_gender.csv"), row.names = FALSE)
write.csv(contrasts_race,   file.path(out_dir, "posthoc_race.csv"),   row.names = FALSE)

cat("\n--- Gender contrasts ---\n")
print(contrasts_gender)

cat("\n--- Race contrasts ---\n")
print(contrasts_race)

message("\n06_posthoc.R complete — results saved to out/")
