# Disegno degli stimoli visivi BII con la sola grafica base di R.
#
# Ogni pagina ha coordinate in millimetri: x da 0 a sinistra, y da 0 in ALTO.
# Gli stimoli sono scritti come brevi codici nei CSV di items/source/; qui c'e
# soltanto il modo di disegnarli. Per cambiare un item si cambia il CSV.
#
# Codice di una cella (MR, DM): uno o piu elementi uniti da "+".
#   forma.opzioni   es. cerchio.n.s      cerchio nero piccolo
#                       quadrato.v.l     quadrato vuoto grande
#                       stella.g.x3      tre stelle grigie
#                       cerchio.n.s.p7   cerchio nero piccolo in posizione 7
#   forme     cerchio quadrato triangolo rombo pentagono esagono stella croce
#             semicerchio rettangolo
#   opzioni   v/g/n = vuoto/grigio/nero; s/m/l = piccolo/medio/grande;
#             x2..x6 = quante copie; p1..p9 = posizione (tastierino, 1 in alto a
#             sinistra); r90 = rotazione in gradi
#   punti.159     punti neri nelle posizioni 1, 5 e 9
#   linea.1478    linea spezzata che unisce le posizioni nell'ordine dato
#   tratti.hvda   tratti: h orizzontale, v verticale, d diagonale \, a diagonale /,
#                 t/b/l/r lato alto/basso/sinistro/destro. tratti.hv.s = piccoli

BII_GREY <- "grey65"
BII_LWD <- 1.8
# Colori editoriali (copertine, divisori, manuale): mai dentro uno stimolo.
BII_GREEN <- "#0b5c55"; BII_SAND <- "#dcbb90"; BII_CREAM <- "#f8f3ea"
# Lo stesso carattere senza grazie di manual/stile.typ.
BII_FONT <- if (.Platform$OS.type == "windows") "Segoe UI" else "sans"

open_page <- function(landscape = FALSE) {
  graphics::par(mar = c(0, 0, 0, 0), xaxs = "i", yaxs = "i", lend = 1, ljoin = 1, family = BII_FONT)
  graphics::plot.new()
  if (landscape) graphics::plot.window(c(0, 297), c(210, 0)) else graphics::plot.window(c(0, 210), c(297, 0))
}

pdf_open <- function(path, landscape = FALSE) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  size <- if (landscape) c(297, 210) else c(210, 297)
  grDevices::cairo_pdf(path, width = size[1] / 25.4, height = size[2] / 25.4, onefile = TRUE)
}

label <- function(x, y, text, size = 11, ...) graphics::text(x, y, text, cex = size / 12, ...)

keypad <- function(p, cx, cy, step) {
  p <- as.integer(p)
  list(x = cx + (((p - 1) %% 3) - 1) * step, y = cy + (((p - 1) %/% 3) - 1) * step)
}

shape_outline <- function(name) {
  ring <- function(n, start = -90) {
    a <- (start + 360 * (seq_len(n) - 1) / n) * pi / 180
    cbind(cos(a), sin(a))
  }
  switch(name,
    cerchio = ring(90),
    quadrato = rbind(c(-1, -1), c(1, -1), c(1, 1), c(-1, 1)) * 0.88,
    rettangolo = rbind(c(-1, -0.55), c(1, -0.55), c(1, 0.55), c(-1, 0.55)),
    triangolo = rbind(c(0, -1), c(1, 0.8), c(-1, 0.8)),
    rombo = rbind(c(0, -1.1), c(0.9, 0), c(0, 1.1), c(-0.9, 0)),
    pentagono = ring(5) * 1.05,
    esagono = ring(6, 0) * 1.05,
    stella = {
      a <- (-90 + 36 * (0:9)) * pi / 180
      cbind(cos(a), sin(a)) * rep(c(1.15, 0.48), 5)
    },
    croce = {
      k <- 0.36
      rbind(c(-k, -1), c(k, -1), c(k, -k), c(1, -k), c(1, k), c(k, k), c(k, 1), c(-k, 1), c(-k, k), c(-1, k), c(-1, -k), c(-k, -k))
    },
    semicerchio = {
      a <- seq(180, 360, length.out = 46) * pi / 180
      cbind(cos(a), sin(a) + 0.45)
    },
    stop("Forma sconosciuta: ", name, call. = FALSE)
  )
}

