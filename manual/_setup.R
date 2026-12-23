# Funzioni comuni a manuale.qmd, protocollo.qmd e alle pagine del sito. Le pagine
# del sito passano da sito/_sito.R, che mette WEB a TRUE e riscrive in HTML tab(),
# figura(), avviso(), scheda(), appendice(), file_pdf() e chiave_mosaici().
if (!exists("WEB")) WEB <- FALSE
options(OutDec = ",", knitr.kable.NA = "")
root <- normalizePath("..", winslash = "/")
source(file.path(root, "R", "load_spec.R"))
spec <- read_bii_spec(root)
ids <- unlist(spec$battery$subtest_order)
norm <- function(f) read.csv(file.path(root, "norms_BII", f), check.names = FALSE, encoding = "UTF-8")
bank <- function(id) read.csv(file.path(root, "items", "source", paste0(id, ".csv")), colClasses = "character", encoding = "UTF-8", na.strings = character())
name_of <- function(id) vapply(id, function(i) if (i %in% ids) spec$subtests[[i]]$name else c(spec$battery$indices, spec$battery$quotients)[[i]]$name, "")
source(file.path(root, "manual", "_figure.R"))
ruolo <- c(core = "core", completion = "completamento", supplementary = "supplementare")
typ <- function(...) cat("\n```{=typst}\n", ..., "\n```\n\n", sep = "")
# ty() segna una cella che contiene gia codice Typst.
ty <- function(x) paste0("\u0001", x)
esc <- function(x) { x <- as.character(x); x[is.na(x) | x == "NA"] <- ""; own <- startsWith(x, "\u0001"); y <- gsub("([\\\\#$*_`<>@~\\[\\]])", "\\\\\\1", x, perl = TRUE); y <- gsub("//", "/\\/", y, fixed = TRUE); ifelse(own, sub("\u0001", "", x), y) }
# Tabella Typst: intestazione ripetuta a ogni pagina, righe mai spezzate.
typ_table <- function(df, widths = NULL, align = NULL, size = 10, header = names(df), pad = 3, whole = FALSE, title = "", gruppi = NULL) {
  if (is.null(widths)) widths <- rep("auto", ncol(df))
  if (is.null(align)) align <- ifelse(vapply(df, is.numeric, TRUE), "right", "left")
  num <- function(v) format(v, decimal.mark = "."); testata <- if (size > 9) round(.9 * size, 1) else min(8, size)
  cells <- vapply(df, function(v) esc(if (is.numeric(v)) format(v, trim = TRUE) else v), character(nrow(df)))
  rows <- apply(matrix(cells, ncol = ncol(df)), 1, function(r) paste0("[", r, "]", collapse = ", "))
  typ("#block(width: 100%, breakable: ", if (whole) "false" else "true", ")[\n",
    if (nzchar(title)) paste0("#block(above: 0.4em, below: 0.6em, sticky: true, text(font: bastoni, size: 11pt, fill: verde, weight: \"bold\")[", esc(title), "])\n"),
    "#show table: set text(size: ", num(size), "pt)\n#show table.cell.where(y: 0): set text(size: ", num(testata), "pt)\n",
    "#table(columns: (", paste(widths, collapse = ", "), ",), align: (", paste(paste(align, "+ horizon"), collapse = ", "), ",), inset: (x: ", if (ncol(df) > 9) "2pt" else "4pt", ", y: ", num(pad), "pt),\n",
    # gruppi: una riga sopra l'intestazione; la prima voce copre la prima colonna, le altre tre colonne ciascuna.
    "table.header(", if (length(gruppi)) paste0(paste0("table.cell(colspan: ", c(1, rep(3, length(gruppi) - 1)), ", align: center, fill: rgb(\"#e6f0ee\"))[#text(font: bastoni, fill: verde, weight: \"bold\", size: ", num(testata), "pt)[", esc(gruppi), "]]", collapse = ", "), ", "), paste0("[", esc(header), "]", collapse = ", "), "),\n", paste(rows, collapse = ",\n"), ",\ntable.hline())]")
}
# Tabella del manuale. richiudi vale solo per il sito: la tabella sta in una voce da aprire.
tab <- function(..., pad = 3.4, richiudi = FALSE) typ_table(..., pad = pad)
# alt descrive la figura a chi non la vede: serve al sito.
figura <- function(path, testo, width = "100%", alt = "") typ("#block(breakable: false, width: 100%)[#align(center, image(\"", path, "\", width: ", width, "))\n#didascalia[", esc(testo), "]]")
avviso <- function(titolo, testo) typ("#avviso(\"", titolo, "\")[", gsub("**", "*", testo, fixed = TRUE), "]")
appendice <- function(titolo, id) typ("#heading(level: 1, numbering: none)[", titolo, "]")
file_pdf <- function(x) x
chiave_mosaici <- function() {
  b <- bank("MO"); b <- b[b$item_type == "scored", ]
  typ("#block(breakable: false)[#grid(columns: (1fr,) * 4, row-gutter: 12pt, align: center, ", paste0("[#image(\"", mapply(mosaic_svg, b$target, seq_len(nrow(b))), "\", width: 2.5cm)#v(-0.5em)*", seq_len(nrow(b)), "* #text(size: 9.5pt, fill: grigio)[", b$n_tiles, " tasselli]]", collapse = ", "), ")]")
}

