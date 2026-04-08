# =============================================================================
# 07_plot_gender.R
#
# Purpose:
#   Figure panel A — model-predicted days from Ex-fix to ORIF by Gender,
#   faceted by Extremity. Overlays raw data as beeswarm.
# Assumes:
#   - `orif` exists (from 01_data.R)
#   - `mod_final` exists (from 03_final_model.R)
#
# Outputs:
#   - out/plot_Gender.png
#   - plot_Gender object in memory (used by 09_plot_combined.R)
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
# 1. Build prediction grid
#    Fix all covariates at reference values; vary Gender x Extremity.
#    ISS and Age are passed as raw means — scale() in the formula
#    will centre them at the training-data mean automatically.
# =============================================================================

newdata_gender <- expand.grid(
  Gender    = c("Female", "Male"),
  Extremity = c("Tibia/Fibula", "Femur", "Ankle"),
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

preds <- predict(mod_final, newdata = newdata_gender,
                 type = "link", se.fit = TRUE)

fit_gender <- newdata_gender %>%
  dplyr::mutate(
    fit_response = mod_final$family$linkinv(preds$fit),
    upr_response = mod_final$family$linkinv(preds$fit + 1.96 * preds$se.fit),
    lwr_response = mod_final$family$linkinv(preds$fit - 1.96 * preds$se.fit)
  )


# =============================================================================
# 2. Plot
# =============================================================================

plot_Gender <-
  fit_gender %>%

  ggplot(aes(x = Gender, y = fit_response)) +

  # raw data points (beeswarm, coloured by Extremity)
  geom_beeswarm(
    data    = orif,
    aes(x = Gender, y = exfix_orif, fill = Extremity),
    pch     = 21, color = "black", size = 3.5, cex = 4, method = "hex"
  ) +

  # model-predicted mean (large white circle)
  geom_point(
    pch         = 21, color = "black", fill = "white",
    size        = 16, alpha = 0.75, stroke = 1,
    position    = position_dodge(width = 0.5),
    show.legend = FALSE
  ) +

  # 95% confidence interval error bars
  geom_errorbar(
    aes(ymin = lwr_response, ymax = upr_response),
    width    = 0.65, linewidth = 0.75,
    position = position_dodge(width = 0.5)
  ) +

  # predicted value label inside the white circle
  geom_text(
    aes(label = sprintf("%.1f", fit_response)),
    position  = position_dodge(width = 0.5),
    hjust     = 0.5, size = 6, fontface = "bold"
  ) +

  scale_y_continuous(limits = c(0, 25)) +
  scale_x_discrete(labels  = c("Female", "Male")) +

  labs(title = "a)", x = "", y = "Ex-fix to ORIF (Days)") +

  facet_grid(~ Extremity) +

  theme_bw() +
  theme(
    legend.position  = "none",
    panel.grid.major = element_blank(),
    panel.grid.minor = element_blank(),
    plot.title       = element_text(size = 20),
    axis.text.x      = element_text(size = 15),
    axis.text.y      = element_text(size = 15),
    axis.title       = element_text(size = 15),
    axis.title.x     = element_text(margin = margin(t = 32)),
    axis.title.y     = element_text(margin = margin(r = 10)),
    strip.background = element_blank(),
    strip.text       = element_text(size = 20)
  )


# =============================================================================
# 3. Save
# =============================================================================

ggsave(file.path(out_dir, "plot_Gender.png"),
       plot = plot_Gender, width = 8, height = 5)

message("07_plot_gender.R complete — saved to out/plot_Gender.png")
