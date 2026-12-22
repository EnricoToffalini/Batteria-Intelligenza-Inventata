#!/usr/bin/env Rscript

# Disegna tutti i materiali stampabili a partire dai CSV di items/source/.
#
#   Rscript R/build_booklets.R                    tutti
#   Rscript R/build_booklets.R libretto_stimoli   uno solo
#
# Uscita: stampa/*.pdf (A4, stampare al 100%).

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
source(file.path(root, "R", "draw.R"))
OUT <- file.path(root, "stampa")
bank <- function(id) utils::read.csv(file.path(root, "items", "source", paste0(id, ".csv")), stringsAsFactors = FALSE, encoding = "UTF-8", colClasses = "character", na.strings = character())
# Piede e intestazione riprendono manual/stile.typ: grigio a sinistra, verde a
# destra, titolo verde con filetto sabbia. Gli stimoli restano in bianco e nero.
foot <- function(text, landscape = FALSE, title = "Libretto degli stimoli") {
  y <- if (landscape) 203 else 289
  label(15, y, paste0("BII · ", title, "   |   Uso didattico, non clinico."), 7, adj = c(0, .5), col = "grey35")
  label(if (landscape) 282 else 195, y, text, 8, adj = c(1, .5), col = BII_GREEN, font = 2)
}
head_sheet <- function(title, landscape = FALSE, key = FALSE, person = !key) {
  right <- if (landscape) 285 else 195; left <- if (landscape) 12 else 15
  label(left, 11, title, 14, font = 2, adj = c(0, .5), col = BII_GREEN)
  if (key) { graphics::rect(right - 46, 7.6, right, 14, col = BII_GREEN, border = NA); label(right - 23, 10.8, "Chiave: solo esaminatore", 8, font = 2, col = "white") }
  if (person) label(right, 11, "Codice ____________    Età ______", 10, adj = c(1, .5), col = "grey20")
  graphics::segments(left, 16, right, 16, col = BII_SAND, lwd = 1.6)
}
# Quarti di cerchio nei colori delle copertine: solo sui divisori.
quarter_tile <- function(x, y, u, corner, bg, fg) {
  graphics::rect(x, y, x + u, y + u, col = bg, border = bg, lwd = .4)
  cx <- x + if (corner %in% c(1, 4)) 0 else u; cy <- y + if (corner %in% c(1, 2)) 0 else u
  a <- seq(0, pi / 2, length.out = 60) + (corner - 1) * pi / 2
  graphics::polygon(c(cx, cx + u * cos(a)), c(cy, cy + u * sin(a)), col = fg, border = NA)
}
section <- function(id, title, note) {
  open_page()
  graphics::rect(0, 96, 210, 168, col = BII_GREEN, border = NA)
  tiles <- list(c(138, 96, 1), c(174, 96, 3), c(138, 132, 4), c(174, 132, 2))
  for (i in 1:4) quarter_tile(tiles[[i]][1], tiles[[i]][2], 36, tiles[[i]][3], c(BII_CREAM, BII_SAND, BII_SAND, BII_CREAM)[i], c(BII_SAND, BII_GREEN, BII_GREEN, BII_SAND)[i])
  label(20, 122, id, 44, font = 2, col = "white", adj = c(0, .5))
  label(20, 146, title, 19, col = "white", adj = c(0, .5))
  label(20, 182, note, 12, col = "grey25", adj = c(0, .5))
  foot(id)
}
stop_sign <- function(x, y, text) {
  a <- seq(22.5, 337.5, by = 45) * pi / 180
  graphics::polygon(x + 11 * cos(a), y + 11 * sin(a), col = "black", border = NA)
  label(x, y, "STOP", 12, font = 2, col = "white"); label(x, y + 18, text, 12)
}
option_boxes <- function(n, y, side, gap, draw) {
  x0 <- 105 - (n * side + (n - 1) * gap) / 2 + side / 2
  for (i in seq_len(n)) { x <- x0 + (i - 1) * (side + gap); draw(i, x, y); label(x, y + side / 2 + 7, LETTERS[i], 15, font = 2) }
}

