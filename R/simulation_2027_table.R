library(dplyr)
library(gt)

simulation_2027_table <- function(df) {

  table <- df |>
    filter(year == 2027) |>
    mutate(percent = probability*100) |>
    mutate(ci = paste0("[", round(expected_selected_lower, 0), ", ", round(expected_selected_upper, 0), "]")) |>
    mutate(expectation = paste0(round(expected_selected, 0), " ", ci)) |>
    select(
      group,
      applications,
      percent,
      expectation,
      selected
    ) |>
    gt() |>
    tab_header(
      title = md("**2027 Lottery Simulation**")
    ) |>
    cols_label(
      group = "Lotteries Entered",
      applications = "Applications",
      percent = "Probability of Selection (%)",
      expectation = "Expected Selections [95% CI]",
      selected = "Selected Entrants",
    ) |>
    fmt_number(decimals = 0, columns = c(applications, selected)) |>
    fmt_number(decimals = 1, columns = percent) |>
    cols_align(align = "right") |>
    tab_options(quarto.disable_processing = TRUE)
  
  return(table)

}