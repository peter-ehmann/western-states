# Western States 100 Lottery Simulation

Simulation to estimate the probability of having an entry ticket selected in the
Western States 100 lottery. The race allows 256 of the 369 runners to enter via a lottery system. I analyzed the lottery system from 2015-2027 and projected the number of applications and tickets for 2028-2032.

## Code structure

- `_targets.R` — defines data pipeline.
- `R/` — pure helper functions, sourced automatically by the pipeline:
  - `ticket_count.R` — reshapes the application/result CSVs into per-year,
    per-group application and ticket counts.
  - `simulate_lottery.R` — Monte Carlo simulation (default 10,000 runs) of the
    ticket-drawing process; appends probability, expected selections, and 95% CIs.
  - `entrants_2027_table.R` / `entrants_2027_sankey.R` — 2027 entrants table and sankey plot.
  - `simulation_2027_table.R` / `simulation_2027_forest.R` — 2027 simulation results table and forest plot.
- `index.qmd` — Quarto report; only reads pre-computed targets via `tar_read()`.
- `data/` — source CSVs (`lottery-applications.csv`, `lottery-results.csv`), 2015–2027.
- `docs/` — rendered static HTML output. **Gitignored**; deployed via
  `gh-pages` and Posit Connect Cloud.
- `renv/`, `renv.lock` — pinned package environment.
- `_targets/` — auto-generated pipeline cache (do not edit).

## Build

```sh
Rscript -e "targets::tar_make()"
```

This renders `index.qmd` into `docs/`. The site is published through the
`gh-pages` branch and Posit Connect Cloud.

## Links

  - Github: https://peter-ehmann.github.io/western-states/
  - Posit Connect: https://peter-ehmann-western-states.share.connect.posit.cloud/

## Improvements

**To do:**

  - change hard coding in Sankey plot axis text

**Nice to have:**

  - Perform analysis on `n_sim` to find the minimum number of simulations to stabilize results
  - Remove all dependancies on year-specific data (2027) to make the code more generalizable
