# Project Overview
<1–2 sentences describing what this analysis/report produces and its primary output format (e.g., HTML website, PDF report).>

## Core Commands
- **Run full pipeline:** `Rscript -e "targets::tar_make()"`
- **Check outdated targets:** `Rscript -e "targets::tar_outdated()"`
- **Render single Quarto doc (fast iteration):** `quarto render <path/to/file.qmd>`
- **Render full Quarto project:** `quarto render`

## Directory Structure
- `_targets.R` — Pipeline definition; orchestrates data processing, modeling, and Quarto rendering (`tar_quarto()`).
- `_targets/` — Auto-generated cache. **NEVER** edit or read directly via shell; inspect via `targets::tar_read()`.
- `R/` — Pure helper functions sourced automatically by `tar_source()`. No top-level side effects or script execution.
- `qmd/` (or root `.qmd` files) — Quarto documents. Should only load pre-computed targets via `targets::tar_read()` / `targets::tar_load()`, not run heavy computation.
- `data/raw/` — Read-only source data. **NEVER** modify or overwrite.
- `renv/` & `renv.lock` — Package dependency lockfiles.

## Workflow & Conventions
- **Pipeline-first:** Put all data cleaning, modeling, and figure generation inside `R/` functions wired into `_targets.R`. Keep `.qmd` code chunks lightweight (formatting, tables, and plotting pre-computed targets).
- **Quarto + Targets integration:** If `_targets.R` uses `tarchetypes::tar_quarto()`, run `targets::tar_make()` to rebuild changed reports rather than calling `quarto render` manually.
- **Package management (`renv`):** Do not install packages with `install.packages()`. Use `renv::install("<pkg>")` and update `renv.lock` with `renv::snapshot()` only when requested.
- **Paths:** Always use `here::here()` or project-relative paths. **NEVER** use `setwd()`.
- **Code style:** Use the native pipe (`|>`) and `tidyverse` idioms. Keep lines under 80–100 characters.

## R {targets} Pipeline Rules

### Architecture & Style
- Keep `_targets.R` declarative and clean. Put all data processing, modeling, and plotting logic inside standalone functions in `R/`.
- Load functions using `tar_source()` rather than individual `source()` calls.
- Prefer `format = "qs"` (or `"parquet"` for data frames) in `tar_option_set()` over default RDS for faster serialization.
- Use `tarchetypes` helpers (`tar_map()`, `tar_quarto()`, `tar_files()`) instead of manual loops or complex dynamic branching when targets are known statically.

### Execution & Inspection (CLI)
- Always validate pipeline syntax and DAG dependencies before running: `Rscript -e "targets::tar_manifest()"` and `Rscript -e "targets::tar_outdated()"`.
- Run pipelines via `Rscript -e "targets::tar_make()"` (or pass `names = ...` to run only specific targets).
- **NEVER** run `tar_destroy()` or `tar_invalidate()` without asking first.
- To inspect a built object or debug a failure, use `Rscript -e "targets::tar_read(target_name)"` or `targets::tar_meta(fields = error, complete_only = TRUE)`.
