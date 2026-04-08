# =============================================================================
# 01_data.R
# Purpose : Load the raw Excel data, clean and recode all variables, and
#           produce the analysis-ready data frame `orif`.
#           Also writes excluded.csv so we have a record of dropped patients.
# Depends : 00_setup.R must be sourced first (for tidyverse, readxl)
# Output  : orif          -- analysis-ready data frame (in memory)
#           orif_original -- unmodified raw data frame (in memory)
#           out/excluded.csv
# =============================================================================


# -----------------------------------------------------------------------------
# 1. Read raw data
# -----------------------------------------------------------------------------

orif <- read_excel("data/Ex-fix to ORIF 4.23.25.xlsx", sheet = "Sheet1")

# The sheet has some trailing blank rows at the bottom — remove them
first_blank_row <- which(apply(orif, 1, function(x) all(is.na(x) | x == "")))[1]
orif <- orif[1:(first_blank_row - 1), ]
rm(first_blank_row)

# Keep an unmodified copy so we can identify excluded patients later
orif_original <- orif


# -----------------------------------------------------------------------------
# 2. Rename outcome columns to clean names
# -----------------------------------------------------------------------------

orif <- orif %>%
  rename(
    admission_exfix = `Days from admission to Ex-fix`,
    exfix_orif      = `Days of ORIF to Ex-fix`
  )


# -----------------------------------------------------------------------------
# 3. Early filters (applied before recoding)
#    - Remove patients who died (outcome not applicable)
#    - Remove extreme outliers in days to ORIF (>= 60 days)
# -----------------------------------------------------------------------------

orif <- orif %>%
  filter(
    exfix_orif < 60,
    `Discharge Status` == "Alive"
  )


# -----------------------------------------------------------------------------
# 4. Recode and create analysis variables
# -----------------------------------------------------------------------------

orif <- orif %>%
  mutate(

    # --- numeric variables ---------------------------------------------------
    Age = as.numeric(Age),
    ISS = as.numeric(ISS),

    # --- Race ----------------------------------------------------------------
    # Collapse sparse "Asian" category into "Other Race"
    Race = case_when(
      Race == "Asian" ~ "Other Race",
      TRUE            ~ Race
    ),
    Race = factor(
      Race,
      levels = c("Black or African American", "White", "Other Race")
    ),

    # --- Extremity -----------------------------------------------------------
    # Map free-text extremity descriptions to four clean categories
    Extremity = case_when(
      str_detect(`Ex-fixe'd Extremity (Catgories)`, regex("ankle",  ignore_case = TRUE)) ~ "Ankle",
      str_detect(`Ex-fixe'd Extremity (Catgories)`, regex("pilon",  ignore_case = TRUE)) ~ "Ankle",
      str_detect(`Ex-fixe'd Extremity (Catgories)`, regex("femur",  ignore_case = TRUE)) ~ "Femur",
      str_detect(`Ex-fixe'd Extremity (Catgories)`, regex("tibia",  ignore_case = TRUE)) ~ "Tibia/Fibula",
      str_detect(`Ex-fixe'd Extremity (Catgories)`, regex("fibula", ignore_case = TRUE)) ~ "Tibia/Fibula",
      TRUE                                                                                ~ "Other"
    ),
    Extremity = factor(Extremity, levels = c("Tibia/Fibula", "Femur", "Ankle", "Other")),

    # --- Insurance -----------------------------------------------------------
    Insurance = case_when(
      `Primary Payor` %in% c("Blue Cross Blue Shield", "HMO",
                             "PPO", "Other Commercial") ~ "Commercial",
      `Primary Payor` %in% c("Medicaid", "Medicare",
                             "Other Government")        ~ "Government",
      `Primary Payor` %in% c("Self Pay", "Workers Compensation",
                             "Automobile", "Military (Tricare)") ~ "Other",
      TRUE ~ NA_character_
    ),
    Insurance = factor(Insurance, levels = c("Government", "Commercial", "Other")),

    # --- GCS -----------------------------------------------------------------
    GCS = case_when(
      str_detect(`GCS on Admission`, regex("15", ignore_case = TRUE)) ~ "15",
      TRUE                                                            ~ "<15"
    ),

    # --- Binary yes/no variables ---------------------------------------------
    Open = case_when(
      `Open (Y/N)` == "Y" ~ "Yes",
      `Open (Y/N)` == "N" ~ "No",
      TRUE                ~ NA_character_
    ),

    Smoke = case_when(
      `Smoker (Y/N)` == "Y" ~ "Yes",
      `Smoker (Y/N)` == "N" ~ "No",
      TRUE                  ~ NA_character_
    ),

    Drugs = case_when(
      `Drug use (Y/N)` == "Y" ~ "Yes",
      `Drug use (Y/N)` == "N" ~ "No",
      TRUE                    ~ NA_character_
    ),

    # Alcohol: Y, Social, and S are all treated as "Yes"
    Alcohol = case_when(
      `Alcohol use (Y/N/Social)` %in% c("Y", "Social", "S") ~ "Yes",
      `Alcohol use (Y/N/Social)` %in% c("N", "n")           ~ "No",
      TRUE                                                  ~ NA_character_
    ),

    COPD = case_when(
      `COPD (Y/N)` == "Y" ~ "Yes",
      `COPD (Y/N)` == "N" ~ "No",
      TRUE                ~ NA_character_
    ),

    Renal = case_when(
      `Renail failure (Y/N)` == "Y" ~ "Yes",
      `Renail failure (Y/N)` == "N" ~ "No",
      TRUE                          ~ NA_character_
    ),

    Cirrhosis = case_when(
      `Cirrhosis (Y/N)` == "Y" ~ "Yes",
      `Cirrhosis (Y/N)` == "N" ~ "No",
      TRUE                     ~ NA_character_
    ),

    CHF = case_when(
      `CHF (Y/N)` == "Y" ~ "Yes",
      `CHF (Y/N)` == "N" ~ "No",
      TRUE               ~ NA_character_
    ),

    Diabetes = case_when(
      `DM(Y/N)` == "Y" ~ "Yes",
      `DM(Y/N)` == "N" ~ "No",
      TRUE             ~ NA_character_
    ),

    PAD = case_when(
      `PAD(Y/N0` == "Y" ~ "Yes",
      `PAD(Y/N0` == "N" ~ "No",
      TRUE              ~ NA_character_
    ),

    # --- Discharge status ----------------------------------------------------
    `Discharge Status` = factor(`Discharge Status`, c("Deceased", "Alive"))

  )


