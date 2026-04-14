# =============================================================================
# 10_descriptive_diagnostics.R
#
# Purpose:
#   Exploratory/descriptive checks to review outcome distribution, covariate
#   distributions, and covariate balance by Gender and Race before deciding how
#   to model days from Ex-fix to ORIF.
#
#   This script is intentionally not sourced by run_all.R. Run it manually when
#   you want diagnostic tables and plots.
#
# Usage:
#   source("scripts/00_setup.R")
#   source("scripts/01_data.R")
#   source("scripts/10_descriptive_diagnostics.R")
#
# Outputs:
#   - out/10_outcome_overall.csv
#   - out/10_outcome_by_gender.csv
#   - out/10_outcome_by_race.csv
#   - out/10_outcome_by_extremity.csv
#   - out/10_continuous_by_gender.csv
#   - out/10_continuous_by_race.csv
#   - out/10_categorical_by_gender.csv
#   - out/10_categorical_by_race.csv
#   - out/10_descriptive_memo.txt
#   - out/10_hist_exfix_orif.png
#   - out/10_box_exfix_orif_by_gender.png
#   - out/10_box_exfix_orif_by_race.png
#   - out/10_box_exfix_orif_by_extremity.png
#   - out/10_hist_continuous_covariates.png
#   - out/10_bar_categorical_covariates.png
# =============================================================================

out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

if (!exists("orif")) {
  stop("Dataset `orif` not found. Run 01_data.R first.")
}



summarise_outcome <- function(data) {
  data %>%
    dplyr::summarise(
      n      = dplyr::n(),
      mean   = mean(exfix_orif),
      sd     = sd(exfix_orif),
      median = median(exfix_orif),
      q1     = as.numeric(stats::quantile(exfix_orif, 0.25)),
      q3     = as.numeric(stats::quantile(exfix_orif, 0.75)),
      min    = min(exfix_orif),
      max    = max(exfix_orif),
      zeros  = sum(exfix_orif == 0),
      variance = stats::var(exfix_orif),
      variance_to_mean = stats::var(exfix_orif) / mean(exfix_orif),
      .groups = "drop"
    ) %>%
    dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3)))
}

summarise_continuous <- function(data, group_var, vars) {
  data %>%
    tidyr::pivot_longer(
      cols = dplyr::all_of(vars),
      names_to = "variable",
      values_to = "value"
    ) %>%
    dplyr::group_by(.data[[group_var]], variable) %>%
    dplyr::summarise(
      n      = sum(!is.na(value)),
      mean   = mean(value, na.rm = TRUE),
      sd     = sd(value, na.rm = TRUE),
      median = median(value, na.rm = TRUE),
      q1     = as.numeric(stats::quantile(value, 0.25, na.rm = TRUE)),
      q3     = as.numeric(stats::quantile(value, 0.75, na.rm = TRUE)),
      min    = min(value, na.rm = TRUE),
      max    = max(value, na.rm = TRUE),
      .groups = "drop"
    ) %>%
    dplyr::rename(group = .data[[group_var]]) %>%
    dplyr::mutate(dplyr::across(where(is.numeric), ~ round(.x, 3)))
}

summarise_categorical <- function(data, group_var, vars) {
  data %>%
    tidyr::pivot_longer(
      cols = dplyr::all_of(vars),
      names_to = "variable",
      values_to = "level"
    ) %>%
    dplyr::count(.data[[group_var]], variable, level, name = "n") %>%
    dplyr::group_by(.data[[group_var]], variable) %>%
    dplyr::mutate(percent = round(100 * n / sum(n), 1)) %>%
    dplyr::ungroup() %>%
    dplyr::rename(group = .data[[group_var]]) %>%
    dplyr::arrange(variable, group, level)
}



outcome_overall <- summarise_outcome(orif)

outcome_by_gender <- orif %>%
  dplyr::group_by(Gender) %>%
  summarise_outcome()

outcome_by_race <- orif %>%
  dplyr::group_by(Race) %>%
  summarise_outcome()

outcome_by_extremity <- orif %>%
  dplyr::group_by(Extremity) %>%
  summarise_outcome()

write.csv(outcome_overall,
          file.path(out_dir, "10_outcome_overall.csv"),
          row.names = FALSE)