draw_shape <- function(name, cx, cy, radius, fill = "v", rotation = 0, lwd = BII_LWD) {
  xy <- shape_outline(name) * radius
  a <- rotation * pi / 180
  x <- xy[, 1] * cos(a) - xy[, 2] * sin(a)
  y <- xy[, 1] * sin(a) + xy[, 2] * cos(a)
  graphics::polygon(cx + x, cy + y, col = c(v = NA, g = BII_GREY, n = "black")[[fill]], border = "black", lwd = lwd)
}

draw_element <- function(code, cx, cy, side) {
  part <- strsplit(code, ".", fixed = TRUE)[[1]]
  name <- part[1]
  opt <- part[-1]
  if (name == "punti") {
    p <- keypad(strsplit(opt[1], "")[[1]], cx, cy, side * 0.23)
    return(graphics::symbols(p$x, p$y, circles = rep(side * 0.065, length(p$x)), inches = FALSE, add = TRUE, bg = "black"))
  }
  if (name == "linea") {
    p <- keypad(strsplit(opt[1], "")[[1]], cx, cy, side * 0.3)
    return(graphics::lines(p$x, p$y, lwd = BII_LWD * 1.5))
  }
  if (name == "tratti") {
    k <- side * if ("s" %in% opt[-1]) 0.17 else 0.32
    ends <- list(h = c(-1, 0, 1, 0), v = c(0, -1, 0, 1), d = c(-1, -1, 1, 1), a = c(-1, 1, 1, -1),
                 t = c(-1, -1, 1, -1), b = c(-1, 1, 1, 1), l = c(-1, -1, -1, 1), r = c(1, -1, 1, 1))
    for (s in strsplit(opt[1], "")[[1]]) {
      e <- ends[[s]] * k
      graphics::segments(cx + e[1], cy + e[2], cx + e[3], cy + e[4], lwd = BII_LWD * 1.5)
    }
    return(invisible())
  }
  known <- opt %in% c("v", "g", "n", "s", "m", "l") | grepl("^(x[1-6]|p[1-9]|r-?[0-9]+)$", opt)
  if (any(!known)) stop("Opzione sconosciuta in '", code, "': ", paste(opt[!known], collapse = ", "), call. = FALSE)
  fill <- c(intersect(opt, c("v", "g", "n")), "v")[1]
  size <- c(intersect(opt, c("s", "m", "l")), "m")[1]
  number <- function(prefix, default) {
    hit <- grep(paste0("^", prefix, "-?[0-9]+$"), opt, value = TRUE)
    if (length(hit)) as.integer(substring(hit[1], 2)) else default
  }
  copies <- number("x", 1L)
  place <- number("p", NA_integer_)
  rotation <- number("r", 0L)
  radius <- side * c(s = 0.13, m = 0.24, l = 0.39)[[size]]
  at <- matrix(c(0, 0), ncol = 2)
  if (copies > 1L) {
    radius <- side * 0.115
    at <- switch(as.character(copies),
      "2" = rbind(c(-1, 0), c(1, 0)), "3" = rbind(c(0, -1), c(-1, 1), c(1, 1)),
      "4" = rbind(c(-1, -1), c(1, -1), c(-1, 1), c(1, 1)),
      "5" = rbind(c(-1, -1), c(1, -1), c(0, 0), c(-1, 1), c(1, 1)) * 1.25,
      "6" = rbind(c(-1.5, -1), c(0, -1), c(1.5, -1), c(-1.5, 1), c(0, 1), c(1.5, 1))
    ) * side * 0.19
  }
  if (!is.na(place)) {
    p <- keypad(place, 0, 0, side * 0.3)
    at <- matrix(c(p$x, p$y), ncol = 2)
    radius <- side * 0.1
  }
  for (i in seq_len(nrow(at))) draw_shape(name, cx + at[i, 1], cy + at[i, 2], radius, fill, rotation)
}

draw_cell <- function(code, cx, cy, side, frame = TRUE) {
  if (frame) graphics::rect(cx - side / 2, cy - side / 2, cx + side / 2, cy + side / 2, border = "black", lwd = 1.2)
  if (code == "?") return(label(cx, cy, "?", side * 1.1, font = 2, col = "grey40"))
  for (element in strsplit(code, "+", fixed = TRUE)[[1]]) draw_element(element, cx, cy, side)
}

# --- figure piane (RP) -------------------------------------------------------
# "110/011^45": righe separate da "/", 0 vuoto, 1 bianco, 2 nero; ^45 = gradi.
parse_grid <- function(code) {
  body <- sub("\\^.*$", "", code)
  rows <- strsplit(strsplit(body, "/", fixed = TRUE)[[1]], "")
  list(m = do.call(rbind, lapply(rows, as.integer)), angle = if (grepl("^", code, fixed = TRUE)) as.numeric(sub("^.*\\^", "", code)) else 0)
}

