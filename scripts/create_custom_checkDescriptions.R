library(dplyr)
library(readr)
library(stringr)
library(tibble)

# Root of the cloned repository (run this script from the repository root)
repo <- getwd()

sql_root <- file.path(repo, "inst/sql/postgresql/custom")

# Only *_violations.sql files (recommended)
viol_files <- list.files(
  sql_root,
  pattern = "_violations\\.sql$",
  recursive = TRUE,
  full.names = TRUE
)

if (length(viol_files) == 0) {
  stop("No *_violations.sql files found under: ", sql_root)
}

custom_checks <- tibble(full = viol_files) %>%
  mutate(
    # subfolder (condition/measurement/...)
    domain = str_replace(dirname(full), fixed(sql_root), ""),
    domain = str_replace(domain, "^[/\\\\]+", ""),
    domain = str_replace_all(domain, "[/\\\\]+", "/"),
    
    base = basename(full) %>% str_replace("_violations\\.sql$", ""),
    
    # IMPORTANT: DQD 2.8.6 filters by checkLevels = TABLE/FIELD/CONCEPT
    # and by checkSeverity = fatal/convention/characterization
    checkLevel = "TABLE",
    
    checkName = base,
    checkDescription = base,
    cdmTablename = domain,
    
    kahnContext = toupper(domain),
    kahnCategory = "Custom",
    kahnSubcategory = "Custom",
    
    
    # path as seen by the installed package (inst/ is dropped)
    sqlFile = paste0("sql/postgresql/custom/", domain, "/", basename(full)),
    
    evaluationFilter = "",
    
    # IMPORTANT: map to the severities accepted by DQD
    severity = "fatal"
  ) %>%
  select(
    checkLevel, checkName, checkDescription,
    kahnContext, kahnCategory, kahnSubcategory,
    sqlFile, evaluationFilter, severity
  ) %>%
  distinct(checkName, .keep_all = TRUE)

# --- read rules_catalog.csv ---
meta_df <- readr::read_csv(
  file.path(sql_root, "rules_catalog.csv"),
  show_col_types = FALSE
) %>%
  dplyr::select(dplyr::any_of(c("rule_id", "source_rule", "desc"))) %>%
  dplyr::mutate(
    rule_key = tolower(rule_id)
  )

# --- enrich custom_checks with catalog metadata ---
custom_checks <- custom_checks %>%
  dplyr::mutate(
    rule_key = stringr::str_remove(checkName, "_+$")
  ) %>%
  dplyr::left_join(meta_df, by = "rule_key") %>%
  dplyr::mutate(
    kahnCategory    = ifelse(!is.na(source_rule), source_rule, kahnCategory),
    checkDescription = ifelse(!is.na(desc), desc, checkDescription)
  ) %>%
  dplyr::select(-rule_key, -source_rule, -desc)


out_csv <- file.path(repo, "inst/csv/custom_checkDescriptions.csv")
dir.create(dirname(out_csv), recursive = TRUE, showWarnings = FALSE)
write_csv(custom_checks, out_csv)

message("Wrote: ", out_csv)
message("Custom checks: ", nrow(custom_checks))
out_csv
