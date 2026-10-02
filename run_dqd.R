library(DataQualityDashboard)
library(DatabaseConnector)
library(jsonlite)

source("bootstrap.R")
source("scripts/clean_dqd_output.R")

# ------------------------------------------------------------
# Load configuration
# ------------------------------------------------------------
driverPath <- Sys.getenv("DATABASECONNECTOR_JAR_FOLDER")
config <- fromJSON("config/dqd_config_example.json")

# ------------------------------------------------------------
# Connection details (credentials come from .Renviron)
# ------------------------------------------------------------
connectionDetails <- DatabaseConnector::createConnectionDetails(
  dbms         = config$dbms,
  server       = config$server,
  user         = getDbCredential("DQD_DB_USER"),
  password     = getDbCredential("DQD_DB_PASSWORD"),
  port         = config$port,
  pathToDriver = driverPath
)

outputFolder <- normalizePath("outputs", winslash = "/", mustWork = FALSE)
clean_dqd_output(outputFolder)
print(outputFolder)

# ------------------------------------------------------------
# Run DQD in SQL-only mode (NO DB required)
# Generates ALL SQL (defaults + custom) into outputs/
# ------------------------------------------------------------
# 1) Generate the standard DQD SQL
DataQualityDashboard::executeDqChecks(
  connectionDetails      = connectionDetails,
  cdmDatabaseSchema      = config$cdmDatabaseSchema,
  resultsDatabaseSchema  = config$resultsDatabaseSchema,
  cdmSourceName          = "PROTECT-CHILD OMOP",
  outputFolder           = outputFolder,
  sqlOnly                = TRUE,
  writeToTable           = FALSE
)

# 2) Generate the custom rules SQL (no thresholds)
DataQualityDashboard:::.runCustomChecks(
  connectionDetails      = connectionDetails,
  cdmDatabaseSchema      = config$cdmDatabaseSchema,
  resultsDatabaseSchema  = config$resultsDatabaseSchema,
  outputFolder           = outputFolder,
  sqlOnly                = TRUE
)