write.csv(outcome_by_gender,
          file.path(out_dir, "10_outcome_by_gender.csv"),
          row.names = FALSE)
write.csv(outcome_by_race,
          file.path(out_dir, "10_outcome_by_race.csv"),
          row.names = FALSE)
write.csv(outcome_by_extremity,
          file.path(out_dir, "10_outcome_by_extremity.csv"),
          row.names = FALSE)



continuous_vars <- c("Age", "ISS", "admission_exfix")

categorical_vars <- c(
  "Insurance", "GCS", "Open", "Extremity", "Smoke", "Drugs", "Alcohol",
  "Cirrhosis", "CHF", "Diabetes"
)

continuous_by_gender <- summarise_continuous(orif, "Gender", continuous_vars)
continuous_by_race   <- summarise_continuous(orif, "Race", continuous_vars)

categorical_by_gender <- summarise_categorical(orif, "Gender", categorical_vars)
categorical_by_race   <- summarise_categorical(orif, "Race", categorical_vars)

write.csv(continuous_by_gender,
          file.path(out_dir, "10_continuous_by_gender.csv"),
          row.names = FALSE)
write.csv(continuous_by_race,
          file.path(out_dir, "10_continuous_by_race.csv"),
          row.names = FALSE)
write.csv(categorical_by_gender,
          file.path(out_dir, "10_categorical_by_gender.csv"),
          row.names = FALSE)
write.csv(categorical_by_race,
          file.path(out_dir, "10_categorical_by_race.csv"),
          row.names = FALSE)




hist_exfix <- ggplot(orif, aes(x = exfix_orif)) +
  geom_histogram(binwidth = 1, boundary = 0, fill = "gray70", color = "black") +
  labs(
    title = "Distribution of Days from Ex-fix to ORIF",
    x = "Ex-fix to ORIF (Days)",
    y = "Patients"
  ) +
  theme_bw()

box_gender <- ggplot(orif, aes(x = Gender, y = exfix_orif, fill = Gender)) +
  geom_boxplot(alpha = 0.75, outlier.shape = NA) +
  geom_jitter(width = 0.15, height = 0, alpha = 0.7, size = 2) +
  labs(
    title = "Days from Ex-fix to ORIF by Gender",
    x = "",
    y = "Ex-fix to ORIF (Days)"
  ) +
  theme_bw() +
  theme(legend.position = "none")

box_race <- ggplot(orif, aes(x = Race, y = exfix_orif, fill = Race)) +
  geom_boxplot(alpha = 0.75, outlier.shape = NA) +
  geom_jitter(width = 0.15, height = 0, alpha = 0.7, size = 2) +
  labs(
    title = "Days from Ex-fix to ORIF by Race",
    x = "",
    y = "Ex-fix to ORIF (Days)"
  ) +
  theme_bw() +
  theme(legend.position = "none")

box_extremity <- ggplot(orif, aes(x = Extremity, y = exfix_orif, fill = Extremity)) +
  geom_boxplot(alpha = 0.75, outlier.shape = NA) +
  geom_jitter(width = 0.15, height = 0, alpha = 0.7, size = 2) +
  labs(
    title = "Days from Ex-fix to ORIF by Extremity",
    x = "",
    y = "Ex-fix to ORIF (Days)"
  ) +
  theme_bw() +
  theme(legend.position = "none")

ggsave(file.path(out_dir, "10_hist_exfix_orif.png"),
       plot = hist_exfix, width = 7, height = 5)
ggsave(file.path(out_dir, "10_box_exfix_orif_by_gender.png"),
       plot = box_gender, width = 6, height = 5)
ggsave(file.path(out_dir, "10_box_exfix_orif_by_race.png"),
       plot = box_race, width = 6, height = 5)
ggsave(file.path(out_dir, "10_box_exfix_orif_by_extremity.png"),
       plot = box_extremity, width = 7, height = 5)


# =============================================================================
# SECTION 5: Plots - covariate distributions
# =============================================================================

continuous_long <- orif %>%
  tidyr::pivot_longer(
    cols = dplyr::all_of(continuous_vars),
    names_to = "variable",
    values_to = "value"
  )