draw_flat <- function(code, cx, cy, unit) {
  g <- parse_grid(code)
  a <- g$angle * pi / 180
  cells <- which(g$m > 0, arr.ind = TRUE)
  mid <- c(mean(range(cells[, 2])), mean(range(cells[, 1])))
  for (i in seq_len(nrow(cells))) {
    x <- (cells[i, 2] - mid[1] + c(-.5, .5, .5, -.5)) * unit
    y <- (cells[i, 1] - mid[2] + c(-.5, -.5, .5, .5)) * unit
    graphics::polygon(cx + x * cos(a) - y * sin(a), cy + x * sin(a) + y * cos(a),
                      col = if (g$m[cells[i, 1], cells[i, 2]] == 2L) "black" else "grey92", border = "black", lwd = BII_LWD)
  }
}

# --- solidi di cubi (RP) -----------------------------------------------------
# "000-100-110": coordinate x (destra), y (in fondo), z (in alto) di ogni cubo.
BII_AZIMUTH <- 33 * pi / 180
BII_ELEVATION <- 27 * pi / 180
bii_camera <- function() {
  a <- BII_AZIMUTH; e <- BII_ELEVATION
  list(toward = c(cos(e) * sin(a), -cos(e) * cos(a), sin(e)), right = c(cos(a), sin(a), 0), up = c(-sin(e) * sin(a), sin(e) * cos(a), cos(e)))
}
parse_cubes <- function(code) do.call(rbind, lapply(strsplit(strsplit(code, "-", fixed = TRUE)[[1]], ""), as.integer))
heights_to_cubes <- function(code) {
  m <- parse_grid(code)$m # prima riga = in fondo, ultima riga = davanti
  out <- list()
  for (r in seq_len(nrow(m))) for (col in seq_len(ncol(m))) if (m[r, col] > 0) {
    for (z in seq_len(m[r, col])) out[[length(out) + 1L]] <- c(col - 1L, nrow(m) - r, z - 1L)
  }
  do.call(rbind, out)
}
BII_FACES <- list(
  top = list(corners = rbind(c(0, 0, 1), c(1, 0, 1), c(1, 1, 1), c(0, 1, 1)), normal = c(0, 0, 1), col = "white"),
  front = list(corners = rbind(c(0, 0, 0), c(1, 0, 0), c(1, 0, 1), c(0, 0, 1)), normal = c(0, -1, 0), col = "grey82"),
  side = list(corners = rbind(c(1, 0, 0), c(1, 1, 0), c(1, 1, 1), c(1, 0, 1)), normal = c(1, 0, 0), col = "grey58")
)
draw_solid <- function(cubes, cx, cy, unit, arrow = NULL) {
  cam <- bii_camera()
  project <- function(p) cbind(p %*% cam$right, p %*% cam$up)
  all_corners <- do.call(rbind, lapply(seq_len(nrow(cubes)), function(i) sweep(as.matrix(expand.grid(0:1, 0:1, 0:1)), 2, cubes[i, ], "+")))
  s <- project(all_corners)
  mid <- c(mean(range(s[, 1])), mean(range(s[, 2])))
  # Riduce i solidi molto estesi perche non tocchino il riquadro.
  unit <- min(unit, 4.4 * unit / max(diff(range(s[, 1])), diff(range(s[, 2]))))
  to_page <- function(p) { q <- project(p); list(x = cx + (q[, 1] - mid[1]) * unit, y = cy - (q[, 2] - mid[2]) * unit) }
  key <- apply(cubes, 1, paste, collapse = "")
  for (i in order(cubes %*% cam$toward)) for (f in BII_FACES) {
    if (paste(cubes[i, ] + f$normal, collapse = "") %in% key) next
    q <- to_page(sweep(f$corners, 2, cubes[i, ], "+"))
    graphics::polygon(q$x, q$y, col = f$col, border = "black", lwd = 1.5)
  }
  if (!is.null(arrow)) {
    size <- apply(cubes, 2, max) + 1
    ends <- if (arrow == "F") rbind(c(size[1] / 2, -2.2, 0), c(size[1] / 2, -0.5, 0)) else rbind(c(size[1] + 2.2, size[2] / 2, 0), c(size[1] + 0.5, size[2] / 2, 0))
    q <- to_page(ends)
    graphics::arrows(q$x[1], q$y[1], q$x[2], q$y[2], lwd = 4, length = 0.14)
  }
}
# Ogni cubo deve mostrare almeno un pezzo di faccia, altrimenti la figura e ambigua.
cube_visible_share <- function(cubes) {
  d <- bii_camera()$toward
  inside <- function(p) any(p[1] > cubes[, 1] & p[1] < cubes[, 1] + 1 & p[2] > cubes[, 2] & p[2] < cubes[, 2] + 1 & p[3] > cubes[, 3] & p[3] < cubes[, 3] + 1)
  u <- c(.12, .37, .63, .88)
  vapply(seq_len(nrow(cubes)), function(i) {
    best <- 0
    for (f in BII_FACES) {
      seen <- 0
      for (s in u) for (t in u) {
        p <- cubes[i, ] + f$corners[1, ] + s * (f$corners[2, ] - f$corners[1, ]) + t * (f$corners[4, ] - f$corners[1, ])
        if (!any(vapply(seq(0.03, 5, by = 0.09), function(k) inside(p + k * d), logical(1)))) seen <- seen + 1
      }
      best <- max(best, seen / 16)
    }
    best
  }, numeric(1))
}

