if (!exists("test_that")) {
  library(testthat)
}

renderCustomRules <- function(...) {
  outputFolder <- tempfile("dqd_custom")
  connectionDetails <- DatabaseConnector::createConnectionDetails(
    dbms = "postgresql", server = "localhost/none",
    pathToDriver = Sys.getenv("DATABASECONNECTOR_JAR_FOLDER")
  )
  DataQualityDashboard:::.runCustomChecks(
    connectionDetails = connectionDetails,
    cdmDatabaseSchema = "cdm",
    resultsDatabaseSchema = "results",
    outputFolder = outputFolder,
    sqlOnly = TRUE,
    ...
  )
  files <- list.files(file.path(outputFolder, "custom"), full.names = TRUE)
  setNames(vapply(files, function(f) paste(readLines(f), collapse = "\n"), ""), basename(files))
}

test_that("custom rules are restricted to the subjects of the cohort", {
  rules <- renderCustomRules(cohortDefinitionId = 55, cohortDatabaseSchema = "cohorts")

  expect_gt(length(rules), 0)
  for (name in names(rules)) {
    expect_match(
      rules[[name]],
      "person_id IN \\(SELECT subject_id FROM cohorts.cohort WHERE cohort_definition_id = 55\\)",
      info = name
    )
  }
})

test_that("custom rules check the whole database when no cohort is given", {
  rules <- renderCustomRules()

  expect_gt(length(rules), 0)
  expect_false(any(grepl("cohort_definition_id", rules)))
})
