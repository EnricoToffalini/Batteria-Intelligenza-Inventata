required_paths <- c(
  "R/1_simula_campione.R",
  "R/2_norme_subtest.R",
  "R/3_indici_affidabilita.R",
  "R/draw.R",
  "R/build_booklets.R",
  "manual/_manuale.qmd",
  "manual/manuale.qmd",
  "sito/manuale.qmd",
  "manual/protocollo.qmd",
  "stampa/libretto_stimoli.pdf",
  "R/load_spec.R",
  "R/rebuild_all.R",
  "shiny/app.R",
  "agents/convenzioni.md",
  "LAVORI_STUDENTI.md",
  "agents/struttura.md",
  "agents/stile.md",
  "stampa/manuale.pdf",
  "stampa/protocollo.pdf",
  "sito/_quarto.yml",
  "docs/index.html",
  "docs/.nojekyll",
  "spec/battery.yml",
  "spec/schemas/battery.schema.json",
  "spec/schemas/subtest.schema.json"
)

missing_paths <- required_paths[!file.exists(file.path(root, required_paths))]
if (length(missing_paths) > 0L) {
  stop("Percorsi obbligatori mancanti: ", paste(missing_paths, collapse = ", "))
}