page_MR <- function(it) {
  open_page()
  rows <- strsplit(strsplit(it$stimulus, "/", fixed = TRUE)[[1]], "|", fixed = TRUE)
  n <- length(rows); side <- if (n == 2) 46 else 38
  x0 <- 105 - n * side / 2; y0 <- 40 + if (n == 2) 12 else 0
  for (r in seq_len(n)) for (k in seq_len(n)) draw_cell(rows[[r]][k], x0 + (k - .5) * side, y0 + (r - .5) * side, side)
  option_boxes(5, 215, 32, 5, function(i, x, y) draw_cell(it[[paste0("option_", letters[i])]], x, y, 32))
  foot(it$item_id)
}
page_RR <- function(it) {
  open_page()
  parts <- it$prompt
  # A capo prima degli esempi: rende visibile la struttura della regola.
  parts <- gsub("(Applica la regola a:|Questi no:|Non la rispettano:|Quale rispetta|Quale gruppo|Quale figura|Di quale gruppo|In che ordine|Che cosa viene dopo\\?)", "\n \\1", parts)
  # La serie comincia su una riga nuova, cosi non si spezza.
  parts <- gsub("(Che cosa viene dopo\\?|che cosa viene dopo:) ", "\\1 \n ", parts)
  parts <- sub("^\n ", "", parts)
  y <- draw_mixed(parts, 25, 50, 160, 19, 2.1)
  y <- max(y + 18, 130)
  for (i in 1:4) {
    graphics::rect(25, y - 9, 185, y + 11, border = "grey60")
    label(33, y + 1, LETTERS[i], 16, font = 2)
    draw_mixed(it[[paste0("option_", letters[i])]], 48, y + 1, 135, 19)
    y <- y + 27
  }
  foot(it$item_id)
}
draw_rp <- function(code, family, x, y, box, stem = FALSE) {
  if (family == "solido") {
    p <- parse_cubes(code); draw_solid(p, x, y, box / 5)
  } else if (family == "vista" && stem) {
    q <- strsplit(code, ">", fixed = TRUE)[[1]]; draw_solid(heights_to_cubes(q[1]), x, y, box / 6, q[2])
  } else if (family == "vista") {
    g <- parse_grid(code)$m; u <- box / 5
    for (r in seq_len(nrow(g))) for (k in seq_len(ncol(g))) if (g[r, k]) graphics::rect(x + (k - 2.5) * u, y + (r - nrow(g) + .5) * u, x + (k - 1.5) * u, y + (r - nrow(g) + 1.5) * u, col = "grey92", lwd = BII_LWD)
    graphics::segments(x - 2 * u, y + 1.5 * u, x + 2 * u, y + 1.5 * u, lwd = 2.5)
  } else draw_flat(code, x, y, box / 5.2)
}
page_RP <- function(it) {
  open_page()
  label(105, 25, if (it$family == "vista") "Vista dalla parte della freccia" else "Uguale al modello, solo girata", 13, col = "grey30")
  graphics::rect(65, 40, 145, 120, lwd = 1.5)
  draw_rp(it$stimulus, it$family, 105, 80, if (it$family == "vista") 66 else 72, TRUE)
  for (i in 1:4) {
    x <- c(62, 148)[(i - 1) %% 2 + 1]; y <- c(165, 240)[(i - 1) %/% 2 + 1]
    graphics::rect(x - 32, y - 30, x + 32, y + 30, border = "grey60")
    draw_rp(it[[paste0("option_", letters[i])]], it$family, x, y, 58)
    label(x - 27, y - 24, LETTERS[i], 15, font = 2)
  }
  foot(it$item_id)
}
page_MO <- function(it, order) {
  open_page()
  n <- as.integer(sqrt(as.integer(it$n_tiles)))
  # Le linee fra i tasselli si vedono solo nei primi tre item.
  draw_mosaic(it$target, 105, 130, 120 / n, grid = order <= 3)
  label(105, 215, paste(it$n_tiles, "tasselli"), 13, col = "grey30")
  foot(it$item_id)
}
page_PG <- function() {
  open_page()
  for (r in 0:3) for (k in 0:3) graphics::rect(33 + k * 36, 70 + r * 36, 33 + (k + 1) * 36, 70 + (r + 1) * 36, lwd = 2.5)
  foot("PG · griglia")
}
page_DM <- function(d, study, key = FALSE) {
  open_page()
  if (key) head_sheet("DM – Disegni in Memoria", key = TRUE)
  if (study) {
    d <- d[d$role == "target", ]
    for (i in 1:8) draw_cell(d$code[i], c(62, 148)[(i - 1) %% 2 + 1], 55 + 60 * ((i - 1) %/% 2), 50, frame = FALSE)
    foot("DM · tavola di studio")
  } else {
    for (i in seq_len(16)) {
      p <- as.integer(d$board_position[i]) - 1L; x <- 37 + 45.5 * (p %% 4); y <- 60 + 57 * (p %/% 4)
      if (key && d$role[i] == "target") graphics::rect(x - 21.5, y - 21.5, x + 21.5, y + 28, col = "#e6f0ee", border = BII_GREEN, lwd = 1.5)
      draw_cell(d$code[i], x, y, 38); label(x, y + 24, p + 1, 11)
    }
    foot("DM · tavola di riconoscimento", title = if (key) "Griglie di correzione" else "Libretto degli stimoli")
  }
}

