# Created by use_targets().
# Follow the comments below to fill in this target script.
# Then follow the manual to check and run the pipeline:
#   https://books.ropensci.org/targets/walkthrough.html#inspect-the-pipeline

# Load packages required to define the pipeline
library(dplyr)
library(targets)
library(tarchetypes)

# Set target options
tar_option_set(format = "qs")

# source helper functions in R/
tar_source()

# targets pipeline
list(
  tar_target(
    name = lottery_applications_,
    command = "data/lottery-applications.csv",
    format = "file"
  ),
  tar_target(
    name = lottery_results_,
    command = "data/lottery-results.csv",
    format = "file"
  ),
  tar_target(
    name = lottery_history_df_,
    command = ticket_count(lottery_applications_, lottery_results_)
  ),
  tar_target(
    name = entrants_2027_table_,
    command = entrants_2027_table(lottery_history_df_)
  ),
  tar_target(
    name = entrants_2027_sankey_,
    command = entrants_2027_sankey(lottery_history_df_)
  ),
  tar_target(
    name = simulation_df_,
    command = simulate_lottery(lottery_history_df_)
  ),
  tar_target(
    name = simulation_2027_table_,
    command = simulation_2027_table(simulation_df_)
  ),
  tar_target(
    name = simulation_2027_forest_,
    command = simulation_2027_forest(simulation_df_)
  ),
  tar_quarto(
    name = quarto_report_,
    path = "index.qmd"
  )
)
