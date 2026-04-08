# =============================================================================
# 02_overdispersion_check.R
#
# Purpose:
#   Formally evaluate whether overdispersion is present in the count outcome
#   (exfix_orif) under a standard Poisson model, and compare Poisson,
#   quasi-Poisson, and negative binomial models as alternatives.
#
#   This script exists to address the reviewer concern that a standard Poisson
#   model may be inappropriate when overdispersion is present. It does not
#   select a final model — that is done in 03_final_model.R.
#
# Assumes:
#   - `orif` dataset already exists in the environment (from 01_data.R)
#
# Outputs:
#   - out/02_model_comparison.csv   (side-by-side coef/SE/p comparison)
#   - out/02_overdispersion_memo.txt (plain-text summary for manuscript workflow)
# =============================================================================


# =============================================================================
# SECTION 0: Setup
# =============================================================================

# Output directory
out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Confirm dataset is present
if (!exists("orif")) {
  stop("Dataset `orif` not found. Run 01_data.R first.")
}

# Report complete cases used for modeling
model_vars <- c(
  "exfix_orif", "Gender", "Race", "ISS", "GCS", "Open", "Extremity",
  "Age", "Smoke", "Drugs", "Alcohol", "Cirrhosis", "CHF", "Diabetes"
)

n_complete <- sum(complete.cases(orif[, model_vars]))
n_total    <- nrow(orif)

cat("\n--- Complete cases for modeling ---\n")
cat("Total rows in orif       :", n_total, "\n")
cat("Complete cases (model vars):", n_complete, "\n")
if (n_complete < n_total) {
  cat("NOTE:", n_total - n_complete,
      "rows have missing values in modeling variables.\n")
}


# =============================================================================
# SECTION 1: Candidate formula
#
#   Edit this formula to change the model specification.
#   This is the main effects model (no interactions) used for overdispersion
#   screening. Interactions can be added in 03_final_model.R if warranted.
# =============================================================================

candidate_formula <- exfix_orif ~
  Gender +
  Race +
  scale(ISS, scale = FALSE) +
  GCS +
  Open +
  Extremity +
  scale(Age, scale = FALSE) +
  Smoke +
  Drugs +
  Alcohol +
  Cirrhosis +
  CHF +
  Diabetes

cat("\n--- Candidate formula ---\n")
print(candidate_formula)


# =============================================================================
# SECTION 2: Fit Poisson model
# =============================================================================

mod_poisson <- glm(
  candidate_formula,
  family = poisson(link = "log"),
  data   = orif
)

cat("\n--- Poisson model summary ---\n")
cat("AIC                  :", round(AIC(mod_poisson), 2), "\n")
cat("Residual deviance    :", round(deviance(mod_poisson), 2), "\n")
cat("Residual df          :", df.residual(mod_poisson), "\n")
cat("Deviance / df (ratio):", round(deviance(mod_poisson) / df.residual(mod_poisson), 3),
    "\n")


# =============================================================================
# SECTION 3: Overdispersion assessment
#
#   Two standard measures are reported:
#   (a) Pearson dispersion = sum(Pearson residuals^2) / residual df
#       Expectation under Poisson = 1.0
#   (b) Deviance dispersion = residual deviance / residual df
#       Also expected to be ~1.0 under Poisson
#
#   Values substantially > 1 indicate overdispersion.
#   Rule of thumb labels used below: <1.5 minimal, 1.5-3 mild, >3 substantial.
# =============================================================================

pearson_disp <- sum(residuals(mod_poisson, type = "pearson")^2) /
  df.residual(mod_poisson)

deviance_disp <- deviance(mod_poisson) / df.residual(mod_poisson)

# Label overdispersion severity
disp_label <- dplyr::case_when(
  pearson_disp < 1.5 ~ "minimal",
  pearson_disp < 3.0 ~ "mild",
  TRUE               ~ "substantial"
)

cat("\n=== OVERDISPERSION ASSESSMENT ===\n")
cat("Pearson dispersion statistic  :", round(pearson_disp, 3), "\n")
cat("Deviance dispersion statistic :", round(deviance_disp, 3), "\n")
cat("Severity label                :", disp_label, "\n")

