# 03_final_model.R

## What this script does

`03_final_model.R` fits the selected final model for `exfix_orif`, the number of days from external fixation to ORIF.

The configured final model type is negative binomial. The model includes:

- Gender
- Race
- ISS, mean-centered through `scale(ISS, scale = FALSE)`
- GCS
- Open fracture status
- Extremity
- Age, mean-centered through `scale(Age, scale = FALSE)`
- Smoking
- Drug use
- Alcohol use
- Cirrhosis
- CHF
- Diabetes

The script exponentiates model coefficients into incidence rate ratios, or IRRs, and calculates Wald 95% confidence intervals.

## Output

- In memory: `mod_final`
- `out/03_final_model_results.csv`
- `out/03_final_model_notes.txt`

Key model details:

- Model type: negative binomial
- Observations used: 126
- Residual deviance: 132.51
- Residual df: 111
- AIC: 765.12
- Negative binomial theta: 2.986

Important coefficient results:

- `ExtremityFemur`: IRR 0.6591, 95% CI 0.4519 to 0.9614, p = 0.030
- `GenderMale`: IRR 0.8274, 95% CI 0.6344 to 1.0791, p = 0.162
- `RaceWhite`: IRR 1.1103, 95% CI 0.8100 to 1.5219, p = 0.516
- `OpenYes`: IRR 1.2487, 95% CI 0.9399 to 1.6592, p = 0.125

## Interpretation

The final model uses negative binomial regression because the earlier overdispersion check showed that Poisson assumptions were violated.

IRRs above 1 indicate longer time from Ex-fix to ORIF; IRRs below 1 indicate shorter time. In this model, femur injuries are associated with fewer days to ORIF compared with the reference extremity, Tibia/Fibula. Gender and race are not statistically significant in the final negative binomial model.

