library(dplyr)
library(gt)

entrants_2027_table <- function(df) {

  table <- df |>
    filter(year == 2027) |>
    select(group, tickets, applications, ticket_count) |>
    gt() |>
    tab_header(
      title = md("**December 2026 Lottery for June 2027 Race**"),
      subtitle = "Number of applicants and tickets"
    ) |>
    grand_summary_rows(
      columns = c(applications, ticket_count),
      fns = list(Total = ~ sum(., na.rm = TRUE)),
      fmt = ~fmt_number(., decimals = 0, use_seps = TRUE)
    ) |>
    cols_label(
      group = "Lotteries Entered",
      tickets = "Tickets per Runnner",
      applications = "Number of Runners",
      ticket_count = "Total Number of Tickets"
    ) |>
    fmt_number(decimals = 0) |>
    cols_align(align = "right") |>
    tab_options(quarto.disable_processing = TRUE) |>
    tab_source_note(source_note = "Source: https://www.wser.org/lottery2027.html")
  
  return(table)

}