# Figure del manuale, del protocollo e del sito. Disegnano gli stessi codici dei
# libretti, in piccolo. I file SVG finiscono nella cartella FIG: manual/_fig/ per
# il manuale (build_manual.R la svuota), sito/fig/ per il sito.
if (!exists("FIG")) FIG <- "_fig"
source(file.path(root, "R", "draw.R"))
# Dal costruttore dei libretti serve solo il disegno di RP.
libretti <- new.env()
local({ old <- setwd(root); on.exit(setwd(old)); source(file.path("R", "build_booklets.R"), local = libretti) })
dir.create(FIG, showWarnings = FALSE)
for (f in list.files(file.path(root, "immagini"), "png$", full.names = TRUE)) file.copy(f, FIG, overwrite = TRUE)
C_G <- "#00806f"; C_DOM <- "#c07a2c"; C_REST <- "#d9d9d6"; INK <- "#333333"

svg_mm <- function(name, w, h, draw, page = TRUE) {
  path <- file.path(FIG, paste0(name, ".svg"))
  grDevices::svg(path, w / 25.4, h / 25.4); on.exit(grDevices::dev.off())
  if (page) { graphics::par(mar = rep(0, 4), xaxs = "i", yaxs = "i", family = BII_FONT); graphics::plot.new(); graphics::plot.window(c(0, w), c(h, 0)) }
  draw(); path
}

# --- esempi nelle schede dei subtest -----------------------------------------
example_svg <- function(id) {
  old <- BII_LWD; BII_LWD <<- 1; on.exit(BII_LWD <<- old)
  b <- bank(id); it <- b[1, ]
  svg_mm(paste0("es_", id), 64, 44, function() switch(id,
    MR = { m <- strsplit(strsplit(it$stimulus, "/", fixed = TRUE)[[1]], "|", fixed = TRUE)
      for (r in 1:2) for (k in 1:2) draw_cell(m[[r]][k], 32 + (k - 1.5) * 14, 16 + (r - 1.5) * 14, 14)
      for (i in 1:5) draw_cell(it[[paste0("option_", letters[i])]], 32 + (i - 3) * 11.5, 38, 10) },
    RR = { draw_mixed("● ○ ● ○ ●  ?", 7, 14, 80, 15); for (i in 1:4) { label(6 + (i - 1) * 15, 33, LETTERS[i], 9, font = 2); draw_mixed(it[[paste0("option_", letters[i])]], 9 + (i - 1) * 15, 33, 20, 14) } },
    MO = { draw_mosaic("41/32", 20, 22, 14); for (i in 1:3) draw_tile(c("N", "B", "1")[i], 46, 6 + (i - 1) * 12, 9, "black") },
    RP = { libretti$draw_rp(it$stimulus, it$family, 32, 11, 24, TRUE); for (i in 1:4) { x <- 8 + (i - 1) * 16; graphics::rect(x - 7, 26, x + 7, 42, border = "grey60"); libretti$draw_rp(it[[paste0("option_", letters[i])]], it$family, x, 34, 15) } },
    MP = draw_map(it, 32, 22, 15),
    PG = { for (r in 0:3) for (k in 0:3) graphics::rect(12 + k * 10, 2 + r * 10, 22 + k * 10, 12 + r * 10, lwd = 1.2); graphics::points(c(17, 37, 47), c(7, 27, 17), pch = 21, bg = C_DOM, col = NA, cex = 1.5) },
    CL = for (i in 1:4) { y <- 2 + i * 8; for (s in 1:4) { draw_glyph(substr(b$left[i], s, s), 2 + s * 5.4, y, 1.9); draw_glyph(substr(b$right[i], s, s), 27 + s * 5.4, y, 1.9) }; graphics::segments(28, y - 3, 28, y + 3, col = "grey50"); label(55, y, "U", 9, font = 2); label(61, y, "D", 9, font = 2) },
    SS = for (i in 1:15) draw_search_token(b$token[i], 8 + ((i - 1) %% 5) * 12, 9 + ((i - 1) %/% 5) * 13, 4),
    # Disegni inventati per il manuale: quelli veri non si mostrano fuori dal libretto.
    DM = { draw_cell("quadrato.v.l+tratti.a", 17, 22, 26, frame = FALSE); draw_cell("rombo.v.l+cerchio.n.s", 47, 22, 26, frame = FALSE) }))
}