# --- dal repository alla stampa ----------------------------------------------
# I file Markdown servono anche a chi lavora al computer: citano CSV, script e
# nomi di colonne. Sulla carta si toglie cio che e solo tecnico e si usano i
# termini del protocollo.
parole <- c("administered" = "somministrato", "omitted" = "omesso (OM)", "below_basal" = "sotto basale (SB)", "above_ceiling" = "sopra ceiling (SC)", "external_missing" = "mancante (ME)", "invalidated" = "invalidato (IN)",
  "not_administered" = "non somministrato", "correct" = "corretto", "incorrect" = "errato", "recall" = "richiamo", "recognition" = "riconoscimento", "hits" = "bersagli", "false_alarms" = "falsi allarmi", "omissions" = "omissioni", "errors" = "errori",
  "notes" = "osservazioni", "response" = "risposta", "delay_minutes" = "ritardo", "actual_time_minutes" = "tempo effettivo", "item_score" = "punti", "warnings" = "avvisi", "F15_V" = "F15-V", "F15_A" = "F15-A", "completion" = "di completamento",
  "recall = correct" = "richiamo corretto", "recall = incorrect" = "richiamo errato", "recall = omitted" = "richiamo omesso")
per_stampa <- function(x) {
  t <- paste(x, collapse = "\n")
  t <- gsub("(?s)```r\n.*?```\n?", "", t, perl = TRUE)
  t <- gsub("(?m)^[^\n]*(record form|elenco degli item in|la fonte è\n?) `[^\n]*\n", "", t, perl = TRUE, ignore.case = TRUE)
  # Tabella delle durate: le stesse cifre stanno nelle schede.
  t <- gsub("(?s)Durate previste dalla spec.*?(?=\n## )", "", t, perl = TRUE)
  t <- gsub("(?s)```\n +A +B.*?```", "GRIGLIA_SIGLE", t, perl = TRUE)
  sub_all <- rbind(
    c("con `route_type: adaptive_items`", "adattivo per item"), c("[Tt]rascrivere in\\s+`response`", "Trascrivere"), c("la risposta in `response`", "la risposta"), c("(,)? ?in\\s+`(delay_minutes|actual_time_minutes|response)`", "\\1"), c("in\\s+`notes`", "nelle osservazioni"),
    c(" nei `warnings`", ""), c(" \\(`[a-z_]+`\\)", ""), c("`recognition =\\s+correct` o `incorrect`", "riconoscimento corretto o errato"), c("si registra `recognition =\\s+not_administered`", "il riconoscimento non si somministra"),
    c("La logica è nella spec[^\\n]*", ""), c("> La tabella qui sopra è[^\\n]*\\n>[^\\n]*\\n", ""), c("category_exclusion", "intruso"), c("part_whole", "parte e tutto"), c("analogy_function", "analogia"), c("\\| function \\|", "| funzione |"), c("\\| opposition \\|", "| opposizione |"), c("\\| development \\|", "| sviluppo |"), c("figura_", "figura "),
    c("series_completion", "completamento di serie"), c("rule_transformation", "trasformazione"), c("constraint_ordering", "ordinamento con vincoli"), c("rule_induction", "scoperta della regola"), c("conditional_rule", "regola condizionale"),
    c("`stampa/(filler_)?F15_V.pdf`", "foglio F15-V"), c("`stampa/filler_F15_V.pdf`", "foglio F15-V"), c("`stampa/(foglio|fogli)_([A-Z]+).pdf`", "\\1 \\2"),
    c("`stampa/tasselli_MO.pdf`", "foglio dei tasselli"), c("`stampa/griglie_correzione.pdf`", "griglie di correzione"), c("`stampa/griglia_correzione_CL.pdf`", "griglia di correzione CL"),
    c("`items/rubrics/[A-Za-z_]+\\.md`", "Appendice C"), c("scrivere\\s+`1`\\s+(nella\\s+colonna|in)\\s+`query_used`(\\s+del\\s+modulo)?", "segnare Q accanto alla risposta"),
    c("Primo item scored", "Primo item"), c("item\\s+scored", "item a punteggio"), c("scoring", "punteggio"), c("(l|L)o\\s+(?:> )?scorer", "\\1a Shiny"), c("\\bcue\\b", "prima parola"), c("soltanto il prima", "soltanto la prima"), c("previste dalla spec", "previste"), c("Range grezzo", "Punteggio grezzo"), c("range grezzo", "punteggio grezzo"))
  for (i in seq_len(nrow(sub_all))) t <- gsub(sub_all[i, 1], sub_all[i, 2], t, perl = TRUE)
  for (p in names(parole)) t <- gsub(paste0("`", p, "`"), parole[[p]], t, fixed = TRUE)
  # Un termine che apre la frase vuole la maiuscola.
  t <- gsub("((?:^|\n\n|[.] |[.]\n))(o|m|i|n)(messo|ancante|nvalidato|on somministrato)", "\\1\\U\\2\\E\\3", t, perl = TRUE)
  # Le frasi che restano legate a file o script si tolgono intere.
  tecnico <- "`[^`]*(items/|spec/|R/|tests/|data/|stampa/|Rscript|record_|scoring\\.|_target|_allowed)[^`]*`|convenzione v0|dalla v0|dalla root|CSV"
  blocks <- strsplit(t, "\n[ \t]*\n+")[[1]]
  blocks <- blocks[!grepl("^`?(warnings|avvisi)`? segnala|age_months", blocks)]
  blocks <- vapply(blocks, function(b) {
    if (!grepl(tecnico, b) || grepl("^\\s*(\\||```|#)", b)) return(b)
    if (grepl("^\\s*[-*] ", b)) { li <- strsplit(b, "\n(?=[-*] )", perl = TRUE)[[1]]; return(paste(li[!grepl(tecnico, li)], collapse = "\n")) }
    f <- strsplit(b, "(?<=[.])\\s+(?=[A-ZÈ`*«])", perl = TRUE)[[1]]; paste(f[!grepl(tecnico, f)], collapse = " ")
  }, "")
  strsplit(paste(blocks[nzchar(trimws(blocks))], collapse = "\n\n"), "\n")[[1]]
}
# Pandoc divide le colonne in base ai trattini della riga di separazione: li si
# rende proporzionali al testo, cosi le colonne lunghe hanno piu spazio.
tabelle_larghe <- function(x) {
  for (k in grep("^\\|[-:| ]+\\|$", x)) {
    last <- k; while (last < length(x) && grepl("^\\|", x[last + 1])) last <- last + 1
    cells <- strsplit(sub("^\\|", "", x[c(k - 1, if (last > k) (k + 1):last)]), "|", fixed = TRUE); n <- length(cells[[1]])
    long <- vapply(seq_len(n), function(j) max(vapply(cells, function(v) { t <- trimws(v[j]); max(if (grepl("^[A-Z]{2}-(SC|PR)", t)) 14 else 0, nchar(strsplit(paste0(t, " "), " ")[[1]]) + 1, min(nchar(t), 60), na.rm = TRUE) }, 0)), 0)
    x[k] <- paste0("|", paste(strrep("-", pmax(long, 5) + 2), collapse = "|"), "|")
  }
  x
}
# Una tabella corta non si divide fra due pagine.
tabelle_intere <- function(x, max_rows = 24) {
  is_row <- grepl("^\\|", x); run <- rle(is_row); end <- cumsum(run$lengths); start <- end - run$lengths + 1
  for (k in rev(which(run$values & run$lengths <= max_rows))) x <- append(append(x, c("", "```{=typst}", "]", "```", ""), end[k]), c("", "```{=typst}", "#block(breakable: false, width: 100%)[", "```", ""), start[k] - 1)
  x
}
# Toglie intere sezioni che riguardano solo chi sviluppa la batteria.
senza_sezioni <- function(x, titles) { h <- grep("^#+ ", x); for (k in rev(h[grepl(titles, x[h])])) { lev <- nchar(sub("^(#+) .*", "\\1", x[k])); after <- h[h > k & nchar(sub("^(#+) .*", "\\1", x[h])) <= lev]; x <- x[-(k:(if (length(after)) min(after) - 1 else length(x)))]; h <- grep("^#+ ", x) }; x }
leggi_md <- function(path) {
  x <- readLines(file.path(root, path), encoding = "UTF-8", warn = FALSE)
  x <- x[!grepl("^<!--", x)]
  x <- per_stampa(senza_sezioni(x, "^## (Limiti dichiarati|Vincoli rispettati|Due item che meritano|Item più esposti|Note sui distrattori|Come sono costruiti|Perché tre compiti)"))
  x <- gsub("\\[([^]]+)\\]\\((#|[^)h])[^)]*\\)", "\\1", x)
  x <- gsub(" — ", " – ", x, fixed = TRUE)
  x[x == "GRIGLIA_SIGLE"] <- if (WEB) paste0("![](", labelled_grid_svg(), "){width=170px fig-alt=\"Griglia 4 per 4: colonne da A a D, righe da 1 a 4\"}") else paste0("```{=typst}\n#align(center, image(\"", labelled_grid_svg(), "\", width: 4.2cm))\n```")
  if (WEB) return(tabelle_larghe(unlist(strsplit(paste(x, collapse = "\n"), "\n"))))
  tabelle_intere(tabelle_larghe(unlist(strsplit(paste(x, collapse = "\n"), "\n"))))
}
# Quarto chiude in un riquadro i titoli {.unnumbered}, e li un salto pagina non e
# ammesso: i titoli di secondo livello senza numero si scrivono in Typst.
# Nel sito basta la classe, e id e l'ancora a cui puntano gli altri collegamenti.
scala_titoli <- function(x, shift, plain = FALSE, id = "") {
  h <- grepl("^#+ ", x) & cumsum(grepl("^```", x)) %% 2 == 0; x[h] <- paste0(strrep("#", shift), x[h])
  if (plain && WEB) { two <- h & grepl("^## ", x); x[two] <- paste0(x[two], " {.unnumbered", if (nzchar(id)) paste0(" #", id), "}") }
  if (plain && !WEB) { two <- h & grepl("^## ", x); x[two] <- paste0("\n```{=typst}\n#heading(level: 2, numbering: none)[", esc(sub("^## ", "", x[two])), "]\n```\n") }
  x
}

