# R/simulate_lottery.R
#
# Model (per index.qmd): each runner holds `tickets` tickets; 256 runners are
# selected; tickets are drawn one at a time without replacement; once a ticket
# is drawn, every other ticket from that runner is removed from the pool;
# this repeats until 256 winners are selected.
#
# Output: the input data frame with six appended columns, one row per
# (year, group) combination:
#   * probability                   — probability that a runner in the group is
#                                     selected (0-1 proportion)
#   * probability_lower/upper       — 2.5% and 97.5% cutoffs of the per-simulation
#                                     probabilities (95% of the simulations fall
#                                     between these)
#   * expected_selected             — expected number of runners from the group
#                                     selected (applications * probability)
#   * expected_selected_lower/upper — 95% confidence interval for
#                                     expected_selected

library(dplyr)

# Internal: run the simulation for a single-year data frame.
.simulate_year <- function(df, n_sim, seed, n_selected) {

  # --- validate inputs ------------------------------------------------------
  required <- c("tickets", "applications")
  missing <- setdiff(required, names(df))
  if (length(missing) > 0) {
    stop("lottery_df is missing required column(s): ",
         paste(missing, collapse = ", "))
  }
  if (n_sim < 1) stop("n_sim must be >= 1")
  if (n_selected < 1) stop("n_selected must be >= 1")
  if (n_selected > sum(df$applications)) {
    stop("n_selected (", n_selected, ") exceeds total applications (",
         sum(df$applications), ")")
  }

  applications <- df$applications
  tickets_per_group <- df$tickets
  n_groups <- nrow(df)

  # per-person ticket counts (length = total runners)
  k <- rep(tickets_per_group, applications)
  # per-person group index (length = total runners)
  person_group <- rep(seq_len(n_groups), applications)
  n_people <- length(k)

  # --- simulate --------------------------------------------------------------
  set.seed(seed)

  # per-simulation winners per group (rows = simulations)
  sim_winners <- matrix(0, nrow = n_sim, ncol = n_groups)

  for (i in seq_len(n_sim)) {
    u <- runif(n_people)
    # min of k uniform keys, per runner (exact equivalence of the draw process)
    min_key <- 1 - u^(1 / k)
    # winners = runners with the n_selected smallest min keys
    winners <- order(min_key)[seq_len(n_selected)]
    sim_winners[i, ] <- tabulate(person_group[winners], nbins = n_groups)
  }

  # --- aggregate -------------------------------------------------------------
  mean_selected <- colMeans(sim_winners)
  probability <- mean_selected / applications

  # per-simulation probability per group (winners in group / applications)
  prob_per_sim <- sweep(sim_winners, 2, applications, FUN = "/")
  # 95% range of simulation results: 2.5% and 97.5% cutoffs of the ordered
  # per-simulation probabilities, placed in the gaps between the ordered
  # values so exactly 95% of the simulations fall between them (falls back
  # to the ordered value itself when the cutoff position is inside a plateau)
  prob_range <- apply(prob_per_sim, 2, function(p) {
    s <- sort(p)
    n <- length(s)
    k_lo <- floor(0.025 * n)
    k_hi <- floor(0.975 * n)
    lower <- if (k_lo > 1 && s[k_lo - 1] < s[k_lo]) (s[k_lo - 1] + s[k_lo]) / 2 else s[k_lo]
    upper <- if (k_hi < n && s[k_hi] < s[k_hi + 1]) (s[k_hi] + s[k_hi + 1]) / 2 else s[k_hi]
    c(lower = lower, upper = upper)
  })
  probability_lower <- prob_range["lower", ]
  probability_upper <- prob_range["upper", ]

  # 95% confidence interval for expected_selected: mean +/- 1.96 * standard error
  expected_selected_lower <- probability_lower * applications
  expected_selected_upper <- probability_upper * applications

  # --- append columns --------------------------------------------------------
  df |>
    mutate(
      probability = probability,
      probability_lower = probability_lower,
      probability_upper = probability_upper,
      expected_selected = mean_selected,
      expected_selected_lower = expected_selected_lower,
      expected_selected_upper = expected_selected_upper
    )
    
}

# Run the simulation for every unique value of `year` in `lottery_history_df`.
# If `year` is absent, the whole data frame is treated as a single year
# (backwards compatibility with single-year inputs).
simulate_lottery <- function(lottery_history_df, n_sim = 10000, seed = 42, n_selected = 256) {

  if (!is.data.frame(lottery_history_df)) {
    stop("lottery_history_df must be a data frame")
  }

  years <- if ("year" %in% names(lottery_history_df)) {
    sort(unique(lottery_history_df$year))
  } else {
    list(NULL)
  }

  result <- lapply(years, function(yr) {
    df <- if (is.null(yr)) {
      lottery_history_df
    } else {
      filter(lottery_history_df, year == yr)
    }
    tryCatch(
      .simulate_year(df, n_sim, seed, n_selected),
      error = function(e) {
        label <- if (is.null(yr)) "all rows" else paste0("year ", yr)
        stop(sprintf("Simulation failed for %s: %s", label, conditionMessage(e)),
             call. = FALSE)
      }
    )
  })

  return(bind_rows(result))

} 