# --- modello gerarchico --------------------------------------------------------
model_svg <- function() svg_mm("modello", 164, 78, function() {
  dom <- c("Gc", "Gf", "Gv", "Gwm", "Gs", "Glr"); of <- vapply(ids, function(i) spec$subtests[[i]]$domain, "")
  ids2 <- ids[order(match(of, dom))]; x <- stats::setNames(6 + (seq_along(ids2) - 1) * 10.85, ids2)
  dx <- vapply(dom, function(d) mean(x[names(x) %in% names(of)[of == d]]), 0)
  full <- c(Gc = "cristallizzata", Gf = "fluida", Gv = "visuo-spaziale", Gwm = "mem. di lavoro", Gs = "velocità", Glr = "apprendimento")
  for (d in dom) { graphics::segments(82, 10, dx[d], 36, col = BII_GREEN, lwd = 1.4); for (i in names(of)[of == d]) graphics::segments(dx[d], 49, x[i], 60, col = "grey55", lwd = 1) }
  graphics::symbols(82, 10, circles = 8.5, inches = FALSE, add = TRUE, bg = BII_GREEN, fg = NA); label(82, 10, "g", 20, font = 4, col = "white")
  for (d in dom) { graphics::symbols(dx[d], 36, circles = 6.6, inches = FALSE, add = TRUE, bg = BII_SAND, fg = "white", lwd = 2); label(dx[d], 36, d, 11, font = 2)
    graphics::rect(dx[d] - 12, 43.6, dx[d] + 12, 48, col = "white", border = NA); label(dx[d], 45.8, full[[d]], 8.5, col = INK) }
  core <- unlist(spec$battery$quotients$QI_totale$components)
  for (i in ids2) { graphics::rect(x[i] - 4.6, 60, x[i] + 4.6, 68, col = if (i %in% core) BII_CREAM else "white", border = if (i %in% core) BII_GREEN else "grey60", lwd = if (i %in% core) 1.6 else 1); label(x[i], 64, i, 9.5, font = if (i %in% core) 2 else 1) }
  label(82, 75, "Bordo verde: subtest core, che formano il QI totale. Bordo grigio: completamento e supplementari.", 8.5, col = "grey35")
})

