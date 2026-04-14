# 06_posthoc.R

## What this script does

`06_posthoc.R` calculates post-hoc pairwise contrasts from the fitted negative binomial model `mod_final`.

It uses `emmeans` to compare:

- Female vs Male within each extremity group
- Black or African American vs White within each extremity group

The contrasts are evaluated at clinically typical reference values:

- Mean ISS
- Mean age
- GCS of 15
- Open fracture status set to Yes
- Smoking, drugs, alcohol, cirrhosis, CHF, and diabetes set to No

## Output

- `out/posthoc_gender.csv`
- `out/posthoc_race.csv`

Gender contrasts:

- Tibia/Fibula: Female / Male rate ratio 1.21, 95% CI 0.88 to 1.67, p = 0.162
- Femur: Female / Male rate ratio 1.21, 95% CI 0.88 to 1.67, p = 0.162
- Ankle: Female / Male rate ratio 1.21, 95% CI 0.88 to 1.67, p = 0.162

Race contrasts:

- Tibia/Fibula: Black or African American / White rate ratio 0.90, 95% CI 0.68 to 1.20, p = 0.516
- Femur: Black or African American / White rate ratio 0.90, 95% CI 0.68 to 1.20, p = 0.516
- Ankle: Black or African American / White rate ratio 0.90, 95% CI 0.68 to 1.20, p = 0.516

## Interpretation

The post-hoc contrasts do not show statistically significant gender or race differences in the modeled time from Ex-fix to ORIF.

Because the final model does not include interactions between gender and extremity or race and extremity, the contrast estimates are the same across extremity strata. The stratification is still useful for presentation because the figures display results within each extremity category.

