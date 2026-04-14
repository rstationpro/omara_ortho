# 02_overdispersion_check.R

## What this script does

`02_overdispersion_check.R` evaluates whether a standard Poisson model is appropriate for the count outcome `exfix_orif`, which represents days from external fixation to ORIF.

It fits and compares:

- A standard Poisson model
- A quasi-Poisson model
- A negative binomial model

The model formula includes gender, race, ISS, GCS, open fracture status, extremity, age, smoking, drugs, alcohol, cirrhosis, CHF, and diabetes.

## Output

- `out/02_model_comparison.csv`
- `out/02_overdispersion_memo.txt`

Key results from the memo:

- Total analysis rows: 126
- Complete model cases: 126
- Pearson dispersion statistic: 4.386
- Deviance dispersion statistic: 4.149
- Overdispersion classification: substantial
- Poisson AIC: 942.64
- Negative binomial AIC: 765.12
- Delta AIC, Poisson minus negative binomial: 177.52
- Likelihood-ratio test p-value: 6.16e-41
- Negative binomial theta: 2.986
- Quasi-Poisson dispersion: 4.386

## Interpretation

The Poisson model is not adequate because the dispersion statistics are far above 1. A Pearson dispersion value of 4.386 indicates that the outcome varies much more than a Poisson model assumes.

The negative binomial model fits much better than the Poisson model, with a much lower AIC and a highly significant likelihood-ratio test. This supports using an overdispersion-adjusted model for inference. The script recommends negative binomial or quasi-Poisson inference, with the final choice handled in `03_final_model.R`.

