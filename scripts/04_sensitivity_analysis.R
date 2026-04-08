# =============================================================================
# 04_sensitivity_analysis.R
#
# Purpose:
#   Fit Poisson, quasi-Poisson, and negative binomial models using the same
#   formula as the final model (03_final_model.R) and compare coefficient
#   estimates, standard errors, and p-values across all three families.
#
#   This script answers: Do conclusions change materially if a different model
#   family is used? It is a sensitivity check — it does not change the final
#   model, which remains the negative binomial model in 03_final_model.R.
#
# Assumes:
#   - `orif` dataset exists (from 01_data.R)
#   - `final_formula` exists (from 03_final_model.R), OR defined below as fallback
#
# Outputs:
#   - out/04_sensitivity_comparison.csv  (long-format: all models, all terms)
#   - out/04_sensitivity_wide.csv        (wide-format: one row per term)
#   - out/04_sensitivity_flags.csv       (terms where conclusions differ)
# =============================================================================


# =============================================================================
# SECTION 0: Setup
# =============================================================================

out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

if (!exists("orif")) {
  stop("Dataset `orif` not found. Run 01_data.R first.")
}

# Use final_formula from 03_final_model.R if available; otherwise re-specify.
if (!exists("final_formula")) {
  message("NOTE: `final_formula` not found in environment. Using built-in fallback.")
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
}

cat("\n--- Formula used for sensitivity analysis ---\n")
print(final_formula)


# =============================================================================
# SECTION 1: Fit all three model families
# =============================================================================

cat("\n--- Fitting models ---\n")

mod_sens_poisson <- glm(
  final_formula,
  family = poisson(link = "log"),
  data   = orif
)
cat("Poisson      : done\n")

mod_sens_quasi <- glm(
  final_formula,
  family = quasipoisson(link = "log"),
  data   = orif
)
cat("Quasi-Poisson: done\n")

mod_sens_nb <- MASS::glm.nb(
  final_formula,
  data = orif
)
cat("Neg. Binomial: done\n")


# =============================================================================
# SECTION 2: Extract coefficient tables — long format
# =============================================================================

extract_sens_coefs <- function(mod, model_label) {
  s <- summary(mod)$coefficients
  df <- as.data.frame(s)
  colnames(df) <- c("estimate_log", "se", "statistic", "p_value")
  df$term  <- rownames(s)
  df$model <- model_label

  df$ci_lower_log <- df$estimate_log - 1.96 * df$se
  df$ci_upper_log <- df$estimate_log + 1.96 * df$se
  df$irr      <- exp(df$estimate_log)
  df$ci_lower <- exp(df$ci_lower_log)
  df$ci_upper <- exp(df$ci_upper_log)

  df$p_formatted <- ifelse(
    df$p_value < 0.001,
    "<0.001",
    formatC(round(df$p_value, 3), format = "f", digits = 3)
  )

  df[, c("model", "term",
         "estimate_log", "se", "statistic",
         "irr", "ci_lower", "ci_upper",
         "ci_lower_log", "ci_upper_log",
         "p_value", "p_formatted")]
}

coef_poisson <- extract_sens_coefs(mod_sens_poisson, "Poisson")
coef_quasi   <- extract_sens_coefs(mod_sens_quasi,   "Quasi-Poisson")
coef_nb      <- extract_sens_coefs(mod_sens_nb,      "NegBin")

sens_long <- rbind(coef_poisson, coef_quasi, coef_nb) %>%
  dplyr::mutate(
    dplyr::across(
      c(estimate_log, se, statistic, irr, ci_lower, ci_upper,
        ci_lower_log, ci_upper_log),
      ~ round(.x, 4)
    )
  ) %>%
  dplyr::arrange(term, model)

long_path <- file.path(out_dir, "04_sensitivity_comparison.csv")
write.csv(sens_long, long_path, row.names = FALSE)
cat("\nLong-format table saved to:", long_path, "\n")


# =============================================================================
# SECTION 3: Wide format — one row per term
# =============================================================================

sens_wide <- sens_long %>%
  dplyr::select(model, term, estimate_log, se, p_value, irr) %>%
  tidyr::pivot_wider(
    names_from  = model,
    values_from = c(estimate_log, se, p_value, irr),
    names_glue  = "{model}_{.value}"
  ) %>%
  dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4))) %>%
  dplyr::arrange(term)

wide_path <- file.path(out_dir, "04_sensitivity_wide.csv")
write.csv(sens_wide, wide_path, row.names = FALSE)
cat("Wide-format table saved to:", wide_path, "\n")


# =============================================================================
# SECTION 4: Flag terms where conclusions differ
#
#   Checks per non-intercept term:
#   (a) Sign change: IRR direction flips between any two models
#   (b) Significance change: significant in at least one model but not all
#   (c) SE inflation: SE in Quasi-Poisson or NB > 1.5x SE in Poisson
# =============================================================================

p_vals <- sens_long %>%
  dplyr::select(term, model, estimate_log, se, p_value, irr) %>%
  tidyr::pivot_wider(
    names_from  = model,
    values_from = c(estimate_log, se, p_value, irr)
  )

names(p_vals) <- gsub("[- ]", "_", names(p_vals))

