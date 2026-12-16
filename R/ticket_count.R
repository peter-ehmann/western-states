library(dplyr)
library(tidyr)

ticket_count <- function(applications, results) {

  ########### >>> FOR DEBUGGING ONLY <<< ############

  if (FALSE) {

    applications <- tar_read(lottery_applications_)
    results <- tar_read(lottery_results_)

  }

  ############ >>> FOR DEBUGGING ONLY <<< ############

  df <- bind_rows( 
    read.csv(applications, stringsAsFactors = FALSE) |> mutate(type = "applications"),
    read.csv(results,      stringsAsFactors = FALSE) |> mutate(type = "selected")
    ) |>
    pivot_longer(
      cols = 2:11,
      names_to = "group",
      values_to = "count"
    ) |>
    pivot_wider(
      names_from = type,
      values_from = count
    ) |>
    mutate(
      year = as.integer(year),
      applications = as.integer(applications),
      selected = as.integer(selected),
      tickets = as.integer(2^(as.integer(gsub("[^0-9]", "", group))-1)),
      ticket_count = applications*tickets
    ) |>
    filter(!is.na(applications)) |>
    mutate(
      group = as.integer(gsub("yr\\.", "", group))
    )
  
  return(df)
  
}
