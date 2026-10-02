.libPaths(c(normalizePath(".r-lib", mustWork = FALSE), .libPaths()))
library(testthat)

source("tests/testthat/test-custom-rules-catalog.R", local = TRUE)
