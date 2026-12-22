#!/usr/bin/env Rscript

# Compone il sito in docs/ (servono Quarto e il pacchetto pdftools).
#   Rscript R/build_site.R
#
# docs/ e tutta generata: le pagine si modificano in sito/, i PDF nelle loro fonti.
# GitHub Pages: Settings > Pages > Deploy from a branch > main, cartella /docs.

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
quarto <- Sys.which("quarto")
if (!nzchar(quarto)) stop("Quarto non trovato: installarlo da https://quarto.org.")
if (!requireNamespace("pdftools", quietly = TRUE)) stop("Serve il pacchetto pdftools: install.packages('pdftools').")
fig <- file.path(root, "sito", "fig"); docs <- file.path(root, "docs")
pdfs <- list.files(file.path(root, "stampa"), "\\.pdf$", full.names = TRUE)
dir.create(fig, showWarnings = FALSE)

# 1. Miniatura di una pagina di ogni PDF: la prima, salvo dove la seconda dice di piu.
thumbnail <- function(f, fig) {
  page <- c(foglio_CL = 2, foglio_SS = 2, fogli_MP = 5); name <- sub("\\.pdf$", "", basename(f))
  image <- pdftools::pdf_render_page(f, page = if (name %in% names(page)) page[[name]] else 1, dpi = 60, numeric = TRUE)
  png::writePNG(image, file.path(fig, paste0("pagina_", name, ".png")))
}
cl <- parallel::makeCluster(4)
invisible(parallel::parLapplyLB(cl, pdfs, thumbnail, fig = fig))
parallel::stopCluster(cl)

# 2. Pagine.
if (system2(quarto, c("render", shQuote(file.path(root, "sito")), "--quiet")) != 0) stop("Composizione del sito non riuscita.")

# 3. PDF identici a quelli di stampa/, e .nojekyll perche GitHub serva i file cosi come sono.
unlink(file.path(docs, "stampa"), recursive = TRUE); dir.create(file.path(docs, "stampa"), recursive = TRUE)
copied <- file.copy(pdfs, file.path(docs, "stampa"))
if (!all(copied)) stop("PDF non copiati: ", paste(basename(pdfs)[!copied], collapse = ", "))
invisible(file.create(file.path(docs, ".nojekyll")))
message("[SITO] docs/index.html")
