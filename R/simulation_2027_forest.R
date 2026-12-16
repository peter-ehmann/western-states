library(dplyr)
library(ggplot2)

simulation_2027_forest <- function(df) {

  plot_df <- df |>
    filter(year == 2027) |>
    mutate(
      group = factor(
        group,
        levels = rev(1:10),
        labels = paste0(rev(1:10), " yr")
      )
    )

  pts <- bind_rows(
    plot_df |> mutate(series = "Expected", value = expected_selected),
    plot_df |> mutate(series = "Observed", value = selected)
  )

  forest_plot <- ggplot(plot_df) +
    geom_errorbar(
      orientation = "y",
      aes(y = group, xmin = expected_selected_lower, xmax = expected_selected_upper),
      height = 0.2,
      color = "grey60"
    ) +
    geom_point(
      data = pts,
      aes(y = group, x = value, shape = series),
      size = 3,
      color = "#1f3b57"
    ) +
    scale_shape_manual(
      name = "Series",
      values = c(Expected = 16, Observed = 23)
    ) +
    scale_x_continuous(limits = c(-1, NA)) +
    labs(
      title = "2027 Lottery: Observed vs. Expected Selections",
      x = "\nNumber of selected entrants",
      y = NULL,
      color = "black",
      size = 12
    ) +
    theme_minimal()

  return(forest_plot)

}
