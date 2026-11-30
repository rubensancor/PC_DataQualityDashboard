if (!exists("test_that")) {
  library(testthat)
}

# Runs against the PROTECT-CHILD mock database (README_mock_database.md):
# DQD_MOCK_SERVER=host/protectchild_mock, DQD_DB_USER, DQD_DB_PASSWORD.
mockServer <- Sys.getenv("DQD_MOCK_SERVER")

mockConnectionDetails <- function() {
  DatabaseConnector::createConnectionDetails(
    dbms = "postgresql",
    server = mockServer,
    user = Sys.getenv("DQD_DB_USER"),
    password = Sys.getenv("DQD_DB_PASSWORD"),
    pathToDriver = Sys.getenv("DATABASECONNECTOR_JAR_FOLDER")
  )
}

runCustomRules <- function(...) {
  DataQualityDashboard:::.runCustomChecks(
    connectionDetails = mockConnectionDetails(),
    cdmDatabaseSchema = "cdm",
    resultsDatabaseSchema = "results",
    outputFolder = tempfile("dqd_custom"),
    sqlOnly = FALSE,
    ...
  )
}

query <- function(sql) {
  connection <- DatabaseConnector::connect(mockConnectionDetails())
  on.exit(DatabaseConnector::disconnect(connection))
  DatabaseConnector::querySql(connection, sql)
}

test_that("a cohort run returns every custom rule, filtered to the cohort, without writing", {
  skip_if(mockServer == "", "DQD_MOCK_SERVER is not set")
  connection <- DatabaseConnector::connect(mockConnectionDetails())
  DatabaseConnector::executeSql(connection, "
    CREATE TABLE IF NOT EXISTS results.cohort (
      cohort_definition_id BIGINT, subject_id BIGINT,
      cohort_start_date DATE, cohort_end_date DATE);
    DELETE FROM results.cohort WHERE cohort_definition_id = 990055;
    INSERT INTO results.cohort VALUES (990055, 1, '2000-01-01', '2030-01-01');
  ", progressBar = FALSE, reportOverallTime = FALSE)
  DatabaseConnector::disconnect(connection)

  storedBefore <- query("SELECT checkid FROM results.dqdashboard_results ORDER BY checkid")[[1]]

  whole <- runCustomRules(writeToTable = FALSE)
  cohort <- runCustomRules(writeToTable = FALSE, cohortDefinitionId = 990055)

  rules <- read.csv(system.file("csv", "custom_checkDescriptions.csv", package = "DataQualityDashboard"))
  expect_setequal(cohort$checkName, rules$checkName)
  expect_equal(cohort$checkName[cohort$isError == 1], character(0))
  both <- merge(whole, cohort, by = "checkName", suffixes = c(".whole", ".cohort"))
  expect_true(all(both$numViolatedRows.cohort <= both$numViolatedRows.whole))
  expect_lt(sum(both$numViolatedRows.cohort), sum(both$numViolatedRows.whole))
  # writeToTable = FALSE: the stored results are neither deleted nor added to.
  expect_equal(query("SELECT checkid FROM results.dqdashboard_results ORDER BY checkid")[[1]], storedBefore)
})
