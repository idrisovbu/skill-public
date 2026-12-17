---
name: bulat-r
description: Bulat's personal R coding style - script header block, numbered `##---` sections, `rm(list = ls())`, one `pacman::p_load()` call plus `conflicted` preferences, tidyverse with `%>%` pipes, `dplyr::` prefixes on clashing verbs, `data.table`/`arrow` for big files, `df_`/`fp_`/`dir_` names, `file.path()` paths, date-stamped output folders, `cat()` row-count logging, ggplot2 with a shared theme and `save_plot()`, openxlsx tables. Use this skill whenever Bulat asks for R code in any form - writing a script, a snippet, a dplyr pipeline, a model (lm/glm, clustered SEs), a ggplot figure, a table, reviewing or fixing their R, or translating SQL/Python into R - even if they just say "in R", "dplyr version", "write me an R script" or paste R code.
---

# Bulat R style

This is how Bulat writes R. It is taken from their own research scripts (claims data, cost models, figures and tables). Write new R code so it looks like they wrote it: same layout, same packages, same names. They should be able to open your script next to their old ones and see no change in style.

Read `references/examples.md` for copy-ready blocks (setup, helpers, a model, a figure, an Excel table). For a full new script, start from `assets/script_template.R`.

## What to leave out

- Cluster-only set-up (shared-drive path blocks, job-array code, internal packages, `.libPaths()` changes), unless asked. Scripts should run on a laptop.
- Real data, credentials and confidential file names. Data stays in a local `data/` folder, never in a repo.
- **Packages the script doesn't use.** Keep the one-call `p_load()` habit, with only what is needed.

## The rules

### 1. Header block, then numbered sections
Every script opens with a title block, then `rm(list = ls())`. Sections are numbered and framed by dash lines. Sub-steps use `0.1`, `1.1` and so on.

```r
##----------------------------------------------------------------
##' Title: A_prep_costs.R
##'
##' Purpose: Builds the mean visit cost per state x cause from the raw
##'          visits file. Run before B_model_costs.R.
##'
##' Outputs:
##'   01.costs_clean.csv   (one row per visit, after filters)
##----------------------------------------------------------------
rm(list = ls())

##----------------------------------------------------------------
## 0. Setup
##----------------------------------------------------------------
```

For longer analysis scripts, Bulat also uses `##===...===` rules for top-level sections and lists "v2 changes" or "NOT included / TODO" in the header. Use that when a script replaces an older one.

### 2. Packages: one `pacman::p_load()`, then `conflicted`
```r
if (!requireNamespace("pacman", quietly = TRUE)) install.packages("pacman")
pacman::p_load(data.table, tidyverse, arrow, glue, scales, conflicted)
suppressMessages({
  conflicted::conflicts_prefer(dplyr::filter, .quiet = TRUE)
  conflicted::conflicts_prefer(dplyr::lag,    .quiet = TRUE)
  conflicted::conflicts_prefer(dplyr::summarise, .quiet = TRUE)
})
```
- Their usual set: `data.table`, `dplyr`, `tidyr`, `readr` (or `tidyverse`), `arrow`, `scales`, `ggplot2`, `glue`, `broom`, `stringr`, `purrr`, `openxlsx`, `patchwork`, `ggsci`, `ggpubr`.
- Models add `sandwich`, `lmtest`, `broom` (and `clubSandwich` for small-sample cluster SEs).
- Use `library()` only for a package loaded on its own after `p_load()` (for example `library(patchwork)`).

### 3. Tidyverse with `%>%`
- Pipe is **`%>%`**, never `|>` (one pipe style throughout). Assignment is **`<-`**; `=` only for arguments.
- Main verbs: `filter`, `mutate`, `select`, `group_by`, `summarise(..., .groups = "drop")`, `arrange`, `case_when`, `left_join`, `distinct`, `pivot_longer` / `pivot_wider`, `across(all_of(cols), ...)`.
- **Prefix `dplyr::`** on verbs that clash with other packages (`dplyr::filter`, `dplyr::lag`, `dplyr::select`, `dplyr::summarise`), especially inside functions and in scripts that also load `data.table` or `stats`.
- Always `na.rm = TRUE` in `sum`, `mean`, `max`, `weighted.mean` inside summaries.
- One step per line in a pipe; a short end-of-line comment for any filter whose reason isn't obvious:
  ```r
  df_costs <- df_raw %>%
    dplyr::filter(care_type == "outpatient") %>%  # inpatient stays are modelled separately
    dplyr::filter(!is.na(cost)) %>%
    mutate(pct_of_max = 100 * cost / max(cost, na.rm = TRUE))
  ```

### 4. `data.table` and `arrow` for big files
- Big CSVs: `fread()` / `fwrite()`. Parquet: `arrow::open_dataset(dir) %>% filter(...) %>% select(...) %>% collect()`, or `read_parquet()` / `write_parquet()`.
- After `collect()`, Bulat often goes `as.data.table()` and uses `setnames()` and `dt[, `:=`(...)]` for adding columns in place. Fine for heavy steps; use dplyr for the readable analysis steps.
- Small outputs: `readr::write_csv()`.

