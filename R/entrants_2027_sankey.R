library(dplyr)
library(ggalluvial)
library(ggplot2)
library(RColorBrewer)
library(tidyr)

entrants_2027_sankey <- function(df) {
  
  ########### >>> FOR DEBUGGING ONLY <<< ############

  if (FALSE) {

    df <- tar_read(lottery_history_df_)

  }

  ############ >>> FOR DEBUGGING ONLY <<< ############

  df_prop <- df |>
    filter(year == 2027) |>
    select(group, applications, ticket_count) |>
    mutate(
      pct_applications = applications / sum(applications),
      pct_tickets = ticket_count / sum(ticket_count)
    ) |>
    pivot_longer(cols = c(pct_applications, pct_tickets),
                 names_to = "metric", values_to = "prop") |>
    mutate(
      raw_label = ifelse(metric == "pct_applications", applications, ticket_count),
      metric = recode(metric, pct_applications = "Applications (n = 11,618)", pct_tickets = "Total Tickets (n = 118,618)")
    ) |>
    mutate(group = factor(group, levels = 1:10))

  sankey_plot <-
    ggplot(df_prop, aes(x = metric, stratum = group, alluvium = group, y = prop, fill = group)) +
    geom_alluvium(width = 1/2, alpha = 0.75) +
    geom_stratum(width = 1/2, color = "white") +
    geom_text(
      stat = "stratum",
      aes(label = paste0(group, " (", scales::percent(prop, accuracy = 1), ", ", raw_label, ")")),
      size = 3.0,
      check_overlap = TRUE
    ) +
    scale_y_continuous(labels = scales::percent) +
    scale_fill_manual(values = colorRampPalette(brewer.pal(8, "Set2"))(10)) + 
    labs(title = "Percent of Applications (left) vs. Lottery Tickets (right)", x = NULL, y = "Share of Total") +
    theme_minimal() +
    theme(legend.position = "none")

  return(sankey_plot)

}