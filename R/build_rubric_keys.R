#!/usr/bin/env Rscript

# Riscrive la tabella "Chiave rapida" nelle rubriche visive a partire dai CSV.
#   Rscript R/build_rubric_keys.R

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
columns <- list(
  MR = c("Ordine" = "order", "Item" = "item_id", "Risposta" = "correct_answer", "Famiglia" = "family", "Regola" = "rule"),
  RP = c("Ordine" = "order", "Item" = "item_id", "Risposta" = "correct_answer", "Famiglia" = "family"),
  MO = c("Ordine" = "order", "Item" = "item_id", "Figura" = "target", "Tasselli" = "n_tiles", "Secondi indicativi" = "soft_limit_seconds"),
  MP = c("Ordine" = "order", "Item" = "item_id", "Percorso più corto" = "route", "Tratti" = "route_length", "Tappe" = "via")
)
for (id in names(columns)) {
  items <- utils::read.csv(file.path(root, "items", "source", paste0(id, ".csv")), colClasses = "character", encoding = "UTF-8", na.strings = character())
  items <- items[items$item_type == "scored", columns[[id]]]
  table <- c(paste0("| ", paste(names(columns[[id]]), collapse = " | "), " |"),
             paste0("|", strrep("---|", ncol(items))),
             apply(items, 1, function(r) paste0("| ", paste(ifelse(nzchar(r), r, "—"), collapse = " | "), " |")))
  path <- file.path(root, "items", "rubrics", paste0(id, ".md"))
  lines <- readLines(path, encoding = "UTF-8", warn = FALSE)
  from <- match("<!-- chiave:inizio -->", lines); to <- match("<!-- chiave:fine -->", lines)
  if (anyNA(c(from, to))) stop(id, ": marcatori della chiave non trovati nella rubrica.")
  writeLines(enc2utf8(c(lines[1:from], "", unname(table), "", lines[to:length(lines)])), path, useBytes = TRUE)
  message("[CHIAVE] ", id)
}
