library(testthat)

test_that("a check that errors does not duplicate the checks of its table", {
  check <- function(checkName, cdmFieldName, numDenominatorRows, isError = 0) {
    data.frame(
      checkId = paste(checkName, cdmFieldName), checkName = checkName, checkLevel = "FIELD",
      cdmTableName = "COST", cdmFieldName = cdmFieldName, conceptId = NA, unitConceptId = NA,
      numViolatedRows = 0, numDenominatorRows = numDenominatorRows,
      failed = 0, passed = 1 - isError, isError = isError
    )
  }
  checkResults <- rbind(
    check("cdmTable", NA, 1),
    check("cdmField", "cost_id", 1),
    check("measureValueCompleteness", "cost_id", 10),
    # The column is missing: the check errors and has no denominator.
    check("measureValueCompleteness", "revenue_code_source_value", NA, isError = 1)
  )

  result <- DataQualityDashboard:::.calculateNotApplicableStatus(checkResults)

  expect_equal(result$checkId, checkResults$checkId)
  expect_equal(result$notApplicable, c(0, 0, 0, 0))
})