libretto_stimoli <- function() {
  pdf_open(file.path(OUT, "libretto_stimoli.pdf")); on.exit(grDevices::dev.off())
  open_page()
  cover <- file.path(root, "immagini", "copertina.png")
  if (file.exists(cover) && requireNamespace("png", quietly = TRUE)) {
    img <- png::readPNG(cover); w <- 210; h <- w * dim(img)[1] / dim(img)[2]
    if (h < 297) { h <- 297; w <- h * dim(img)[2] / dim(img)[1] }
    graphics::rasterImage(img, 105 - w / 2, 297, 105 + w / 2, 297 - h)
  }
  # Stessa composizione della copertina del manuale.
  label(22, 36, "BII", 62, font = 2, adj = c(0, .5), col = BII_GREEN)
  label(22, 57, "Batteria d'Intelligenza Inventata", 21, font = 2, adj = c(0, .5), col = BII_GREEN)
  graphics::segments(22, 65.5, 52, 65.5, col = BII_SAND, lwd = 4)
  label(22, 73, "Libretto degli stimoli", 15, adj = c(0, .5), col = BII_GREEN)
  label(22, 83, "Solo uso didattico. Non è uno strumento clinico; le norme sono simulate.", 9.5, adj = c(0, .5), col = "grey35")
  each <- function(id, f, ...) { d <- bank(id); for (i in seq_len(nrow(d))) f(d[i, ], ...) }
  section("MR", "Matrici di Regole", "Si indica una delle cinque figure in basso."); each("MR", page_MR)
  section("SP", "Significato delle Parole", "Figura di appoggio solo per la prima prova (SP-PR-01).")
  window <- file.path(root, "immagini", "SP_finestra.png")
  if (file.exists(window) && requireNamespace("png", quietly = TRUE)) { open_page(); graphics::rasterImage(png::readPNG(window), 40, 190, 170, 60); foot("SP-PR-01") }
  section("RR", "Ragionamento per Regole", "L'esaminatore legge la regola; la pagina resta visibile."); each("RR", page_RR)
  section("MO", "Mosaici", "Si copia la figura con i tasselli bicolore."); d <- bank("MO"); for (i in seq_len(nrow(d))) page_MO(d[i, ], i)
  section("RP", "Rotazioni e Prospettive", "Si indica una delle quattro figure in basso."); each("RP", page_RP)
  section("DM", "Disegni in Memoria: studio", "Due esposizioni di 35 secondi, con 5 secondi di pausa."); page_DM(bank("DM"), TRUE)
  section("DM", "Disegni in Memoria: riconoscimento", "Da mostrare 15 minuti dopo lo studio."); page_DM(bank("DM"), FALSE)
  section("PG", "Posizioni su Griglia", "L'esaminatore tocca le caselle senza nominarle."); page_PG()
}

