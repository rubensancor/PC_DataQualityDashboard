library(DataQualityDashboard)
library(DatabaseConnector)
library(jsonlite)

source("bootstrap.R")
source("scripts/clean_dqd_output.R")

# Config
config <- fromJSON("config/dqd_config_mock.json")

driverPath <- Sys.getenv("DATABASECONNECTOR_JAR_FOLDER")

connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms         = config$dbms,
  server       = config$server,
  user         = getDbCredential("DQD_DB_USER"),
  password     = getDbCredential("DQD_DB_PASSWORD"),
  port         = config$port,
  pathToDriver = driverPath
)

outputFolder <- normalizePath("outputs_mock", winslash = "/", mustWork = FALSE)
clean_dqd_output(outputFolder)


# 1) Run the standard DQD checks against the mock database and write results to the results table
DataQualityDashboard::executeDqChecks(
  connectionDetails      = connectionDetails,
  cdmDatabaseSchema      = config$cdmDatabaseSchema,
  resultsDatabaseSchema  = config$resultsDatabaseSchema,
  vocabDatabaseSchema    = config$cdmDatabaseSchema,
  cdmSourceName          = "PROTECT-CHILD MOCK",
  outputFolder           = outputFolder,
  sqlOnly                = FALSE,
  writeToTable           = TRUE,
  writeTableName         = "dqdashboard_results",
  verboseMode            = TRUE,
  tablesToExclude        = c(
    "COST",
    "CONCEPT","VOCABULARY","CONCEPT_ANCESTOR","CONCEPT_RELATIONSHIP",
    "CONCEPT_CLASS","CONCEPT_SYNONYM","RELATIONSHIP","DOMAIN"
  )
)

# 2) Run the PROTECT-CHILD custom rules and append them to the same results table
DataQualityDashboard:::.runCustomChecks(
  connectionDetails     = connectionDetails,
  cdmDatabaseSchema     = config$cdmDatabaseSchema,
  resultsDatabaseSchema = config$resultsDatabaseSchema,
  outputFolder          = outputFolder,
  sqlOnly               = FALSE,
  writeTableName        = "dqdashboard_results",
  cdmSourceName         = "PROTECT-CHILD MOCK"
)

# 3) Export the results table (standard + custom) to JSON
conn <- DatabaseConnector::connect(connectionDetails)

DataQualityDashboard::writeDBResultsToJson(
  connection            = conn,
  resultsDatabaseSchema = config$resultsDatabaseSchema,
  cdmDatabaseSchema     = config$cdmDatabaseSchema,
  writeTableName        = "dqdashboard_results",
  outputFolder          = outputFolder,
  outputFile            = "dq_results_with_custom.json"
)

DatabaseConnector::disconnect(conn)

# 4) Open the dashboard
jsonOut <- file.path(outputFolder, "dq_results_with_custom.json")
DataQualityDashboard::viewDqDashboard(jsonPath = jsonOut)
