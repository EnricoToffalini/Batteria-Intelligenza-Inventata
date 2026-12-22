# Il sito in docs/ deve essere completo e allineato ai PDF, i collegamenti devono
# portare a qualcosa e i colori devono essere gli stessi ovunque.
check <- function(ok, ...) if (!isTRUE(ok)) stop(..., call. = FALSE)
read <- function(f) paste(readLines(file.path(root, f), encoding = "UTF-8", warn = FALSE), collapse = "\n")
found <- function(pattern, x) regmatches(x, gregexpr(pattern, x, perl = TRUE))[[1]]

# --- PDF pubblicati uguali a quelli di stampa/ --------------------------------
pdfs <- list.files(file.path(root, "stampa"), "\\.pdf$")
check(setequal(pdfs, list.files(file.path(root, "docs", "stampa"))), "docs/stampa/ e stampa/ hanno file diversi: lanciare R/build_site.R.")
same <- tools::md5sum(file.path(root, "stampa", pdfs)) == tools::md5sum(file.path(root, "docs", "stampa", pdfs))
check(all(same), "PDF del sito non aggiornati: ", paste(pdfs[!same], collapse = ", "), ". Lanciare R/build_site.R.")

# --- collegamenti delle pagine --------------------------------------------------
source_pages <- sub("\\.qmd$", ".html", list.files(file.path(root, "sito"), "\\.qmd$"))
pages <- list.files(file.path(root, "docs"), "\\.html$")
check(setequal(source_pages, pages), "Le pagine in docs/ non corrispondono a quelle in sito/.")
repo <- "https://github.com/EnricoToffalini/BII-Batteria-Intelligenza-Inventata/(blob|tree)/main/"
for (p in pages) {
  links <- unique(found("(?<=(href|src)=\")[^\"]+", read(file.path("docs", p))))
  on_github <- sub(repo, "", grep(repo, links, value = TRUE))
  missing <- on_github[!file.exists(file.path(root, on_github))]
  local <- sub("[?#].*$", "", links[!grepl("^([a-z]+:|//|#)", links)]); local <- local[nzchar(local)]
  missing <- c(missing, local[!file.exists(file.path(root, "docs", local))])
  check(!length(missing), "docs/", p, ": collegamenti senza destinazione: ", paste(missing, collapse = ", "))
}

# --- collegamenti nei documenti (l'archivio e il registro storico no) -------------
docs <- c(list.files(root, "\\.md$"), file.path("agents", list.files(file.path(root, "agents"), "\\.md$", recursive = TRUE)),
  "items/README.md", "items/ITEM_SCHEMA.md", "items/PROVENANCE.md", "data/README.md")
for (d in docs) {
  links <- sub("#.*$", "", found("(?<=\\]\\()[^)#][^)]*", read(d))); links <- links[!grepl("^[a-z]+:", links) & nzchar(links)]
  missing <- links[!file.exists(file.path(root, dirname(d), links))]
  check(!length(missing), d, ": collegamenti senza destinazione: ", paste(missing, collapse = ", "))
}
# I percorsi scritti fra apici inversi nelle istruzioni devono esistere.
for (d in setdiff(grep("decisions/|CHANGELOG", docs, value = TRUE, invert = TRUE), "items/PROVENANCE.md")) {
  paths <- found("(?<=`)(R|agents|items|spec|manual|sito|stampa|data|norms_BII|shiny|tests|immagini)/[A-Za-z0-9_./-]+(?=`)", read(d))
  missing <- setdiff(paths[!file.exists(file.path(root, sub("/$", "", paths)))], "data/collected/")
  check(!length(missing), d, ": percorsi inesistenti: ", paste(missing, collapse = ", "))
}

# --- stessi colori ovunque --------------------------------------------------------
for (f in c("manual/stile.typ", "R/draw.R", "sito/stile.scss", "shiny/app.R")) for (colour in c("#0b5c55", "#dcbb90", "#f8f3ea")) check(grepl(colour, read(f), fixed = TRUE), f, ": manca il colore ", colour, " (vedi agents/stile.md).")