# --- grafici -------------------------------------------------------------------
growth_svg <- function(raw) svg_mm("crescita", 164, 92, page = FALSE, draw = function() {
  graphics::par(mfrow = c(2, 3), mar = c(2.6, 2.8, 1.8, .6), mgp = c(1.5, .35, 0), tcl = -.2, las = 1, bty = "n", cex.axis = 1.15, col.axis = "grey35", family = BII_FONT)
  show <- c(SP = "Gc: SP", MR = "Gf: MR", MO = "Gv: MO", SM = "Gwm: SM", CL = "Gs: CL", CR = "Glr: CR")
  for (i in names(show)) {
    p <- 100 * raw[[paste0(i, "_grezzo")]] / spec$subtests[[i]]$scoring$raw_max; age <- raw$age_m %/% 12
    q <- sapply(split(p, age), stats::quantile, c(.16, .5, .84), na.rm = TRUE); x <- as.numeric(colnames(q))
    graphics::plot(range(x), c(0, 100), type = "n", xlab = "", ylab = "", axes = FALSE)
    graphics::abline(h = c(0, 50, 100), col = "grey90"); graphics::axis(1, c(6, 11, 16, 21), lwd = 0); graphics::axis(2, c(0, 50, 100), lwd = 0)
    graphics::polygon(c(x, rev(x)), c(q[1, ], rev(q[3, ])), col = "#cfe5e1", border = NA); graphics::lines(x, q[2, ], col = C_G, lwd = 2.2)
    graphics::title(show[[i]], adj = 0, cex.main = 1.35, col.main = INK, line = .5)
  }
})
share_svg <- function(rel) svg_mm("quota_g", 164, 66, function() {
  d <- rel[rel$tipo == "indice", ]; d$varianza_dominio[is.na(d$varianza_dominio)] <- 0
  for (k in 1:3) { x <- c(46, 72, 112)[k]; graphics::rect(x, 1.5, x + 3, 4.5, col = c(C_G, C_DOM, C_REST)[k], border = NA); label(x + 4.5, 3, c("fattore g", "solo dominio", "specifico ed errore")[k], 9, adj = c(0, .5)) }
  for (i in seq_len(nrow(d))) {
    y <- 5 + i * 7; v <- c(d$varianza_g[i], d$varianza_dominio[i]); v <- c(v, 1 - sum(v)); s <- 46 + 116 * c(0, cumsum(v))
    label(43, y, sub("_", " ", d$misura[i]), 10, adj = c(1, .5), font = if (grepl("QI", d$misura[i])) 2 else 1)
    for (k in 1:3) if (v[k] > .005) { graphics::rect(s[k], y - 2.3, s[k + 1], y + 2.3, col = c(C_G, C_DOM, C_REST)[k], border = "white", lwd = 2); if (k < 3 && v[k] > .06) label((s[k] + s[k + 1]) / 2, y, paste0(round(100 * v[k]), "%"), 8.5, col = "white", font = 2) }
  }
})
profile_svg <- function(r) svg_mm("profilo_esempio", 164, 70, function() {
  px <- function(v) 61 + (v - 60) * 97 / 80
  graphics::rect(px(85), 2, px(115), 62, col = "#e6f0ee", border = NA)
  for (v in seq(60, 140, 10)) { graphics::segments(px(v), 2, px(v), 62, col = if (v == 100) "grey45" else "grey88"); label(px(v), 66, v, 9, col = "grey35") }
  for (i in seq_len(nrow(r))) {
    y <- 6 + (i - 1) * 7.4; q <- grepl("QI", r$indice[i]); label(56, y, sub(" *\\(.*", "", sub("Quoziente di ", "", name_of(r$indice[i]))), 9.5, adj = c(1, .5), font = if (q) 2 else 1)
    graphics::segments(px(r$IC95_inf[i]), y, px(r$IC95_sup[i]), y, col = C_G, lwd = 2.4); graphics::points(px(r$SS[i]), y, pch = 21, bg = if (q) C_G else "white", col = C_G, lwd = 2, cex = 1.3)
  }
})
# Profilo da compilare a mano sul protocollo.
blank_profile_svg <- function() svg_mm("profilo_vuoto", 178, 118, function() {
  comp <- c(names(spec$battery$indices), names(spec$battery$quotients)); of <- vapply(ids, function(i) spec$subtests[[i]]$domain, "")
  sy <- function(pp) 104 - (pp - 1) * 5; sx <- function(k) 11 + (k - 1) * 6.7
  graphics::rect(7.5, sy(13), sx(15) + 3.5, sy(7), col = "#e6f0ee", border = NA)
  for (pp in 1:19) { graphics::segments(7.5, sy(pp), sx(15) + 3.5, sy(pp), col = if (pp == 10) "grey30" else "grey85", lwd = if (pp == 10) 1.4 else .8); label(4, sy(pp), pp, 7.5, col = "grey30") }
  for (k in 1:15) { graphics::segments(sx(k), sy(1), sx(k), sy(19), col = "grey75", lty = 3); label(sx(k), 109, ids[k], 7.5, font = 2); if (k > 1 && of[k] != of[k - 1]) graphics::segments(sx(k) - 3.35, sy(19) - 2, sx(k) - 3.35, 111, col = "grey55") }
  for (d in unique(of)) label(mean(sx(which(of == d))), 7.5, d, 8, font = 2, col = BII_GREEN)
  iy <- function(v) 104 - (v - 40) * .75; ix <- function(k) 125 + (k - 1) * 7.2
  graphics::rect(121, iy(115), ix(8) + 3.6, iy(85), col = "#e6f0ee", border = NA)
  for (v in seq(40, 160, 10)) { graphics::segments(121, iy(v), ix(8) + 3.6, iy(v), col = if (v == 100) "grey30" else "grey85", lwd = if (v == 100) 1.4 else .8); label(116.5, iy(v), v, 7.5, col = "grey30") }
  for (k in 1:8) { graphics::segments(ix(k), iy(40), ix(k), iy(160), col = "grey75", lty = 3); label(ix(k), 109, sub("QI_rapido", "QIr", sub("QI_totale", "QIt", comp[k])), 7.5, font = 2) }
  label(7.5, 2, "Punteggi ponderati (M = 10, DS = 3)", 8, adj = c(0, .5)); label(121, 2, "Indici e QI (M = 100, DS = 15)", 8, adj = c(0, .5))
})
# Griglia con le sigle delle caselle: solo per l'esaminatore.
labelled_grid_svg <- function() svg_mm("pg_sigle", 50, 50, function() for (r in 1:4) for (k in 1:4) { graphics::rect(1 + (k - 1) * 12, 1 + (r - 1) * 12, 1 + k * 12, 1 + r * 12, lwd = 1.2); label(-5 + k * 12, -5 + r * 12, paste0(LETTERS[k], r), 9) })
# Soluzioni in figura, per il protocollo.
mosaic_svg <- function(code, n) svg_mm(paste0("mo_", n), 13, 13, function() draw_mosaic(code, 6.5, 6.5, 12 / (nchar(sub("/.*", "", code)))))
grid_svg <- function(sequence, n) svg_mm(paste0("pg_", n), 26, 26, function() {
  s <- strsplit(trimws(sequence), "[ ,;-]+")[[1]]; k <- match(substr(s, 1, 1), LETTERS); r <- as.integer(substr(s, 2, 2))
  for (i in 0:4) { graphics::segments(1 + i * 6, 1, 1 + i * 6, 25, col = "grey50"); graphics::segments(1, 1 + i * 6, 25, 1 + i * 6, col = "grey50") }
  # Una casella usata due volte porta entrambi i numeri.
  for (cell in unique(s)) { w <- which(s == cell)[1]; label(4 + (k[w] - 1) * 6, 4 + (r[w] - 1) * 6, paste(which(s == cell), collapse = ","), if (sum(s == cell) > 1) 6.5 else 9, font = 2) }
})
