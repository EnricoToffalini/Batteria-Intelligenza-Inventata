#!/usr/bin/env Rscript

# Compone manuale e protocollo in PDF (serve Quarto).
#   Rscript R/build_manual.R              tutti e due, insieme
#   Rscript R/build_manual.R protocollo   uno solo

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
quarto <- Sys.which("quarto")
if (!nzchar(quarto)) stop("Quarto non trovato: installarlo da https://quarto.org.")
wanted <- commandArgs(trailingOnly = TRUE)
if (!length(wanted)) wanted <- c("manuale", "protocollo")
fig <- file.path(root, "manual", c("_fig", "_fig_protocollo"))
unlink(fig, recursive = TRUE)

render <- function(name, root, quarto) {
  out <- suppressWarnings(system2(quarto, c("render", shQuote(file.path(root, "manual", paste0(name, ".qmd")))), stdout = TRUE, stderr = TRUE))
  if (!is.null(attr(out, "status"))) return(paste(utils::tail(out, 15), collapse = "\n"))
  made <- file.path(root, "manual", paste0(name, ".pdf"))
  if (!file.copy(made, file.path(root, "stampa"), overwrite = TRUE)) return("PDF non copiato in stampa/: e aperto in un altro programma?")
  file.remove(made); ""
}
cl <- parallel::makeCluster(length(wanted))
problems <- parallel::parSapply(cl, wanted, render, root = root, quarto = quarto)
parallel::stopCluster(cl)
unlink(fig, recursive = TRUE)
if (any(nzchar(problems))) stop("Composizione non riuscita.\n", paste(names(problems), problems, sep = ": ", collapse = "\n"))
message("[PDF] ", paste0("stampa/", wanted, ".pdf", collapse = ", "))