if (pearson_disp > 1.5) {
  cat(
    "\nNOTE: Pearson dispersion >1.5 suggests that the standard Poisson model\n",
    "may underestimate standard errors, leading to artificially narrow CIs\n",
    "and inflated Type I error. Overdispersion-adjusted models are warranted.\n"
  )
} else {
  cat(
    "\nNOTE: Pearson dispersion is close to 1. Overdispersion appears minimal.\n",
    "Poisson may be adequate, but comparison with NB is still reported.\n"
  )
}


# =============================================================================
# SECTION 4: Fit quasi-Poisson model
#
#   Quasi-Poisson adjusts SEs by a scale factor equal to the estimated
#   dispersion. It does not change point estimates relative to Poisson.
#   It does not have a proper likelihood and therefore has no AIC.
# =============================================================================

mod_quasi <- glm(
  candidate_formula,
  family = quasipoisson(link = "log"),
  data   = orif
)

quasi_disp <- summary(mod_quasi)$dispersion

cat("\n--- Quasi-Poisson model ---\n")
cat("Dispersion estimate  :", round(quasi_disp, 3), "\n")
cat("SE inflation factor  : sqrt(", round(quasi_disp, 3), ") =",
    round(sqrt(quasi_disp), 3), "\n")
cat("(No AIC — quasi-likelihood model)\n")


# =============================================================================
# SECTION 5: Fit negative binomial model
#
#   NB introduces a dispersion parameter (theta) to explicitly model
#   excess variance. It is a proper likelihood model (has AIC).
#   Smaller theta = more overdispersion relative to Poisson.
# =============================================================================

mod_nb <- MASS::glm.nb(
  candidate_formula,
  data = orif
)

cat("\n--- Negative Binomial model ---\n")
cat("AIC              :", round(AIC(mod_nb), 2), "\n")
cat("Theta (dispersion):", round(mod_nb$theta, 3),
    " (SE:", round(mod_nb$SE.theta, 3), ")\n")
cat("Residual deviance :", round(deviance(mod_nb), 2), "\n")
cat("Residual df       :", df.residual(mod_nb), "\n")


# =============================================================================
# SECTION 6: Formal Poisson vs NB comparison
#
#   Likelihood ratio test: NB is a generalization of Poisson.
#   Significant p-value confirms NB fits substantially better.
#   AIC difference > 2 is conventionally meaningful; > 10 is strong.
# =============================================================================

aic_diff  <- AIC(mod_poisson) - AIC(mod_nb)
lrt_stat  <- 2 * as.numeric(logLik(mod_nb) - logLik(mod_poisson))
lrt_p     <- pchisq(lrt_stat, df = 1, lower.tail = FALSE)

cat("\n=== POISSON vs NEGATIVE BINOMIAL COMPARISON ===\n")
cat("AIC (Poisson)  :", round(AIC(mod_poisson), 2), "\n")
cat("AIC (NB)       :", round(AIC(mod_nb), 2), "\n")
cat("Delta AIC      :", round(aic_diff, 2),
    "(positive = NB is better)\n")
cat("LRT statistic  :", round(lrt_stat, 3), "\n")
cat("LRT p-value    :", format(lrt_p, digits = 3, scientific = TRUE), "\n")

if (lrt_p < 0.05 & aic_diff > 2) {
  cat(">> NB fits significantly better. Overdispersion confirmed formally.\n")
} else if (aic_diff > 2) {
  cat(">> NB has notably lower AIC. NB preferred on model fit grounds.\n")
} else {
  cat(">> Evidence for NB over Poisson is weak. Review dispersion carefully.\n")
}


# =============================================================================
# SECTION 7: Side-by-side coefficient comparison table
#
#   Extracts estimate, SE, and p-value from all three models for each term.
#   This makes it easy to see how SEs change across model families.
# =============================================================================

# Helper: extract coefficient table from a fitted model
extract_coefs <- function(mod, model_label) {
  s   <- summary(mod)$coefficients
  # Standardise column names regardless of z/t statistic label
  df  <- as.data.frame(s)
  colnames(df) <- c("estimate", "se", "statistic", "p_value")
  df$term      <- rownames(s)
  df$model     <- model_label
  df[, c("model", "term", "estimate", "se", "statistic", "p_value")]
}

coef_poisson <- extract_coefs(mod_poisson, "Poisson")
coef_quasi   <- extract_coefs(mod_quasi,   "Quasi-Poisson")
coef_nb      <- extract_coefs(mod_nb,      "NegBin")