p_vals <- p_vals %>%
  dplyr::filter(term != "(Intercept)") %>%
  dplyr::mutate(
    sign_poisson = sign(irr_Poisson - 1),
    sign_quasi   = sign(irr_Quasi_Poisson - 1),
    sign_nb      = sign(irr_NegBin - 1),

    flag_sign_change = (sign_poisson != sign_quasi) |
                       (sign_poisson != sign_nb)    |
                       (sign_quasi   != sign_nb),

    sig_poisson = p_value_Poisson       < 0.05,
    sig_quasi   = p_value_Quasi_Poisson < 0.05,
    sig_nb      = p_value_NegBin        < 0.05,

    flag_sig_change = (sig_poisson != sig_quasi) |
                      (sig_poisson != sig_nb)    |
                      (sig_quasi   != sig_nb),

    se_ratio_quasi = se_Quasi_Poisson / se_Poisson,
    se_ratio_nb    = se_NegBin        / se_Poisson,

    flag_se_inflation = (se_ratio_quasi > 1.5) | (se_ratio_nb > 1.5),

    flag_any = flag_sign_change | flag_sig_change | flag_se_inflation
  )

flags_df <- p_vals %>%
  dplyr::select(
    term,
    irr_Poisson, irr_Quasi_Poisson, irr_NegBin,
    p_value_Poisson, p_value_Quasi_Poisson, p_value_NegBin,
    se_Poisson, se_Quasi_Poisson, se_NegBin,
    se_ratio_quasi, se_ratio_nb,
    flag_sign_change, flag_sig_change, flag_se_inflation, flag_any
  ) %>%
  dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 4)))

flags_path <- file.path(out_dir, "04_sensitivity_flags.csv")
write.csv(flags_df, flags_path, row.names = FALSE)
cat("Flags table saved to:", flags_path, "\n")


# =============================================================================
# SECTION 5: Console summary
# =============================================================================

cat("\n")
cat(rep("=", 70), "\n", sep = "")
cat("SENSITIVITY ANALYSIS SUMMARY\n")
cat(rep("=", 70), "\n", sep = "")

n_terms <- nrow(flags_df)
n_sign  <- sum(flags_df$flag_sign_change,  na.rm = TRUE)
n_sig   <- sum(flags_df$flag_sig_change,   na.rm = TRUE)
n_se    <- sum(flags_df$flag_se_inflation, na.rm = TRUE)
n_any   <- sum(flags_df$flag_any,          na.rm = TRUE)

cat("Non-intercept terms evaluated :", n_terms, "\n")
cat("Terms with sign change         :", n_sign,
    if (n_sign == 0) "(none — direction consistent)" else "(review!)", "\n")
cat("Terms with significance change :", n_sig,
    if (n_sig == 0)  "(none — significance consistent)" else "(review!)", "\n")
cat("Terms with SE inflation >1.5x  :", n_se,
    if (n_se == 0)   "(none — SEs similar)" else "(expected if overdispersion present)", "\n")
cat("Terms with any flag            :", n_any, "/", n_terms, "\n")

if (n_sign > 0) {
  cat("\n>> SIGN CHANGES (direction reversal):\n")
  sign_terms <- flags_df$term[flags_df$flag_sign_change & !is.na(flags_df$flag_sign_change)]
  cat("  ", paste(sign_terms, collapse = ", "), "\n")
  cat("   IRR is on different sides of 1.0 across model families.\n")
}

if (n_sig > 0) {
  cat("\n>> SIGNIFICANCE CHANGES (p < 0.05 threshold):\n")
  sig_terms <- flags_df$term[flags_df$flag_sig_change & !is.na(flags_df$flag_sig_change)]
  cat("  ", paste(sig_terms, collapse = ", "), "\n")
  cat("   Significance is not consistent across model families.\n")
  cat("   Final inference should be based on the NegBin model (03_final_model.R).\n")
}

if (n_se > 0) {
  cat("\n>> SE INFLATION (quasi-Poisson or NB SE > 1.5x Poisson SE):\n")
  se_terms <- flags_df$term[flags_df$flag_se_inflation & !is.na(flags_df$flag_se_inflation)]
  cat("  ", paste(se_terms, collapse = ", "), "\n")
  cat("   This is expected when overdispersion is present and confirms\n")
  cat("   that the Poisson SEs are underestimated.\n")
}

if (n_any == 0) {
  cat("\n>> No material differences detected across model families.\n")
  cat("   Sensitivity analysis supports the robustness of the NegBin results.\n")
} else if (n_sign == 0 && n_sig == 0) {
  cat("\n>> Conclusions (direction and significance) are consistent across models.\n")
  cat("   SE differences are consistent with overdispersion correction.\n")
  cat("   Sensitivity analysis supports the robustness of the NegBin results.\n")
} else {
  cat("\n>> Material differences exist. Review flagged terms before finalizing.\n")
}

cat(rep("=", 70), "\n", sep = "")

cat("\n--- Wide-format comparison (IRR and p-values) ---\n")
display_wide <- sens_wide %>%
  dplyr::select(
    term,
    dplyr::starts_with("Poisson_irr"),
    dplyr::starts_with("Quasi_Poisson_irr"),
    dplyr::starts_with("NegBin_irr"),
    dplyr::starts_with("Poisson_p"),
    dplyr::starts_with("Quasi_Poisson_p"),
    dplyr::starts_with("NegBin_p")
  )
print(as.data.frame(display_wide), row.names = FALSE)

message("\n04_sensitivity_analysis.R complete.")
