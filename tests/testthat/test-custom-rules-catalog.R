if (!exists("test_that")) {
  library(testthat)
}

test_that("custom rule catalog is internally consistent", {
  candidateRoots <- unique(c(
    normalizePath(file.path(getwd(), "..", ".."), mustWork = FALSE),
    normalizePath(getwd(), mustWork = FALSE),
    normalizePath(Sys.getenv("R_PACKAGE_DIR", unset = ""), mustWork = FALSE)
  ))
  candidateRoots <- candidateRoots[nzchar(candidateRoots)]
  hasCatalog <- file.exists(file.path(candidateRoots, "inst", "csv", "custom_checkDescriptions.csv"))
  skip_if_not(any(hasCatalog), "Could not locate package root with custom_checkDescriptions.csv")

  packageRoot <- candidateRoots[hasCatalog][1]
  if (!exists("validate_custom_rules_catalog")) {
    source(file.path(packageRoot, "tools", "validate_custom_rules_catalog.R"), local = TRUE)
  }
  customCsv <- file.path(packageRoot, "inst", "csv", "custom_checkDescriptions.csv")
  sqlRoot <- file.path(packageRoot, "inst")
  rulesCatalog <- file.path(packageRoot, "inst", "sql", "postgresql", "custom", "rules_catalog.csv")

  custom <- read.csv(customCsv, stringsAsFactors = FALSE, check.names = FALSE)
  catalog <- read.csv(rulesCatalog, stringsAsFactors = FALSE, check.names = FALSE)

  expect_equal(anyDuplicated(custom$checkName), 0L)
  expect_equal(anyDuplicated(catalog$rule_id), 0L)
  expect_true(all(custom$rule_id %in% catalog$rule_id))
  expect_true(all(custom$kahnCategory %in% c("Conformance", "Plausibility", "Completeness")))
  expect_true(all(custom$severity == "fatal"))
  expect_true(all(grepl("^Rules?\\s+(0\\.\\d+|\\d)", custom$checkDescription)))
  expect_false(any(grepl("Template rules?", custom$checkDescription, ignore.case = TRUE)))

  sqlFiles <- file.path(sqlRoot, custom$sqlFile)
  expect_true(all(file.exists(sqlFiles)))

  allSql <- vapply(
    list.files(file.path(packageRoot, "inst", "sql", "postgresql", "custom"),
      pattern = "\\.sql$",
      recursive = TRUE,
      full.names = TRUE
    ),
    function(path) paste(readLines(path, warn = FALSE), collapse = "\n"),
    character(1)
  )

  expect_false(any(grepl("TODO|FIXME|123456789|987654321|987654322", allSql)))

  expectedNewRules <- c(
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
  expect_true(all(expectedNewRules %in% custom$rule_id))

  validation <- validate_custom_rules_catalog(packageRoot)
  expect_equal(validation$errors, character())
  expect_equal(validation$custom_rows, nrow(custom))
  expect_equal(validation$catalog_rows, nrow(catalog))
})
