validate_custom_rules_catalog <- function(package_root = ".") {
  custom_csv <- file.path(package_root, "inst", "csv", "custom_checkDescriptions.csv")
  rules_catalog <- file.path(package_root, "inst", "sql", "postgresql", "custom", "rules_catalog.csv")
  sql_root <- file.path(package_root, "inst", "sql", "postgresql", "custom")

  custom <- read.csv(custom_csv, stringsAsFactors = FALSE, check.names = FALSE)
  catalog <- read.csv(rules_catalog, stringsAsFactors = FALSE, check.names = FALSE)

  errors <- character()
  if (anyDuplicated(custom$checkName) != 0L) {
    errors <- c(errors, "custom_checkDescriptions.csv contains duplicate checkName values")
  }
  if (anyDuplicated(catalog$rule_id) != 0L) {
    errors <- c(errors, "rules_catalog.csv contains duplicate rule_id values")
  }

  missing_from_catalog <- setdiff(custom$rule_id, catalog$rule_id)
  if (length(missing_from_catalog) > 0) {
    errors <- c(errors, paste(
      "Active custom rules missing from rules_catalog.csv:",
      paste(sort(missing_from_catalog), collapse = ", ")
    ))
  }

  invalid_categories <- custom$checkName[!custom$kahnCategory %in% c("Conformance", "Plausibility", "Completeness")]
  if (length(invalid_categories) > 0) {
    errors <- c(errors, paste("Invalid Kahn categories:", paste(sort(invalid_categories), collapse = ", ")))
  }

  missing_rule_prefix <- custom$checkName[!grepl("^Rules?\\s+(0\\.\\d+|\\d)", custom$checkDescription)]
  if (length(missing_rule_prefix) > 0) {
    errors <- c(errors, paste("Descriptions missing Rule/Rules prefix:", paste(sort(missing_rule_prefix), collapse = ", ")))
  }

  template_mentions <- custom$checkName[grepl("Template rules?", custom$checkDescription, ignore.case = TRUE)]
  if (length(template_mentions) > 0) {
    errors <- c(errors, paste("Descriptions still mention Template rule(s):", paste(sort(template_mentions), collapse = ", ")))
  }

  sql_files <- file.path(package_root, "inst", custom$sqlFile)
  missing_sql <- custom$checkName[!file.exists(sql_files)]
  if (length(missing_sql) > 0) {
    errors <- c(errors, paste("Missing SQL files:", paste(sort(missing_sql), collapse = ", ")))
  }

  all_sql <- vapply(
    list.files(sql_root, pattern = "\\.sql$", recursive = TRUE, full.names = TRUE),
    function(path) paste(readLines(path, warn = FALSE), collapse = "\n"),
    character(1)
  )
  placeholder_sql <- names(all_sql)[grepl("TODO|FIXME|123456789|987654321|987654322", all_sql)]
  if (length(placeholder_sql) > 0) {
    errors <- c(errors, paste("Placeholder text remains in SQL:", paste(sort(placeholder_sql), collapse = ", ")))
  }

  expected_rules <- c(
    "pc_clinical_body_size_01_required_weight_height",
    "pc_lab_result_01_required_value_unit",
    "pc_microbiology_01_required_result",
    "pc_tx_02_required_type_and_date",
    "pc_primary_diagnosis_01_required",
    "pc_tx_ischemia_time_01_required_cold_warm",
    "pc_tx_surgical_info_01_required_weight_ratio_vessel_mismatch",
    "pc_vitals_bp_01_dbp_not_greater_sbp",
    "pc_vitals_01_required_core_values",
    "pc_immunology_abo_rh_01_required",
    "pc_pra_02_required_max_last"
  )
  missing_expected <- setdiff(expected_rules, custom$rule_id)
  if (length(missing_expected) > 0) {
    errors <- c(errors, paste("Expected project rules are not active:", paste(sort(missing_expected), collapse = ", ")))
  }

  list(
    errors = errors,
    custom_rows = nrow(custom),
    catalog_rows = nrow(catalog),
    category_counts = table(factor(custom$kahnCategory, levels = c("Conformance", "Plausibility", "Completeness"))),
    inactive_catalog_rows = sort(setdiff(catalog$rule_id, custom$rule_id))
  )
}
