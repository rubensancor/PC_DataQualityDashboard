#' Run Protect-Child custom checks (standalone SQL files)
#'
#' This runner does NOT depend on DQD threshold tables. It just renders and (optionally) executes
#' the SQL files referenced by inst/csv/custom_checkDescriptions.csv.
#'
#' Custom check SQL is currently available for PostgreSQL only.
#'
#' With `cohortDefinitionId`, each rule only reports violations of the cohort's
#' subjects, as `executeDqChecks()` does for the standard checks. This needs
#' every `*_violations.sql` to return a `person_id` column.
#'
#' @param cohortDefinitionId   The cohort to check; empty to check the whole database.
#' @param cohortDatabaseSchema The schema of the cohort table.
#' @param cohortTableName      The cohort table, with `cohort_definition_id` and `subject_id`.
#' @param writeToTable         Whether to replace the custom rows of `writeTableName`.
#'
#' @return Invisibly, when not `sqlOnly`, a data frame with one row per custom rule.
#'
#' @keywords internal
.runCustomChecks <- function(connectionDetails,
                             cdmDatabaseSchema,
                             resultsDatabaseSchema,
                             outputFolder,
                             sqlOnly = TRUE,
                             writeTableName = "dqdashboard_results",
                             dbms = NULL,
                             cdmSourceName = "PROTECT-CHILD MOCK",
                             cohortDefinitionId = c(),
                             cohortDatabaseSchema = resultsDatabaseSchema,
                             cohortTableName = "cohort",
                             writeToTable = TRUE) {
  stopifnot(length(cohortDefinitionId) <= 1)

  # Dependencies used by DQD anyway
  if (!requireNamespace("readr", quietly = TRUE)) stop("Package 'readr' is required.")
  if (!requireNamespace("SqlRender", quietly = TRUE)) stop("Package 'SqlRender' is required.")
  if (!requireNamespace("DatabaseConnector", quietly = TRUE)) stop("Package 'DatabaseConnector' is required.")

  # Quote a value as a SQL literal (NULL-safe)
  sqlLit <- function(x) {
    if (length(x) == 0 || is.na(x)) return("NULL")
    if (is.numeric(x)) return(as.character(x))
    x <- gsub("'", "''", as.character(x))
    paste0("'", x, "'")
  }

  # Find custom catalog inside installed package
  customCsv <- system.file("csv", "custom_checkDescriptions.csv", package = "DataQualityDashboard")
  if (!nzchar(customCsv)) {
    message("No custom_checkDescriptions.csv found; skipping custom checks.")
    return(invisible(NULL))
  }

  custom <- readr::read_csv(customCsv, show_col_types = FALSE)
  custom <- as.data.frame(custom)

  # Keep only our custom category (clean)
  if ("kahnSubcategory" %in% names(custom)) {
    custom <- custom[!is.na(custom$kahnSubcategory) & custom$kahnSubcategory == "Custom", , drop = FALSE]
  }
  custom <- custom[custom$sqlFile != "", , drop = FALSE]

  if (nrow(custom) == 0) {
    message("Custom checks catalog is empty after filtering; skipping.")
    return(invisible(NULL))
  }

  message("Running ", nrow(custom), " custom checks")

  # Detect DBMS if not provided
  if (is.null(dbms)) {
    dbms <- tolower(connectionDetails$dbms)
  }

  resultsTable <- paste0(resultsDatabaseSchema, ".", writeTableName)

  # Output dir for custom SQL
  customOutDir <- file.path(outputFolder, "custom")
  dir.create(customOutDir, recursive = TRUE, showWarnings = FALSE)

  # Optionally connect
  conn <- NULL
  if (!sqlOnly) {
    conn <- DatabaseConnector::connect(connectionDetails)
    on.exit(DatabaseConnector::disconnect(conn), add = TRUE)

    # Remove results of previous custom runs (checkid is assigned by this runner)
    if (writeToTable) {
      DatabaseConnector::executeSql(
        conn,
        paste0("DELETE FROM ", resultsTable, " WHERE checkid LIKE 'CUSTOM!_%' ESCAPE '!';")
      )
    }
  }

  results <- list()

  for (i in seq_len(nrow(custom))) {
    checkName <- custom$checkName[i]
    sqlRel    <- custom$sqlFile[i]

    sqlPath <- system.file(sqlRel, package = "DataQualityDashboard")
    if (!nzchar(sqlPath)) {
      warning("Custom SQL not found in package for check '", checkName, "': ", sqlRel)
      next
    }

    sqlText <- paste(readLines(sqlPath, warn = FALSE, encoding = "UTF-8"), collapse = "\n")

    # Render schema placeholders
    params <- list(cdmDatabaseSchema = cdmDatabaseSchema)

    if (grepl("@resultsDatabaseSchema", sqlText, fixed = TRUE)) {
      params$resultsDatabaseSchema <- resultsDatabaseSchema
    }

    rendered <- do.call(SqlRender::render, c(list(sqlText), params))

    if (length(cohortDefinitionId) > 0) {
      rendered <- .restrictToCohort(rendered, cohortDatabaseSchema, cohortTableName, cohortDefinitionId)
    }

    translated <- SqlRender::translate(rendered, targetDialect = dbms)

    # Write SQL to outputs (so you can review/run later)
    outFile <- file.path(customOutDir, paste0(checkName, ".sql"))
    writeLines(translated, outFile, useBytes = TRUE)

    message("Custom check SQL written: ", outFile)

    # Execute if requested (when DB exists)
    if (!sqlOnly) {

      # Clean SQL (avoid JDBC multi-statement issues)
      translated_clean <- sub("^﻿", "", translated)          # remove UTF-8 BOM if present
      translated_clean <- trimws(translated_clean)
      translated_clean <- gsub("[;\\s]+$", "", translated_clean)  # remove trailing ;

      # Run the SQL safely; distinguish execution ERROR vs FAIL (violations)
      errMsg <- NULL
      numViolated <- NA_real_
      numDenom <- NA_real_
      pctViolated <- NA_real_
      startTime <- Sys.time()

      tryCatch({
        # Inspect the returned columns without fetching any rows
        res_names <- tolower(names(DatabaseConnector::querySql(
          conn, paste0("SELECT * FROM (", translated_clean, ") v LIMIT 0")
        )))

        if ("num_violated_rows" %in% res_names) {
          # Ratio-style: expect a single row with metrics
          res <- DatabaseConnector::querySql(conn, translated_clean)
          names(res) <- tolower(names(res))
          numViolated <- as.numeric(res$num_violated_rows[1])
          if ("num_denominator_rows" %in% res_names) {
            numDenom <- as.numeric(res$num_denominator_rows[1])
          }
          if ("pct_violated_rows" %in% res_names) {
            pctViolated <- as.numeric(res$pct_violated_rows[1])
          }
        } else {
          # Row-level violations: count them without pulling them into R
          countSql <- paste0("SELECT COUNT(*) AS n FROM (", translated_clean, ") v")
          numViolated <- as.numeric(DatabaseConnector::querySql(conn, countSql)[[1]][1])
        }
      }, error = function(e) {
        errMsg <<- conditionMessage(e)
      })

      executionTime <- paste(round(as.numeric(difftime(Sys.time(), startTime, units = "secs")), 2), "secs")

      if (!is.null(errMsg)) {
        # True execution error: SQL did not run
        warning("Custom check '", checkName, "' failed to execute: ", errMsg)
        isError <- 1L
        failed  <- 0L
        passed  <- 0L
        numViolated <- 0
        numDenom <- NA_real_
        pctViolated <- NA_real_
      } else {
        isError <- 0L
        failed  <- ifelse(numViolated > 0, 1L, 0L)
        passed  <- ifelse(numViolated == 0, 1L, 0L)
      }

      # Make a stable checkid (string)
      checkId <- paste0("CUSTOM_", checkName)

      results[[length(results) + 1]] <- data.frame(
        checkId = checkId,
        checkName = checkName,
        checkLevel = custom$checkLevel[i],
        checkDescription = custom$checkDescription[i],
        cdmTableName = custom$kahnContext[i],
        sqlFile = custom$sqlFile[i],
        category = custom$kahnCategory[i],
        subcategory = "Custom",
        context = custom$kahnContext[i],
        numViolatedRows = as.integer(ifelse(is.na(numViolated), 0, numViolated)),
        pctViolatedRows = if (is.na(pctViolated) || is.infinite(pctViolated)) NA_real_ else pctViolated,
        numDenominatorRows = if (is.na(numDenom)) NA_integer_ else as.integer(numDenom),
        executionTime = executionTime,
        isError = isError,
        notApplicable = 0L,
        failed = failed,
        passed = passed,
        error = if (is.null(errMsg)) NA_character_ else errMsg,
        stringsAsFactors = FALSE
      )

      if (!writeToTable) {
        next
      }

      insertSql <- paste0(
        "INSERT INTO ", resultsTable, " (",
        paste(c(
          "num_violated_rows",
          "pct_violated_rows",
          "num_denominator_rows",
          "execution_time",
          "query_text",
          "check_name",
          "check_level",
          "check_description",
          "cdm_table_name",
          "cdm_field_name",
          "concept_id",
          "unit_concept_id",
          "sql_file",
          "category",
          "subcategory",
          "context",
          "warning",
          "error",
          "checkid",
          "is_error",
          "not_applicable",
          "failed",
          "passed",
          "not_applicable_reason",
          "threshold_value",
          "notes_value"
        ), collapse = ", "),
        ") VALUES (",
        paste(c(
          as.character(as.integer(ifelse(is.na(numViolated), 0, numViolated))),
          if (is.na(pctViolated) || is.infinite(pctViolated)) "NULL" else as.character(pctViolated),
          if (is.na(numDenom)) "NULL" else as.character(as.integer(numDenom)),
          sqlLit(executionTime),
          sqlLit("[Custom SQL]"),
          sqlLit(checkName),
          sqlLit(custom$checkLevel[i]),
          sqlLit(custom$checkDescription[i]),
          sqlLit(custom$kahnContext[i]),       # cdm_table_name
          "NULL",                              # cdm_field_name
          "NULL",                              # concept_id
          "NULL",                              # unit_concept_id
          sqlLit(custom$sqlFile[i]),           # sql_file
          sqlLit(custom$kahnCategory[i]),      # category
          sqlLit("Custom"),                    # subcategory
          sqlLit(custom$kahnContext[i]),       # context
          "NULL",                              # warning
          sqlLit(errMsg),                      # error
          sqlLit(checkId),
          as.character(isError),
          "0",                                 # not_applicable
          as.character(failed),
          as.character(passed),
          "NULL",                              # not_applicable_reason
          "NULL",                              # threshold_value
          "NULL"                               # notes_value
        ), collapse = ", "),
        ");"
      )

      DatabaseConnector::executeSql(conn, insertSql, progressBar = FALSE, reportOverallTime = FALSE)

      message("Custom check '", checkName, "' inserted (violations=", as.integer(ifelse(is.na(numViolated), 0, numViolated)), ")")
    }
  }

  if (sqlOnly) {
    return(invisible(NULL))
  }
  invisible(do.call(rbind, results))
}

#' Keep only the violations of a cohort's subjects
#'
#' @keywords internal
.restrictToCohort <- function(sql, cohortDatabaseSchema, cohortTableName, cohortDefinitionId) {
  sql <- sub("^﻿", "", sql)
  sql <- sub("[;[:space:]]+$", "", sql)
  sprintf(
    "SELECT v.* FROM (\n%s\n) v\nWHERE v.person_id IN (SELECT subject_id FROM %s.%s WHERE cohort_definition_id = %d)",
    sql, cohortDatabaseSchema, cohortTableName, as.integer(cohortDefinitionId)
  )
}