### 5. Names
- `snake_case` everywhere, for objects and functions.
- Prefixes say what the object is:
  | Prefix | Meaning | Example |
  |---|---|---|
  | `df_` | data frame | `df_costs`, `df_params` |
  | `dt` | data.table | `dt` |
  | `fp_` | file path | `fp_input`, `fp_parameters` |
  | `dir_` | folder | `dir_output` |
  | `list_` | list | `list_df`, `list_files` |
  | `model_` | fitted model | `model_logit` |
  | `plot_` / `f1_`… | figure | `f1b_asthma` |
- Settings near the top in `UPPER_CASE`: `YEAR_WINDOW <- c(2013, 2022)`, `LOGIT_EPS <- 1e-4`, `CAUSES <- c("asthma", "diabetes")`.
- Output files are prefixed by step and number: `01.Summary_Statistics_by_cause.csv`, `F1_costs_by_state.png`.

### 6. Paths and output folders
- Build every path with `file.path()`; use `paste0()` only for file-name pieces.
- Output goes in a **date-stamped folder**, created if missing:
  ```r
  date_folder <- format(Sys.time(), "%Y%m%d")
  dir_output  <- file.path(dir_project, "outputs", date_folder)
  ensure_dir_exists(dir_output)
  ```
- Inputs from an earlier run are pinned by date: `input_date <- "20260115"`, with a comment saying which script made them.

### 7. Helpers in their own section
Put small functions in `## 0.1 Functions` (or `## 1) Functions / Helpers`), before the data is read. Standard ones:
- `ensure_dir_exists(d)`
- `save_plot(ggplot_obj, ggplot_name, output_path, width = 14, height = 10, dpi = 500)`
- `slugify(x)` for safe file names
- `sig_stars(p)` for `***`, `**`, `*`, `†`

Give each function a one-line comment saying what it does. For a function with several arguments, use the `#' @arg description` lines Bulat uses.

### 8. Log as you go, and stop on bad input
- After every read, filter and join, print the row count:
  ```r
  cat("Loaded ", nrow(df_costs), " rows\n", sep = "")
  message("Reading: ", fp_input)
  ```
  Use `sprintf()` for formatted numbers. Print the input and output paths at the start.
- Check inputs and fail loudly with `stop()`:
  ```r
  if (!file.exists(fp_input)) stop("Input not found: ", fp_input)
  for (col in c("cost", "state")) if (!(col %in% names(df_costs))) stop(sprintf("Column '%s' not found.", col))
  ```
- Time slow steps with `start <- Sys.time()` and `cat("Done in", round(difftime(Sys.time(), start, units = "mins"), 1), "min\n")`.
- Keep an `if (interactive()) { ... }` block when a script can run both by hand and as a batch job.

### 9. Models
- `lm()` / `glm()` with formula syntax. Tidy results with `broom::tidy()`.
- Clustered SEs: `sandwich::vcovCL(model, cluster = df$cluster_id, type = "HC1")` + `lmtest::coeftest(model, vcov. = vc)`, then a data frame with `estimate`, `std.error`, `p.value`, `ci_lo`, `ci_hi` (±1.96 × SE).
- Keep a "model registry" (a list or tibble of formulas) and loop over it, rather than copying model code.
- Write coefficients to CSV with an `is_primary` flag when there's a main model and sensitivity models.

### 10. Figures
- `ggplot2`, with `theme_minimal(base_size = 12)` or `theme_classic()`, plus one shared `theme_settings <- theme(...)` object reused by every plot (legend on top, horizontal, in a box).
- Named colour vectors at the top (`cause_colors <- c("asthma" = "#3188BD", ...)`) with `scale_fill_manual(values = ...)`. `ggsci::scale_fill_jama()` for quick journal colours.
- Axis labels with `scales::dollar`, `scales::comma`, `scales::percent`.
- `labs(x = , y = , fill = , title = )` spelled out; combine panels with `patchwork`.
- Save with the `save_plot()` helper (PNG, 500 dpi, 14 × 10 in by default).

### 11. Tables
- Excel output with `openxlsx`: `createWorkbook()`, `addWorksheet()`, `writeData()`, `createStyle()` + `addStyle()` for a bold header, `setColWidths(..., widths = "auto")`, `saveWorkbook(..., overwrite = TRUE)`.
- `flextable` for Word tables. CSV via `write_csv()` for anything another script reads.

### 12. Comments
- Comments explain **why**, in plain English, at the top of a block or the end of a line.
- Keep commented-out alternatives that the reader may switch on, with a note (`# c(2010, 2019) -> diagnostic window`).
- Don't leave stray debug prints or dead code blocks.

## Before you hand over R code
- [ ] Header block with Title, Purpose (and Outputs for scripts); `rm(list = ls())`.
- [ ] Numbered `##---` sections; helpers in their own section.
- [ ] One `pacman::p_load()` with only the packages used; `conflicted` preferences.
- [ ] `%>%` and `<-`; `dplyr::` on clashing verbs; `na.rm = TRUE` in summaries; `.groups = "drop"`.
- [ ] `df_` / `fp_` / `dir_` names; `file.path()`; dated output folder.
- [ ] Row counts printed after reads, filters and joins; `stop()` on missing files or columns.
- [ ] No cluster-only set-up (shared-drive paths, internal packages, job arrays).
- [ ] If you couldn't run it, say so, and give the numbers it should reproduce.
