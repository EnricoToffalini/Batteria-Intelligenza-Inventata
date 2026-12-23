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

# 2. Elenco delle sigle per le nuvolette: subtest, abilita, indici e QI dalla spec, il resto da sito/sigle.csv.
source(file.path(root, "R", "load_spec.R"))
spec <- read_bii_spec(root); b <- spec$battery
ruolo <- c(core = "subtest core", completion = "subtest di completamento", supplementary = "subtest supplementare")
voce <- function(nome, testo, dati = "") list(nome = nome, testo = testo, dati = dati)
somma <- function(x) paste(unlist(x), collapse = " + ")
sigle <- c(
  sapply(spec$subtests, function(s) voce(paste(s$id, "–", s$name), s$construct, paste0(s$domain, " · ", ruolo[[s$role]])), simplify = FALSE),
  sapply(names(b$domains), function(d) voce(paste(d, "–", b$domains[[d]]), "Abilità ampia del modello CHC.", paste("Subtest:", paste(names(Filter(function(s) s$domain == d, spec$subtests)), collapse = ", "))), simplify = FALSE),
  sapply(names(b$indices), function(i) voce(paste(i, "–", b$indices[[i]]$name), "Indice: media 100, deviazione standard 15.", somma(b$indices[[i]]$modes$complete)), simplify = FALSE),
  stats::setNames(lapply(b$quotients, function(q) voce(q$name, "Media 100, deviazione standard 15.", somma(q$components))), vapply(b$quotients, `[[`, "", "name")))
altre <- read.csv(file.path(root, "sito", "sigle.csv"), encoding = "UTF-8")
for (i in seq_len(nrow(altre))) sigle[[altre$sigla[i]]] <- voce(altre$nome[i], altre$spiegazione[i])
writeLines(paste0("<script>const SIGLE = ", jsonlite::toJSON(sigle, auto_unbox = TRUE), ";</script>"), file.path(root, "sito", "_sigle.html"), useBytes = TRUE)

# 3. Pagine.
if (system2(quarto, c("render", shQuote(file.path(root, "sito")), "--quiet")) != 0) stop("Composizione del sito non riuscita.")

# 4. PDF identici a quelli di stampa/, e .nojekyll perche GitHub serva i file cosi come sono.
unlink(file.path(docs, "stampa"), recursive = TRUE); dir.create(file.path(docs, "stampa"), recursive = TRUE)
copied <- file.copy(pdfs, file.path(docs, "stampa"))
if (!all(copied)) stop("PDF non copiati: ", paste(basename(pdfs)[!copied], collapse = ", "))
invisible(file.create(file.path(docs, ".nojekyll")))
message("[SITO] docs/index.html")
