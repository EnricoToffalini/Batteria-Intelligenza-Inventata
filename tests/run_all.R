#!/usr/bin/env Rscript

# Esegue tutti i test, ciascuno in un processo separato (4 alla volta).
#
#   Rscript tests/run_all.R            tutti
#   Rscript tests/run_all.R spec norm  solo i file il cui nome contiene "spec" o "norm"

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
wanted <- commandArgs(trailingOnly = TRUE)
files <- sort(list.files(file.path(root, "tests"), "^test_.*\\.R$", full.names = TRUE))
if (length(wanted)) files <- files[grepl(paste(wanted, collapse = "|"), basename(files))]
if (!length(files)) stop("Nessun file di test corrispondente in tests/.")

run_test <- function(path, root) {
  code <- sprintf("options(warn = 2); root <- '%s'; e <- new.env(parent = baseenv()); assign('root', root, envir = e); source('%s', local = e, encoding = 'UTF-8')", root, path)
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", "-e", shQuote(code)), stdout = TRUE, stderr = TRUE))
  status <- attr(out, "status")
  list(ok = is.null(status) || status == 0L, out = out)
}
cl <- parallel::makeCluster(min(4L, length(files)))
results <- parallel::parLapplyLB(cl, files, run_test, root = root, chunk.size = 1)
parallel::stopCluster(cl)

ok <- vapply(results, `[[`, logical(1), "ok")
for (i in seq_along(files)) {
  message(if (ok[i]) "[OK]    " else "[ERRORE] ", basename(files[i]))
  if (!ok[i]) message(paste("        ", utils::tail(results[[i]]$out, 6), collapse = "\n"))
}
if (any(!ok)) stop(sum(!ok), " file di test su ", length(files), " non superati.", call. = FALSE)
message("[OK] ", length(files), " file di test superati.")
