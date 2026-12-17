##----------------------------------------------------------------
##' Title: <X_script_name>.R
##'
##' Purpose: <one or two lines: what this script does and why>
##'          <run after / before which script>
##'
##' Outputs:
##'   01.<name>.csv   (<what one row is>)
##----------------------------------------------------------------
rm(list = ls())

##----------------------------------------------------------------
## 0. Setup
##----------------------------------------------------------------
if (!requireNamespace("pacman", quietly = TRUE)) install.packages("pacman")
pacman::p_load(data.table, dplyr, tidyr, readr, conflicted)
suppressMessages({
  conflicted::conflicts_prefer(dplyr::filter, .quiet = TRUE)
  conflicted::conflicts_prefer(dplyr::lag,    .quiet = TRUE)
})

# Settings
SETTING_NAME <- "value"   # <why this value>

# Paths
dir_project <- "~/projects/<project>"
fp_input    <- file.path(dir_project, "data", "<input>.csv")
date_folder <- format(Sys.time(), "%Y%m%d")
dir_output  <- file.path(dir_project, "outputs", date_folder)

##----------------------------------------------------------------
## 0.1 Functions
##----------------------------------------------------------------
# Create a folder (and parents) if it doesn't exist
ensure_dir_exists <- function(dir_path) {
  if (!dir.exists(dir_path)) {
    dir.create(dir_path, recursive = TRUE)
  }
}

ensure_dir_exists(dir_output)
cat("Input  : ", fp_input, "\nOutput : ", dir_output, "\n\n", sep = "")

##----------------------------------------------------------------
## 1. Read data
##----------------------------------------------------------------
if (!file.exists(fp_input)) stop("Input not found: ", fp_input)

df_input <- fread(fp_input) %>% as.data.frame()
cat("Loaded ", nrow(df_input), " rows\n", sep = "")

##----------------------------------------------------------------
## 2. <Step name>
##----------------------------------------------------------------
df_step <- df_input %>%
  dplyr::filter(!is.na(<column>)) %>%   # <why>
  group_by(<group_column>) %>%
  summarise(rows = n(), .groups = "drop")
cat("After step 2: ", nrow(df_step), " rows\n", sep = "")

##----------------------------------------------------------------
## 3. Save outputs
##----------------------------------------------------------------
write_csv(df_step, file.path(dir_output, "01.<name>.csv"))
cat("Saved to ", dir_output, "\n", sep = "")
