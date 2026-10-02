clean_dqd_output <- function(output_dir, package_root = getwd()) {
  package_root <- normalizePath(package_root, winslash = "/", mustWork = TRUE)
  output_dir <- normalizePath(output_dir, winslash = "/", mustWork = FALSE)

  if (!startsWith(output_dir, paste0(package_root, "/"))) {
    stop("Refusing to clean output outside package root: ", output_dir)
  }

  if (basename(output_dir) %in% c("", ".", "..")) {
    stop("Refusing to clean unsafe output directory: ", output_dir)
  }

  if (dir.exists(output_dir)) {
    unlink(list.files(output_dir, all.files = TRUE, no.. = TRUE, full.names = TRUE), recursive = TRUE, force = TRUE)
  }

  dir.create(output_dir, showWarnings = FALSE, recursive = TRUE)
  invisible(output_dir)
}
