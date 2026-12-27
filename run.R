# Installs any missing packages, then starts the app.
# In a terminal:  Rscript run.R      In RStudio: open this file and click Source.

if (!file.exists("backend/plumber.R"))
  stop("Run this from the project folder (RStudio: Session > Set Working Directory > To Source File Location).")

needed <- c("plumber", "jsonlite")
missing <- needed[!sapply(needed, requireNamespace, quietly = TRUE)]
if (length(missing)) {
  message("Installing: ", paste(missing, collapse = ", "))
  lib <- Sys.getenv("R_LIBS_USER")
  dir.create(lib, recursive = TRUE, showWarnings = FALSE)
  .libPaths(c(lib, .libPaths()))
  # On Windows, use ready-made packages so Rtools is not needed.
  if (.Platform$OS.type == "windows") options(pkgType = "binary")
  install.packages(missing, lib = lib, repos = "https://cloud.r-project.org")
}

# Use port 8000, or the next free one if another app has it.
is_free <- function(p) tryCatch({
  httpuv::stopServer(httpuv::startServer("127.0.0.1", p, list(call = function(req) NULL), quiet = TRUE))
  TRUE
}, error = function(e) FALSE)
port <- Find(is_free, 8000:8010)
if (is.null(port)) stop("Ports 8000 to 8010 are all in use. Close another app and try again.")

url <- paste0("http://127.0.0.1:", port)
api <- plumber::pr("backend/plumber.R", envir = new.env(parent = globalenv()))
api <- plumber::pr_set_docs(api, TRUE)
message("India House Price Predictor: ", url, "  (press Ctrl+C or Stop to quit)")
if (.Platform$OS.type == "windows" || interactive()) later::later(function() browseURL(url), 1)
plumber::pr_run(api, host = "127.0.0.1", port = port, quiet = TRUE)