# -----------------------------------------------------------------------------
# 5. Select only the columns needed for analysis
# -----------------------------------------------------------------------------

orif <- orif %>%
  dplyr::select(
    `Patient Name`,
    # primary predictors
    Gender, Race, Insurance,
    # procedure characteristics
    ISS, GCS, Open, Extremity,
    # patient characteristics
    Age, Smoke, Drugs, Alcohol, COPD, Renal,
    Cirrhosis, CHF, Diabetes, PAD,
    # outcomes
    admission_exfix, exfix_orif,
    # additional
    `Discharge Status`
  )


# -----------------------------------------------------------------------------
# 6. Final exclusion filters
#    - Drop rows with any remaining NAs
#    - Drop sparse or problematic categories that would cause model issues
# -----------------------------------------------------------------------------

orif <- orif %>%
  filter(
    if_all(everything(), ~ !is.na(.)),
    Extremity  != "Other",       # too few cases for reliable inference
    Race       != "Other Race",  # too few cases for reliable inference
    Insurance  != "Other",       # too few cases for reliable inference
    Renal      != "Yes"          # near-zero cell counts cause model instability
  ) %>%
  mutate(
    Race = droplevels(Race),
    Extremity = droplevels(Extremity),
    Insurance = droplevels(Insurance),
    `Discharge Status` = droplevels(`Discharge Status`)
  )


# -----------------------------------------------------------------------------
# 7. Write excluded patients to file (audit trail)
# -----------------------------------------------------------------------------

excluded <- orif_original %>%
  anti_join(orif, by = "Patient Name")

write.csv(excluded, "out/excluded.csv", row.names = FALSE)

message("01_data.R complete — ", nrow(orif), " patients in analysis sample.")


# -----------------------------------------------------------------------------
# 8. Verification checks
#    Run these interactively to confirm the dataset looks right before modeling.
# -----------------------------------------------------------------------------

cat("\n--- Dataset structure ---\n")
str(orif)

cat("\n--- Summary ---\n")
print(summary(orif))

cat("\n--- Outcome: exfix_orif (days from Ex-fix to ORIF) ---\n")
cat("Range  :", range(orif$exfix_orif), "\n")
cat("Mean   :", round(mean(orif$exfix_orif), 2), "\n")
cat("Median :", median(orif$exfix_orif), "\n")
cat("SD     :", round(sd(orif$exfix_orif), 2), "\n")
cat("Zeros  :", sum(orif$exfix_orif == 0), "\n")

cat("\n--- Outcome: admission_exfix ---\n")
cat("Range  :", range(orif$admission_exfix), "\n")
cat("Mean   :", round(mean(orif$admission_exfix), 2), "\n")

cat("\n--- Primary predictors ---\n")
cat("Gender:\n");    print(table(orif$Gender))
cat("Race:\n");      print(table(orif$Race))
cat("Extremity:\n"); print(table(orif$Extremity))

cat("\n--- Reference levels (first level = reference in model) ---\n")
cat("Gender   ref:", levels(factor(orif$Gender))[1], "\n")
cat("Race     ref:", levels(orif$Race)[1], "\n")
cat("Extremity ref:", levels(orif$Extremity)[1], "\n")

cat("\n--- Comorbidities (check for near-zero cells) ---\n")
for (v in c("Smoke","Drugs","Alcohol","Cirrhosis","CHF","Diabetes")) {
  cat(v, ":\n"); print(table(orif[[v]])); cat("\n")
}

cat("\n--- Missingness check (should be 0 after filtering) ---\n")
print(colSums(is.na(orif)))