# --- mosaici (MO) ------------------------------------------------------------
# N nero, B bianco, 1-4 tassello diviso in diagonale: la cifra dice quale angolo
# e nero (1 alto-sinistra, 2 alto-destra, 3 basso-destra, 4 basso-sinistra).
draw_tile <- function(code, x, y, u, border = NA) {
  px <- x + c(0, u, u, 0); py <- y + c(0, 0, u, u)
  graphics::polygon(px, py, col = if (code == "N") "black" else "white", border = NA)
  if (code %in% c("1", "2", "3", "4")) {
    k <- as.integer(code)
    keep <- ((k + c(-2, -1, 0)) %% 4) + 1
    graphics::polygon(px[keep], py[keep], col = "black", border = "black", lwd = 0.9)
  } else if (code == "N") graphics::polygon(px, py, col = "black", border = "black", lwd = 0.9)
  if (!is.na(border)) graphics::polygon(px, py, col = NA, border = border, lwd = 1)
}
draw_mosaic <- function(code, cx, cy, u, grid = FALSE) {
  rows <- strsplit(strsplit(code, "/", fixed = TRUE)[[1]], "")
  n <- length(rows)
  x0 <- cx - n * u / 2; y0 <- cy - n * u / 2
  for (r in seq_len(n)) for (k in seq_len(n)) draw_tile(rows[[r]][k], x0 + (k - 1) * u, y0 + (r - 1) * u, u, if (grid) "grey50" else NA)
  graphics::rect(x0, y0, x0 + n * u, y0 + n * u, lwd = 1.5)
}

# --- mappe (MP) --------------------------------------------------------------
# Incroci "colonna+riga" (A1 in alto a sinistra); strade chiuse "B2-B3".
node_xy <- function(node) cbind(match(substr(node, 1, 1), LETTERS), as.integer(substring(node, 2)))
split_list <- function(x) { x <- trimws(strsplit(as.character(x), ";", fixed = TRUE)[[1]]); x[nzchar(x) & !is.na(x)] }
draw_map <- function(item, cx, cy, u, path = NULL) {
  size <- as.integer(strsplit(item$grid, "x")[[1]])
  at <- function(node) { p <- node_xy(node); cbind(cx + (p[, 1] - (size[1] + 1) / 2) * u, cy + (p[, 2] - (size[2] + 1) / 2) * u) }
  name <- function(i, j) paste0(LETTERS[i], j)
  for (z in split_list(item$forbidden)) { p <- at(z); graphics::rect(p[1] - u * .4, p[2] - u * .4, p[1] + u * .4, p[2] + u * .4, col = "grey80", border = NA) }
  line <- function(a, b, ...) { p <- at(c(a, b)); graphics::segments(p[1, 1], p[1, 2], p[2, 1], p[2, 2], lend = 2, ...) }
  for (lay in 1:2) for (i in seq_len(size[1])) for (j in seq_len(size[2])) {
    look <- list(list(lwd = 11 * u / 30, col = "black"), list(lwd = 8 * u / 30, col = "white"))[[lay]]
    if (i < size[1]) do.call(line, c(list(name(i, j), name(i + 1, j)), look))
    if (j < size[2]) do.call(line, c(list(name(i, j), name(i, j + 1)), look))
  }
  for (e in split_list(item$closed)) {
    p <- colMeans(at(strsplit(e, "-")[[1]])); k <- u * 0.11
    graphics::segments(p[1] - k, p[2] - k, p[1] + k, p[2] + k, lwd = 4 * u / 30)
    graphics::segments(p[1] - k, p[2] + k, p[1] + k, p[2] - k, lwd = 4 * u / 30)
  }
  if (!is.null(path)) { p <- at(path); graphics::lines(p, lwd = 3, lty = 2) }
  stops <- split_list(item$via)
  marks <- c(stats::setNames(c("P", "A"), c(item$start, item$end)), stats::setNames(as.character(seq_along(stops)), stops))
  for (n in names(marks)) {
    p <- at(n); ends <- marks[[n]] %in% c("P", "A")
    graphics::symbols(p[1], p[2], circles = u * 0.17, inches = FALSE, add = TRUE, bg = if (ends) "black" else "white", lwd = 2)
    label(p[1], p[2], marks[[n]], u * 0.62, font = 2, col = if (ends) "white" else "black")
  }
}

