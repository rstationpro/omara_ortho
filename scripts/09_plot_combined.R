# =============================================================================
# 09_plot_combined.R
#
# Purpose:
#   Combine Gender (panel A) and Race (panel B) into a single
#   publication figure with a shared legend.
#
# Assumes:
#   - plot_Gender object exists in memory (from 07_plot_gender.R)
#   - plot_Race   object exists in memory (from 08_plot_race.R)
#
# Outputs:
#   - out/plot_combined.png
# =============================================================================

if (!exists("plot_Gender")) {
  stop("plot_Gender not found. Run 07_plot_gender.R first.")
}

if (!exists("plot_Race")) {
  stop("plot_Race not found. Run 08_plot_race.R first.")
}

out_dir <- "out"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

plot_combined <- plot_Gender / plot_Race +
  plot_layout(guides = "collect")

ggsave(
  file.path(out_dir, "plot_combined.png"),
  plot   = plot_combined,
  width  = 8,
  height = 8
)

message("09_plot_combined.R complete — saved to out/plot_combined.png")