cl_sheet <- function(d, key = FALSE) {
  open_page(TRUE)
  head_sheet("CL – Confronti Lampo", TRUE, key)
  label(12, 21.5, "Le due file di simboli sono identiche? Barra U se sono uguali, D se sono diverse.", 10, adj = c(0, .5))
  if (nrow(d) == 10) label(12, 29, "Prova", 11, font = 2, adj = c(0, .5), col = BII_GREEN)
  for (i in seq_len(nrow(d))) {
    k <- (i - 1) %/% 25; x <- 12 + k * 70; y <- 35 + ((i - 1) %% 25) * 6.6
    label(x + 5, y, i, 8, adj = c(1, .5), col = "grey40")
    for (s in 1:4) { draw_glyph(substr(d$left[i], s, s), x + 5 + s * 5, y, 1.9, 1.2); draw_glyph(substr(d$right[i], s, s), x + 28 + s * 5, y, 1.9, 1.2) }
    graphics::segments(x + 29.2, y - 2.6, x + 29.2, y + 2.6, col = "grey50")
    for (a in c("U", "D")) {
      hit <- key && d$key[i] == a; ax <- x + if (a == "U") 54 else 61
      if (hit) graphics::symbols(ax, y, circles = 2.8, inches = FALSE, add = TRUE, bg = "grey80")
      label(ax, y, a, 11, font = 2)
    }
    if (i %% 25 != 0) graphics::segments(x, y + 3.3, x + 65, y + 3.3, col = "grey85", lwd = .6)
  }
  if (nrow(d) == 10) stop_sign(148, 145, "Non girare il foglio finché non te lo dico.") else if (!key) label(285, 198.5, "FINE", 9, font = 2, adj = c(1, .5))
  foot("CL", TRUE, if (key) "Griglie di correzione" else "Foglio di risposta")
}
ss_sheet <- function(d, key = FALSE) {
  open_page()
  head_sheet("SS – Scansione Selettiva", key = key)
  label(15, 24, "Barra tutti i cerchi con la linea verticale:", 11, adj = c(0, .5)); draw_search_token("circle_vertical", 100, 24, 3.6)
  if (max(as.integer(d$row)) == 2) label(15, 35, "Prova", 11, font = 2, adj = c(0, .5), col = BII_GREEN)
  for (i in seq_len(nrow(d))) {
    x <- 27 + (as.integer(d$column[i]) - 1) * 17.3; y <- 44 + (as.integer(d$row[i]) - 1) * 12
    if (key && d$is_target[i] == "1") graphics::symbols(x, y, circles = 5.3, inches = FALSE, add = TRUE, bg = "grey80", fg = NA)
    draw_search_token(d$token[i], x, y, 3.6)
  }
  for (r in unique(as.integer(d$row))) label(13, 44 + (r - 1) * 12, r, 8, col = "grey50")
  if (max(as.integer(d$row)) == 2) stop_sign(105, 110, "Non girare il foglio finché non te lo dico.")
  foot("SS", title = if (key) "Griglie di correzione" else "Foglio di risposta")
}
mp_page <- function(it, solution = FALSE) {
  open_page()
  head_sheet("MP – Mappe e Percorsi", key = solution)
  # Il testo contiene solo caratteri comuni: basta l'a capo automatico.
  draw_mixed(it$prompt, 20, 28, 170, 15)
  n <- as.integer(substr(it$grid, 1, 1))
  draw_map(it, 105, 160, 150 / n, if (solution) strsplit(it$route, " ")[[1]])
  if (solution) label(105, 262, paste0("Percorso più corto: ", it$route, " (", it$route_length, " tratti)"), 10)
  foot(it$item_id, title = if (solution) "Griglie di correzione" else "Foglio di risposta")
}
foglio_CL <- function() { d <- bank("CL"); pdf_open(file.path(OUT, "foglio_CL.pdf"), TRUE); cl_sheet(d[d$item_type == "practice", ]); cl_sheet(d[d$item_type == "scored", ]); grDevices::dev.off() }
foglio_SS <- function() { d <- bank("SS"); pdf_open(file.path(OUT, "foglio_SS.pdf")); ss_sheet(d[d$item_type == "practice", ]); ss_sheet(d[d$item_type == "scored", ]); grDevices::dev.off() }
fogli_MP <- function() { d <- bank("MP"); pdf_open(file.path(OUT, "fogli_MP.pdf")); for (i in seq_len(nrow(d))) mp_page(d[i, ]); grDevices::dev.off() }
filler_F15_V <- function() {
  set.seed(15); pdf_open(file.path(OUT, "filler_F15_V.pdf")); open_page()
  head_sheet("F15-V – Riempitivo visivo (non si corregge)")
  label(15, 26, "Barra tutte le croci.", 11, adj = c(0, .5))
  tok <- sample(rep(c("croce", "pentagono", "esagono", "semicerchio"), length.out = 14 * 18))
  for (i in seq_along(tok)) draw_shape(tok[i], 20 + 13 * ((i - 1) %% 14), 42 + 13 * ((i - 1) %/% 14), 3.8, lwd = 1.3)
  foot("F15-V", title = "Foglio di risposta"); grDevices::dev.off()
}
tasselli_MO <- function() {
  pdf_open(file.path(OUT, "tasselli_MO.pdf"))
  sets <- list("16 tasselli divisi in diagonale" = rep("1", 16), "16 tasselli neri" = rep("N", 16), "16 tasselli bianchi" = rep("B", 16))
  for (s in names(sets)) {
    open_page(); head_sheet(paste("MO –", s), person = FALSE); label(15, 26, "Stampare su cartoncino al 100% e ritagliare.", 11, adj = c(0, .5))
    for (i in 1:16) draw_tile(sets[[s]][i], 25 + 40 * ((i - 1) %% 4), 45 + 40 * ((i - 1) %/% 4), 36, border = "grey40")
    graphics::segments(25, 230, 75, 230, lwd = 2); label(50, 236, "50 mm: controllare la scala", 9); foot("MO · tasselli", title = "Tasselli")
  }
  grDevices::dev.off()
}
griglie_correzione <- function() {
  d <- bank("SS"); pdf_open(file.path(OUT, "griglie_correzione.pdf"))
  ss_sheet(d[d$item_type == "scored", ], TRUE)
  m <- bank("MP"); for (i in seq_len(nrow(m))) mp_page(m[i, ], TRUE)
  q <- bank("DM"); page_DM(q, FALSE, TRUE)
  label(15, 26, paste0("Disegni studiati: ", paste(sort(as.integer(q$board_position[q$role == "target"])), collapse = ", "), "."), 11, adj = c(0, .5)); grDevices::dev.off()
  d <- bank("CL"); pdf_open(file.path(OUT, "griglia_correzione_CL.pdf"), TRUE); cl_sheet(d[d$item_type == "scored", ], TRUE); grDevices::dev.off()
}

BOOKLETS <- c("libretto_stimoli", "foglio_CL", "foglio_SS", "fogli_MP", "filler_F15_V", "tasselli_MO", "griglie_correzione")
if (sys.nframe() == 0L) {
  which_ones <- commandArgs(trailingOnly = TRUE)
  if (!length(which_ones)) which_ones <- BOOKLETS
  for (name in which_ones) { get(name)(); message("[STAMPA] ", name) }
}
