# Bulat R: copy-ready blocks

Each block shows a pattern Bulat uses, on a made-up file of clinic visits (one row per visit: `state`, `clinic_id`, `cause`, `year`, `age_group`, `cost`). Change names to fit the task; keep the shape.

## Contents
1. Setup block
2. Standard helpers
3. Read, check and log
4. A dplyr pipeline (group, summarise, join)
5. Parquet and data.table for big inputs
6. Model with clustered SEs
7. Figure with a shared theme
8. Styled Excel table

---

## 1. Setup block

```r
##----------------------------------------------------------------
##' Title: B_clinic_costs.R
##'
##' Purpose: Compares mean visit cost across states and causes, using the
##'          busiest clinic in each state.
##'
##' Outputs:
##'   01.busiest_clinics.csv   (visits at the busiest clinic per state x cause)
##'   02.summary.csv           (one row per state x cause)
##----------------------------------------------------------------
rm(list = ls())

##----------------------------------------------------------------
## 0. Setup
##----------------------------------------------------------------
if (!requireNamespace("pacman", quietly = TRUE)) install.packages("pacman")
pacman::p_load(data.table, dplyr, tidyr, readr, scales, conflicted)
suppressMessages({
  conflicted::conflicts_prefer(dplyr::filter, .quiet = TRUE)
  conflicted::conflicts_prefer(dplyr::lag,    .quiet = TRUE)
})

# Settings
CAUSES      <- c("asthma", "diabetes")   # the two causes compared here
YEAR_WINDOW <- c(2013, 2022)             # years with complete data

# Paths
dir_project <- "~/projects/clinic_costs"
fp_input    <- file.path(dir_project, "data", "visits.csv")
date_folder <- format(Sys.time(), "%Y%m%d")
dir_output  <- file.path(dir_project, "outputs", date_folder)
```

## 2. Standard helpers

```r
##----------------------------------------------------------------
## 0.1 Functions
##----------------------------------------------------------------
# Create a folder (and parents) if it doesn't exist
ensure_dir_exists <- function(dir_path) {
  if (!dir.exists(dir_path)) {
    dir.create(dir_path, recursive = TRUE)
  }
}

# Save a ggplot as PNG in output_path
save_plot <- function(ggplot_obj, ggplot_name, output_path, width = 14, height = 10, dpi = 500) {
  file_path <- file.path(output_path, paste0(ggplot_name, ".png"))
  ggsave(filename = file_path, plot = ggplot_obj,
         width = width, height = height, dpi = dpi, units = "in")
  message("Plot saved as: ", normalizePath(file_path))
}

# Make a string safe for a file name
slugify <- function(x) {
  x <- gsub("\\s+", "_", x, perl = TRUE)
  gsub("[^A-Za-z0-9._-]", "_", x, perl = TRUE)
}

# Significance stars for a p-value
sig_stars <- function(p) ifelse(is.na(p), "",
                         ifelse(p < 0.001, "***", ifelse(p < 0.01, "**",
                         ifelse(p < 0.05, "*", ifelse(p < 0.10, "†", "")))))

ensure_dir_exists(dir_output)
cat("Input  : ", fp_input, "\nOutput : ", dir_output, "\n\n", sep = "")
```

## 3. Read, check and log

```r
##----------------------------------------------------------------
## 1. Read data
##----------------------------------------------------------------
if (!file.exists(fp_input)) stop("Input not found: ", fp_input)

# read clinic_id as text so leading zeros are kept
df_visits <- fread(fp_input, colClasses = c(clinic_id = "character")) %>%
  as.data.frame()
cat("Loaded ", nrow(df_visits), " rows\n", sep = "")

for (col in c("state", "clinic_id", "cause", "year", "age_group", "cost")) {
  if (!(col %in% names(df_visits))) stop(sprintf("Column '%s' not found.", col))
}

df_visits <- df_visits %>%
  dplyr::filter(cause %in% CAUSES) %>%
  dplyr::filter(between(year, YEAR_WINDOW[1], YEAR_WINDOW[2])) %>%
  dplyr::filter(!is.na(cost), cost > 0)   # log(cost) is modelled later
cat("After cause / year / cost filter: ", nrow(df_visits), " rows\n", sep = "")
```

## 4. A dplyr pipeline

```r
##----------------------------------------------------------------
## 2. Busiest clinic per state and cause
##----------------------------------------------------------------
df_busiest <- df_visits %>%
  group_by(state, cause, clinic_id) %>%
  summarise(visits = n(), .groups = "drop") %>%
  arrange(state, cause, desc(visits), clinic_id) %>%  # ties: first id A-Z
  group_by(state, cause) %>%
  slice(1) %>%
  ungroup()

df_costs <- df_visits %>%
  semi_join(df_busiest, by = c("state", "cause", "clinic_id")) %>%
  group_by(state, cause) %>%
  mutate(pct_of_max = round(100 * cost / max(cost, na.rm = TRUE), 2)) %>%
  ungroup()
cat("Rows at busiest clinics: ", nrow(df_costs), "\n", sep = "")

write_csv(df_costs, file.path(dir_output, "01.busiest_clinics.csv"))
```

