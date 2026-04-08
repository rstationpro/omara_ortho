# =============================================================================
# 03_final_model.R
#
# Purpose:
#   Fit the selected final model for exfix_orif and produce a
#   manuscript-ready coefficient table.
#
#   Model selection rationale is documented in 02_overdispersion_check.R.
#   This script contains only the final model and its output.
#
# Assumes:
#   - `orif` dataset exists in the environment (from 01_data.R)
#
# Outputs:
#   - out/03_final_model_results.csv  (coefficient table)
#   - out/03_final_model_notes.txt    (formula, family, interpretation notes)
# =============================================================================


# =============================================================================
# SECTION 0: Setup
# =============================================================================

out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

if (!exists("orif")) {
  stop("Dataset `orif` not found. Run 01_data.R first.")
}


# =============================================================================
# SECTION 1: Configuration
#
#   Edit these two objects to change the model.
#   final_model_type options: "poisson", "quasipoisson", "negbin"
#   Default is "negbin" based on overdispersion screening in 02_overdispersion_check.R.
# =============================================================================

final_model_type <- "negbin"   # <-- change here if needed

final_formula <- exfix_orif ~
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

cat("\n--- Final model configuration ---\n")
cat("Model type :", final_model_type, "\n")
cat("Formula    :\n")
print(final_formula)


# =============================================================================
# SECTION 2: Fit final model
# =============================================================================

mod_final <- switch(
  final_model_type,

  poisson = glm(
    final_formula,
    family = poisson(link = "log"),
    data   = orif
  ),

  quasipoisson = glm(
    final_formula,
    family = quasipoisson(link = "log"),
    data   = orif
  ),

  negbin = MASS::glm.nb(
    final_formula,
    data = orif
  ),

  stop("final_model_type must be 'poisson', 'quasipoisson', or 'negbin'.")
)

# Report basic fit information
cat("\n--- Model fit ---\n")
cat("Family / type      :", final_model_type, "\n")
cat("N (observations)   :", nobs(mod_final), "\n")
cat("Residual df        :", df.residual(mod_final), "\n")
cat("Residual deviance  :", round(deviance(mod_final), 2), "\n")

if (final_model_type != "quasipoisson") {
  cat("AIC                :", round(AIC(mod_final), 2), "\n")
} else {
  cat("AIC                : not available (quasi-likelihood model)\n")
}

if (final_model_type == "negbin") {
  cat("Theta (dispersion) :", round(mod_final$theta, 3),
      " (SE:", round(mod_final$SE.theta, 3), ")\n")
}


# =============================================================================
# SECTION 3: Extract coefficient table
#
#   CI method: Wald intervals (estimate ± 1.96 * SE on log scale, then
#   exponentiated). This is used consistently across all three model types
#   so that results are directly comparable.
#
#   For Poisson and NB, profile likelihood CIs from confint() are more
#   accurate but slower. Wald CIs are acceptable for large samples and are
#   used here for consistency.
# =============================================================================

s       <- summary(mod_final)$coefficients
coef_df <- as.data.frame(s)
colnames(coef_df) <- c("estimate_log", "se", "statistic", "p_value")
coef_df$term      <- rownames(s)

# Wald 95% CI on log scale
coef_df$ci_lower_log <- coef_df$estimate_log - 1.96 * coef_df$se
coef_df$ci_upper_log <- coef_df$estimate_log + 1.96 * coef_df$se

# Exponentiated estimates and CIs (IRR / rate ratios)
coef_df$irr        <- exp(coef_df$estimate_log)
coef_df$ci_lower   <- exp(coef_df$ci_lower_log)
coef_df$ci_upper   <- exp(coef_df$ci_upper_log)

# Format p-values
coef_df$p_formatted <- ifelse(
  coef_df$p_value < 0.001,
  "<0.001",
  formatC(round(coef_df$p_value, 3), format = "f", digits = 3)
)

# Final clean table for manuscript
results_table <- coef_df %>%
  dplyr::select(
    term,
    estimate_log,
    se,
    statistic,
    p_value,
    p_formatted,
    irr,
    ci_lower,
    ci_upper,
    ci_lower_log,
    ci_upper_log
  ) %>%
  dplyr::mutate(
    dplyr::across(
      c(estimate_log, se, statistic, irr, ci_lower, ci_upper,
        ci_lower_log, ci_upper_log),
      ~ round(.x, 4)
    )
  ) %>%
  dplyr::arrange(term)


# =============================================================================
# SECTION 4: Console output
# =============================================================================

cat("\n")
cat(rep("=", 70), "\n", sep = "")
cat("FINAL MODEL RESULTS — Manuscript-facing output\n")
cat("Model type:", final_model_type, "\n")
cat(rep("=", 70), "\n", sep = "")

cat("\n--- Exponentiated estimates (IRR) with 95% Wald CIs ---\n")

display_table <- results_table %>%
  dplyr::transmute(
    Term    = term,
    IRR     = round(irr, 3),
    `95% CI Lower` = round(ci_lower, 3),
    `95% CI Upper` = round(ci_upper, 3),
    `p-value` = p_formatted
  )

print(as.data.frame(display_table), row.names = FALSE)

cat("\n--- Log-scale estimates (for reference) ---\n")

log_table <- results_table %>%
  dplyr::transmute(
    Term     = term,
    `log(IRR)` = round(estimate_log, 4),
    SE         = round(se, 4),
    Statistic  = round(statistic, 3),
    `p-value`  = p_formatted
  )

print(as.data.frame(log_table), row.names = FALSE)


# =============================================================================
# SECTION 5: Save outputs
# =============================================================================

# CSV: full coefficient table
results_path <- file.path(out_dir, "03_final_model_results.csv")
write.csv(results_table, results_path, row.names = FALSE)
cat("\nResults table saved to:", results_path, "\n")

# TXT: notes file
notes_lines <- c(
  "FINAL MODEL NOTES",
  paste("Generated:", Sys.time()),
  "",
  "MODEL TYPE:",
  paste(" ", final_model_type),
  "",
  "FORMULA:",
  paste(" ", deparse(final_formula, width.cutoff = 60), collapse = " "),
  "",
  "DATASET:",
  paste("  N (observations used):", nobs(mod_final)),
  "",
  "FIT STATISTICS:",
  paste("  Residual deviance:", round(deviance(mod_final), 2)),
  paste("  Residual df      :", df.residual(mod_final)),
  if (final_model_type != "quasipoisson")
    paste("  AIC              :", round(AIC(mod_final), 2))
  else
    "  AIC              : not available (quasi-likelihood)",
  if (final_model_type == "negbin")
    paste("  NB theta         :", round(mod_final$theta, 3))
  else
    NULL,
  "",
  "CI METHOD:",
  "  Wald intervals: estimate +/- 1.96 * SE on log scale, then exponentiated.",
  "  This is consistent across all model types in this workflow.",
  "",
  "INTERPRETATION NOTES:",
  "  Exponentiated estimates are incidence rate ratios (IRR).",
  "  IRR > 1: predictor associated with more days to ORIF.",
  "  IRR < 1: predictor associated with fewer days to ORIF.",
  "  These are the manuscript-facing results.",
  "  Sensitivity analysis across model families is in 04_sensitivity_analysis.R."
)

notes_path <- file.path(out_dir, "03_final_model_notes.txt")
writeLines(notes_lines[!sapply(notes_lines, is.null)], notes_path)
cat("Notes file saved to:", notes_path, "\n")

message("\n03_final_model.R complete.")