hist_continuous <- ggplot(continuous_long, aes(x = value)) +
  geom_histogram(bins = 20, fill = "gray70", color = "black") +
  facet_wrap(~ variable, scales = "free") +
  labs(
    title = "Continuous Covariate Distributions",
    x = "",
    y = "Patients"
  ) +
  theme_bw()

categorical_long <- orif %>%
  tidyr::pivot_longer(
    cols = dplyr::all_of(categorical_vars),
    names_to = "variable",
    values_to = "level"
  ) %>%
  dplyr::mutate(level = as.factor(level))

bar_categorical <- ggplot(categorical_long, aes(x = level)) +
  geom_bar(fill = "gray70", color = "black") +
  facet_wrap(~ variable, scales = "free_x") +
  labs(
    title = "Categorical Covariate Distributions",
    x = "",
    y = "Patients"
  ) +
  theme_bw() +
  theme(
    axis.text.x = element_text(angle = 35, hjust = 1),
    strip.text = element_text(size = 9)
  )

ggsave(file.path(out_dir, "10_hist_continuous_covariates.png"),
       plot = hist_continuous, width = 8, height = 5)
ggsave(file.path(out_dir, "10_bar_categorical_covariates.png"),
       plot = bar_categorical, width = 11, height = 7)


memo_lines <- c(
  "DESCRIPTIVE DIAGNOSTICS MEMO",
  paste("Generated:", Sys.time()),
  "",
  "DATASET:",
  paste("  N:", nrow(orif)),
  "",
  "OUTCOME: exfix_orif",
  paste("  Mean:", outcome_overall$mean),
  paste("  SD:", outcome_overall$sd),
  paste("  Median:", outcome_overall$median),
  paste("  IQR:", paste0(outcome_overall$q1, " to ", outcome_overall$q3)),
  paste("  Range:", paste0(outcome_overall$min, " to ", outcome_overall$max)),
  paste("  Zeros:", outcome_overall$zeros),
  paste("  Variance-to-mean ratio:", outcome_overall$variance_to_mean),
  "",
  "INTERPRETATION GUIDE:",
  "  Review the histogram and variance-to-mean ratio before choosing a count model.",
  "  A variance-to-mean ratio well above 1 supports checking for overdispersion.",
  "  Review group boxplots to understand crude differences by Gender, Race, and Extremity.",
  "  Review covariate tables to see whether Gender or Race groups differ clinically.",
  "",
  "FILES WRITTEN:",
  "  out/10_outcome_overall.csv",
  "  out/10_outcome_by_gender.csv",
  "  out/10_outcome_by_race.csv",
  "  out/10_outcome_by_extremity.csv",
  "  out/10_continuous_by_gender.csv",
  "  out/10_continuous_by_race.csv",
  "  out/10_categorical_by_gender.csv",
  "  out/10_categorical_by_race.csv",
  "  out/10_hist_exfix_orif.png",
  "  out/10_box_exfix_orif_by_gender.png",
  "  out/10_box_exfix_orif_by_race.png",
  "  out/10_box_exfix_orif_by_extremity.png",
  "  out/10_hist_continuous_covariates.png",
  "  out/10_bar_categorical_covariates.png"
)

writeLines(memo_lines, file.path(out_dir, "10_descriptive_memo.txt"))

cat("\n")
cat(rep("=", 70), "\n", sep = "")
cat("DESCRIPTIVE DIAGNOSTICS SUMMARY\n")
cat(rep("=", 70), "\n", sep = "")
cat("N:", nrow(orif), "\n")
cat("Outcome mean:", outcome_overall$mean, "\n")
cat("Outcome median:", outcome_overall$median, "\n")
cat("Outcome variance-to-mean ratio:", outcome_overall$variance_to_mean, "\n")
cat("Outcome zeros:", outcome_overall$zeros, "\n")
cat("\n--- Outcome by Gender ---\n")
print(outcome_by_gender)
cat("\n--- Outcome by Race ---\n")
print(outcome_by_race)
cat("\n--- Outcome by Extremity ---\n")
print(outcome_by_extremity)
cat(rep("=", 70), "\n", sep = "")

message("\n10_descriptive_diagnostics.R complete - outputs saved to out/")