# Righe della scheda di un subtest, comuni al manuale e al sito.
dati_scheda <- function(id) {
  st <- spec$subtests[[id]]; tm <- st$timing; num <- function(v) sub(".", ",", paste(unique(unlist(v)), collapse = "–"), fixed = TRUE)
  tempo <- if (!is.null(tm$planned_minutes)) paste(num(tm$planned_minutes), "minuti") else if (!is.null(tm$fixed_minutes)) paste(num(tm$fixed_minutes), "minuti, tempo fisso") else paste0("studio ", num(tm$study_minutes), ", intervallo ", tm$retention_minutes, ", recupero ", num(tm$retrieval_minutes), " minuti")
  c("Misura" = st$construct, "Dominio" = st$domain, "Ruolo" = ruolo[[st$role]], "Grezzo" = paste0("0–", st$scoring$raw_max), "Durata" = tempo)
}
nota_esempio <- function(id) if (id %in% c("MO", "DM", "PG", "CR")) "Esempio illustrativo" else "Esempio: item di prova"
scheda <- function(id) {
  b <- if (id %in% c("CL", "SS", "DM")) NULL else bank(id)
  voce <- c(SP = "«Che cosa significa *acqua*?»", RS = "«Scarpa sta a piede come guanto sta a…»\n\nmano · testa · gamba · collo", SM = "1 – 9 → *9 – 1*\n\n(a ritroso)", CR = "treno … foglia\n\n#text(size: 9.5pt)[poi, dopo 15 minuti:]\n\ntreno … *?*")
  if (id == "SP") voce["SP"] <- paste0("«", esc(b$prompt[1]), "»")
  voce[c("CS", "QS")] <- vapply(c("CS", "QS"), function(i) paste0("«", esc(bank(i)$prompt[1]), "»"), "")
  es <- if (id %in% names(voce)) paste0("[#block(height: 2.7cm, width: 100%, align(center + horizon, text(size: 11.5pt, style: \"italic\")[", voce[[id]], "]))]") else paste0("image(\"", example_svg(id), "\", width: 100%)")
  dati <- dati_scheda(id)
  typ("#scheda(dati: (", paste0("(\"", names(dati), "\", [", esc(dati), "])", collapse = ", "), "), esempio: ", es, ", nota: \"", nota_esempio(id), "\")")
}
# Le tabelle dei punti di partenza (eta | primo item) si girano: una colonna per
# eta occupa meta dello spazio.
partenze_in_riga <- function(x) {
  for (k in rev(grep("^\\| *Età *\\|", x))) {
    last <- k; while (last < length(x) && grepl("^\\|", x[last + 1])) last <- last + 1
    cells <- lapply(strsplit(sub("^\\|", "", x[c(k, (k + 2):last)]), "|", fixed = TRUE), trimws)
    row <- function(j) paste0("| ", paste(vapply(cells, `[`, "", j), collapse = " | "), " |")
    x <- append(x[-(k:last)], c(row(1), paste0("|", strrep("---|", length(cells))), row(2)), k - 1)
  }
  x
}
# Capitolo Somministrazione: una scheda in testa a ogni subtest, che comincia
# sempre su una pagina nuova.
stampa_somministrazione <- function() {
  x <- partenze_in_riga(leggi_md("manual/ADMINISTRATION.md")); x <- x[-(1:grep("^# ", x)[1])]
  top <- grep("^# ", x); part <- function(i) x[i[1]:i[2]]
  cat("\n\n", paste(scala_titoli(x[1:(top[1] - 1)], 0), collapse = "\n"), "\n\n", sep = "")
  for (k in seq_along(top)) {
    s <- part(c(top[k], c(top, length(x) + 1)[k + 1] - 1)); id <- sub("^# ([A-Z]+) .*", "\\1", s[1])
    typ("#pagebreak(weak: true)"); cat("\n", scala_titoli(s[1], 1), " {#somm-", id, "}\n\n", sep = ""); scheda(id)
    if (WEB) s <- gsub("(?<!\\[)Appendice C", paste0("[Appendice C](#corr-", if (id %in% c("CL", "SS", "DM")) "tempo_e_memoria" else id, ")"), s, perl = TRUE)
    cat("\n", paste(scala_titoli(s[-1], 1), collapse = "\n"), "\n\n", sep = "")
  }
}