# --- simboli in linea (RR, CL, SS) -------------------------------------------
BII_GLYPHS <- list("○" = c("cerchio", "v"), "●" = c("cerchio", "n"), "□" = c("quadrato", "v"), "■" = c("quadrato", "n"),
                   "△" = c("triangolo", "v"), "▲" = c("triangolo", "n"), "◆" = c("rombo", "n"), "★" = c("stella", "n"), "+" = c("croce", "n"))
draw_glyph <- function(symbol, cx, cy, radius, lwd = BII_LWD) {
  g <- BII_GLYPHS[[symbol]]
  if (is.null(g)) stop("Simbolo senza disegno: ", symbol, call. = FALSE)
  if (symbol == "+") return(graphics::segments(cx + c(-1, 0) * radius, cy + c(0, -1) * radius, cx + c(1, 0) * radius, cy + c(0, 1) * radius, lwd = lwd * 1.6))
  draw_shape(g[1], cx, cy, radius, g[2], lwd = lwd)
}
draw_search_token <- function(token, cx, cy, radius) {
  part <- strsplit(token, "_", fixed = TRUE)[[1]]
  draw_shape(c(circle = "cerchio", square = "quadrato", triangle = "triangolo")[[part[1]]], cx, cy, radius, lwd = 1.4)
  k <- radius * if (part[1] == "triangle") 0.4 else 0.5
  dy <- if (part[1] == "triangle") radius * 0.25 else 0
  if (part[2] == "vertical") graphics::segments(cx, cy - k + dy, cx, cy + k + dy, lwd = 1.6) else graphics::segments(cx - k, cy + dy, cx + k, cy + dy, lwd = 1.6)
}
# Testo misto a simboli disegnati, con a capo automatico: cosi i simboli non
# dipendono dai font installati. Restituisce la y dopo l'ultima riga.
draw_mixed <- function(text, x, y, width, size = 14, leading = 1.9) {
  em <- size * 0.36
  is_glyph <- function(ch) ch %in% setdiff(names(BII_GLYPHS), "+")
  wide <- function(t) graphics::strwidth(t, cex = size / 12)
  space <- wide("a a") - wide("aa")
  # Ogni parola diventa una serie di pezzi: un simbolo oppure un tratto di testo.
  pieces <- function(w) { ch <- strsplit(w, "")[[1]]; g <- is_glyph(ch); vapply(split(ch, cumsum(g | c(FALSE, g[-length(g)]))), paste, "", collapse = "") }
  size_of <- function(p) if (is_glyph(p)) em * 1.25 else wide(p)
  cx <- x
  for (w in strsplit(text, " ", fixed = TRUE)[[1]]) {
    if (w == "\n") { cx <- x; y <- y + em * leading * 1.15; next }
    if (!nzchar(w)) next
    p <- pieces(w); size_p <- vapply(p, size_of, 0)
    if (cx + sum(size_p) > x + width) { cx <- x; y <- y + em * leading }
    for (i in seq_along(p)) {
      if (is_glyph(p[i])) draw_glyph(p[[i]], cx + em * 0.62, y, em * 0.48) else label(cx, y, p[i], size, adj = c(0, 0.5))
      cx <- cx + size_p[i]
    }
    cx <- cx + space * if (is_glyph(p[length(p)])) 1.3 else 1
  }
  y + em * leading
}