# Wide format: one row per term, columns for each model's estimate/SE/p
coef_long <- rbind(coef_poisson, coef_quasi, coef_nb)

coef_wide <- coef_long %>%
  dplyr::select(model, term, estimate, se, p_value) %>%
  tidyr::pivot_wider(
    names_from  = model,
    values_from = c(estimate, se, p_value),
    names_glue  = "{model}_{.value}"
  ) %>%
  dplyr::mutate(
    dplyr::across(where(is.numeric), ~ round(.x, 4))
  ) %>%
  dplyr::arrange(term)

cat("\n--- Side-by-side coefficient comparison (rounded) ---\n")
print(as.data.frame(coef_wide), row.names = FALSE)

# Save comparison CSV
comparison_path <- file.path(out_dir, "02_model_comparison.csv")
write.csv(coef_wide, comparison_path, row.names = FALSE)
cat("\nComparison table saved to:", comparison_path, "\n")


# =============================================================================
# SECTION 8: Plain-text memo for reviewer/manuscript workflow
# =============================================================================

memo_lines <- c(
  "OVERDISPERSION SCREENING MEMO",
  paste("Generated:", Sys.time()),
  "",
  "CANDIDATE FORMULA:",
  deparse(candidate_formula),
  "",
  "DATASET:",
  paste("  N (total orif rows)   :", n_total),
  paste("  N (complete for model):", n_complete),
  "",
  "OVERDISPERSION RESULTS:",
  paste("  Pearson dispersion statistic (Poisson)  :", round(pearson_disp, 3)),
  paste("  Deviance dispersion statistic (Poisson) :", round(deviance_disp, 3)),
  paste("  Severity classification                 :", disp_label),
  "",
  "MODEL COMPARISON:",
  paste("  AIC - Poisson           :", round(AIC(mod_poisson), 2)),
  paste("  AIC - Negative Binomial :", round(AIC(mod_nb), 2)),
  paste("  Delta AIC (Pois - NB)   :", round(aic_diff, 2)),
  paste("  LRT p-value             :", format(lrt_p, digits = 3)),
  paste("  NB theta                :", round(mod_nb$theta, 3)),
  paste("  Quasi-Poisson dispersion:", round(quasi_disp, 3)),
  "",
  "INTERPRETATION:",
  paste0(
    "  The Pearson dispersion statistic of ", round(pearson_disp, 2),
    " indicates ", disp_label, " overdispersion in the Poisson model."
  ),
  if (pearson_disp > 1.5) {
    paste0(
      "  Because overdispersion is present, a standard Poisson model is likely\n",
      "  to produce standard errors that are too small, leading to confidence\n",
      "  intervals that are too narrow and p-values that may be falsely small.\n",
      "  Inference should be based on an overdispersion-adjusted model\n",
      "  (quasi-Poisson or negative binomial) rather than the standard Poisson."
    )
  } else {
    "  Overdispersion is minimal. Poisson may be adequate; NB is still available."
  },
  "",
  "SELECTED APPROACH:",
  "  Final model choice is made in 03_final_model.R.",
  "  Default selection is negative binomial (proper likelihood, AIC comparable).",
  "  Quasi-Poisson is reported as a sensitivity check in 04_sensitivity_analysis.R."
)

memo_path <- file.path(out_dir, "02_overdispersion_memo.txt")
writeLines(memo_lines, memo_path)
cat("Memo saved to:", memo_path, "\n")


# =============================================================================
# SECTION 9: Concise console interpretation
# =============================================================================

cat("\n")
cat(rep("=", 60), "\n", sep = "")
cat("SUMMARY\n")
cat(rep("=", 60), "\n", sep = "")
cat("Pearson dispersion (Poisson):", round(pearson_disp, 2), "->", disp_label, "\n")
cat("AIC gain from NB over Poisson:", round(aic_diff, 1), "units\n")
cat("LRT p-value (NB vs Poisson):", format(lrt_p, digits = 3), "\n")
cat(
  if (pearson_disp > 1.5)
    "RECOMMENDATION: Use NB (or quasi-Poisson) for final inference.\n"
  else
    "RECOMMENDATION: Overdispersion is minor; NB still preferred for safety.\n"
)
cat(rep("=", 60), "\n", sep = "")

message("\n02_overdispersion_check.R complete.")
