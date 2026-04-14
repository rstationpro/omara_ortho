# 04_sensitivity_analysis.R

## What this script does

`04_sensitivity_analysis.R` checks whether the study conclusions change when the same final model formula is fit with different count-model families.

It fits:

- Poisson
- Quasi-Poisson
- Negative binomial

Then it compares estimates, standard errors, p-values, IRRs, and confidence intervals across models.

## Output

- `out/04_sensitivity_comparison.csv`
- `out/04_sensitivity_wide.csv`
- `out/04_sensitivity_flags.csv`

The flags file evaluates 14 non-intercept terms. It checks for:

- Direction/sign changes
- Statistical-significance changes
- Standard-error inflation greater than 1.5 times the Poisson SE

Key findings:

- All evaluated terms show standard-error inflation under quasi-Poisson or negative binomial models.
- Three terms change statistical significance depending on model family:
  - `ExtremityFemur`
  - `GenderMale`
  - `OpenYes`
- One term, `GCS15`, changes direction across model families, but it is not statistically significant.

## Interpretation

The sensitivity analysis confirms that standard Poisson standard errors are too small. That is expected given the substantial overdispersion found in `02_overdispersion_check.R`.

The direction and significance of some terms are sensitive to model family, especially when comparing standard Poisson with overdispersion-adjusted models. The negative binomial results should be treated as the primary inference because that model directly addresses overdispersion and has much better fit than Poisson.

