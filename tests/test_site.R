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

# --- manuale a schermo: stesso testo del PDF, con le ancore usate dalle altre pagine --
manual_page <- read("docs/manuale.html")
for (f in c("manual/manuale.qmd", "sito/manuale.qmd")) check(grepl("_manuale.qmd >}}", read(f), fixed = TRUE), f, " deve includere manual/_manuale.qmd: il testo e uno solo.")
anchors <- found("(?<=manuale\\.html#)[A-Za-z_-]+", paste(vapply(file.path("docs", pages), read, ""), collapse = " "))
missing <- Filter(function(a) !grepl(paste0("id=\"", a, "\""), manual_page, fixed = TRUE), unique(anchors))
check(length(anchors) > 0 && !length(missing), "docs/manuale.html: ancore mancanti: ", paste(missing, collapse = ", "))
chapters <- sub("^# ", "", grep("^# [^{]*$", strsplit(gsub("(?s)```.*?```|<!--.*?-->", "", read("manual/_manuale.qmd"), perl = TRUE), "\n")[[1]], value = TRUE))
plain <- gsub("&#39;|’", "'", manual_page)
for (k in chapters) check(grepl(k, plain, fixed = TRUE), "docs/manuale.html: manca il capitolo «", k, "». Lanciare R/build_site.R.")
check(!grepl("#(block|text|table)\\(", manual_page), "docs/manuale.html contiene codice Typst.")

# SS e solo il subtest: il punteggio standard si scrive PStd, ovunque lo si legga.
for (f in c("manual/_manuale.qmd", "manual/protocollo.qmd", "shiny/app.R")) check(!grepl("(?i)standard\\w*\\W{1,6}SS\\b|\\(SS,|\"SS\", *\"(P|IC)", read(f), perl = TRUE), f, ": il punteggio standard si abbrevia PStd, non SS.")

# --- versione dalla spec, contributori aggiornati ----------------------------------
version <- yaml::read_yaml(file.path(root, "spec", "battery.yml"))$version
check(grepl(paste0("Versione ", version, ","), read("docs/index.html"), fixed = TRUE), "docs/index.html non riporta la versione ", version, ". Lanciare R/build_site.R.")
cover <- gsub("\\s+", " ", pdftools::pdf_text(file.path(root, "stampa", "manuale.pdf"))[1])
check(grepl(paste0("Versione ", version, ","), cover, fixed = TRUE), "La copertina del manuale non riporta la versione ", version, ". Lanciare R/build_manual.R.")
people <- found("(?m)(?<=^\\| \\*\\*)[^*]+", read("CONTRIBUTORI.md"))
absent <- people[!vapply(people, grepl, TRUE, x = read("docs/contributori.html"), fixed = TRUE)]
check(length(people) > 0 && !length(absent), "docs/contributori.html: mancano ", paste(absent, collapse = ", "), ". Lanciare R/build_site.R.")

# --- nuvolette: ogni subtest, abilita, indice e QI ha la sua voce ------------------
source(file.path(root, "R", "load_spec.R"), local = TRUE)
battery <- read_bii_spec(root)$battery
sigle <- jsonlite::fromJSON(sub(";</script>.*", "", sub("(?s).*const SIGLE = ", "", manual_page, perl = TRUE)))
wanted <- c(unlist(battery$subtest_order), names(battery$domains), names(battery$indices), vapply(battery$quotients, `[[`, "", "name"), "PP", "PStd")
check(!length(setdiff(wanted, names(sigle))), "Nuvolette mancanti: ", paste(setdiff(wanted, names(sigle)), collapse = ", "))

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