Summaries: always `na.rm = TRUE` and `.groups = "drop"`; `across()` for many columns.

```r
df_summary <- df_visits %>%
  group_by(state, cause) %>%
  summarise(
    clinics     = n_distinct(clinic_id),
    mean_cost   = mean(cost, na.rm = TRUE),
    median_cost = median(cost, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(clinics))

write_csv(df_summary, file.path(dir_output, "02.summary.csv"))
```

## 5. Parquet and data.table for big inputs

```r
pacman::p_load(arrow)

dir_input <- file.path(dir_project, "data", "visits_parquet")

start <- Sys.time()
dt <- arrow::open_dataset(dir_input) %>%
  dplyr::filter(cause %in% CAUSES) %>%     # filter before collect, so only needed rows are read
  dplyr::select(state, clinic_id, cause, cost) %>%
  collect() %>%
  as.data.table()

setnames(dt, old = "clinic_id", new = "site_id")
dt[, `:=`(
  run_date = date_folder,
  source   = "visits_parquet"
)]
cat("Read ", nrow(dt), " rows in ",
    round(difftime(Sys.time(), start, units = "mins"), 1), " min\n", sep = "")

fwrite(dt, file.path(dir_output, "00.visits_subset.csv"))
```

## 6. Model with clustered SEs

```r
pacman::p_load(sandwich, lmtest, broom)

# Cluster-robust HC1 SEs (clustered on cluster_col) + 95% CI
extract_clustered_HC1 <- function(model, data, cluster_col) {
  vc <- sandwich::vcovCL(model, cluster = data[[cluster_col]], type = "HC1", cadjust = TRUE)
  ct <- lmtest::coeftest(model, vcov. = vc)
  o  <- as.data.frame(unclass(ct)); colnames(o) <- c("estimate", "std.error", "statistic", "p.value")
  o$term <- rownames(o); rownames(o) <- NULL
  o$ci_lo <- o$estimate - 1.96 * o$std.error
  o$ci_hi <- o$estimate + 1.96 * o$std.error
  o[, c("term", "estimate", "std.error", "statistic", "p.value", "ci_lo", "ci_hi")]
}

# Model registry: add a step by adding a row, not by copying code
model_registry <- list(
  m1_cause     = log(cost) ~ cause,
  m2_cause_age = log(cost) ~ cause + age_group,
  m3_full      = log(cost) ~ cause + age_group + year
)

df_coefs <- bind_rows(lapply(names(model_registry), function(nm) {
  model_fit <- lm(model_registry[[nm]], data = df_visits)
  extract_clustered_HC1(model_fit, df_visits, "state") %>%
    mutate(model = nm,
           stars = sig_stars(p.value),
           is_primary = nm == "m3_full")
}))

write_csv(df_coefs, file.path(dir_output, "03.model_coefficients.csv"))
```

## 7. Figure with a shared theme

```r
pacman::p_load(ggplot2, patchwork, ggsci)

# Named colours, one per category
cause_colors <- c("asthma" = "#3188BD", "diabetes" = "#FFCB8D")

theme_settings <- theme(
  text = element_text(size = 12),
  axis.text = element_text(size = 12),
  strip.text = element_text(size = 14),
  legend.title = element_text(size = 14),
  legend.text = element_text(size = 12),
  legend.position = "top",
  legend.box = "horizontal",
  legend.background = element_rect(color = "black", fill = "white", linewidth = 0.5),
  legend.key = element_rect(fill = "white")
)

f1_costs <- ggplot(df_summary, aes(x = state, y = mean_cost, fill = cause)) +
  geom_col(color = "black", width = 0.85, linewidth = 0.15, position = "dodge") +
  scale_fill_manual(values = cause_colors) +
  scale_y_continuous(labels = scales::dollar) +
  labs(x = "", y = "Mean cost per visit (USD)", fill = "Cause",
       title = "Mean cost per visit, by state and cause") +
  theme_classic() +
  theme_settings +
  coord_flip()

save_plot(f1_costs, "F1_costs_by_state", dir_output, width = 12, height = 8)
```

## 8. Styled Excel table

```r
pacman::p_load(openxlsx)

wb <- createWorkbook()

## Styles
hdr_style  <- createStyle(fontColour = "#FFFFFF", fgFill = "#1F3864", textDecoration = "bold",
                          halign = "center", border = "TopBottomLeftRight",
                          borderColour = "#BFBFBF", wrapText = TRUE)
cell_style <- createStyle(border = "TopBottomLeftRight", borderColour = "#BFBFBF", halign = "center")

addWorksheet(wb, "summary")
writeData(wb, "summary", df_summary, startRow = 1, startCol = 1)
addStyle(wb, "summary", hdr_style, rows = 1, cols = 1:ncol(df_summary), gridExpand = TRUE)
addStyle(wb, "summary", cell_style, rows = 2:(nrow(df_summary) + 1),
         cols = 1:ncol(df_summary), gridExpand = TRUE)
setColWidths(wb, "summary", cols = 1:ncol(df_summary), widths = "auto")
freezePane(wb, "summary", firstRow = TRUE)

saveWorkbook(wb, file.path(dir_output, "T1_summary.xlsx"), overwrite = TRUE)
```
