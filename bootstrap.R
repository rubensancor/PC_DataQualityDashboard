# Load project-local environment variables (if a .Renviron file exists).
# Copy Renviron.example to .Renviron and adjust it to your machine.
if (file.exists(".Renviron")) {
  readRenviron(".Renviron")
}

# Folder holding the JDBC drivers used by DatabaseConnector
jarFolder <- Sys.getenv("DATABASECONNECTOR_JAR_FOLDER")
if (jarFolder == "") {
  stop("DATABASECONNECTOR_JAR_FOLDER is not set. Create a .Renviron file in the project root (see Renviron.example).")
}

dir.create(jarFolder, showWarnings = FALSE, recursive = TRUE)

message("DATABASECONNECTOR_JAR_FOLDER = ", jarFolder)

# Database credentials are read from the environment, never from the config files
getDbCredential <- function(name) {
  value <- Sys.getenv(name)
  if (value == "") {
    stop(name, " is not set. Add it to your .Renviron file (see Renviron.example).")
  }
  value
}
