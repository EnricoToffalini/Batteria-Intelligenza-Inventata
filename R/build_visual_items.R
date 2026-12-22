#!/usr/bin/env Rscript

# Genera gli item bank dei subtest visivi: MR, RP, MO, MP, CL, SS, DM.
#
#   Rscript R/build_visual_items.R          tutti
#   Rscript R/build_visual_items.R MR MO    solo quelli indicati
#
# ATTENZIONE: riscrive items/source/<ID>.csv. Dopo la prima generazione il CSV e
# la fonte: per ritoccare un item si modifica il CSV e si rilancia
# R/build_booklets.R, non questo script. Il significato dei codici e
# spiegato in R/draw.R e in items/ITEM_SCHEMA.md.

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
source(file.path(root, "R", "draw.R"), local = TRUE)
suppressWarnings(RNGversion("4.0.0"))

write_items <- function(df, id) {
  con <- file(file.path(root, "items", "source", paste0(id, ".csv")), "w", encoding = "UTF-8")
  on.exit(close(con))
  utils::write.csv(df, con, row.names = FALSE, na = "")
  message("[ITEM] ", id, ": ", nrow(df), " righe")
}
# Lettere corrette bilanciate, senza tre uguali di fila.
balanced_letters <- function(n, k) {
  repeat {
    x <- sample(rep(LETTERS[1:k], length.out = n))
    if (n < 3 || max(rle(x)$lengths) < 3) return(x)
  }
}
common <- function(df, id, key_anchor) {
  scored <- df$item_type == "scored"
  data.frame(
    item_id = sprintf("%s-%s-%02d", id, ifelse(scored, "SC", "PR"), df$order), subtest = id, df,
    rubric_ref = paste0("items/rubrics/", id, ".md#", ifelse(scored, key_anchor, "item-di-prova")),
    source_status = "mock", review_status = "draft", stringsAsFactors = FALSE
  )
}
multiple_choice <- function(id, items, prompt, k) {
  letters_ok <- c(sample(LETTERS[1:k], sum(vapply(items, function(x) x$type == "practice", TRUE))),
                  balanced_letters(sum(vapply(items, function(x) x$type == "scored", TRUE)), k))
  rows <- lapply(seq_along(items), function(i) {
    x <- items[[i]]
    pos <- match(letters_ok[i], LETTERS)
    slot <- integer(k); slot[pos] <- 1L; slot[-pos] <- sample(2:k)
    opts <- c(x$answer, names(x$wrong))[slot]
    why <- c("", unname(x$wrong))[slot]
    stopifnot(length(unique(opts)) == k)
    data.frame(
      item_type = x$type, order = x$order, family = x$family, difficulty_rank = x$order, difficulty_target = x$difficulty,
      prompt = if (is.null(x$prompt)) prompt else x$prompt, stimulus = x$stimulus,
      stats::setNames(as.list(opts), paste0("option_", letters[1:k])),
      correct_answer = letters_ok[i], scoring_key = x$answer, max_points = 1,
      scoring_rubric = paste0("1 = ", letters_ok[i], "; 0 = altra risposta."),
      rule = x$rule, distractor_rationale = paste(paste0(LETTERS[1:k], " = ", why)[-pos], collapse = "; "),
      stringsAsFactors = FALSE)
  })
  common(do.call(rbind, rows), id, "chiave-rapida")
}

# ============================================================ MR
build_MR <- function() {
  set.seed(2026122201)
  # f(r, c) descrive la cella; l'ultima cella e la risposta. "|" separa le
  # celle, "/" le righe.
  mk <- function(type, order, difficulty, family, rule, n, f, wrong) {
    cells <- outer(seq_len(n), seq_len(n), Vectorize(f))
    answer <- cells[n, n]
    cells[n, n] <- "?"
    list(type = type, order = order, difficulty = difficulty, family = family, rule = rule, answer = answer,
         stimulus = paste(apply(cells, 1, paste, collapse = "|"), collapse = "/"), wrong = wrong)
  }
  given <- function(...) { m <- matrix(c(...), nrow = 3, byrow = TRUE); function(r, c) m[r, c] }
  pick <- function(...) { v <- c(...); function(i) v[(i %% length(v)) + 1] }
  d <- round(seq(-2.6, 2.4, length.out = 24), 2)
  s1 <- pick("cerchio", "quadrato", "triangolo"); fills <- pick("v", "g", "n")
  i <- 0
  sc <- function(...) { i <<- i + 1; mk("scored", i, d[i], ...) }
  items <- list(
    mk("practice", 1, -3, "trasformazione", "la figura vuota diventa nera", 2,
       function(r, c) paste0(c("cerchio", "quadrato")[r], c(".v", ".n")[c]),
       c("quadrato.v" = "non cambia nulla", "cerchio.n" = "forma dell'altra riga", "quadrato.g" = "riempimento sbagliato", "triangolo.n" = "forma estranea")),
    mk("practice", 2, -2.8, "incrocio", "la riga decide la forma, la colonna quante sono", 3,
       function(r, c) paste0(s1(r - 1), ".n.x", c),
       c("triangolo.n.x2" = "numero della colonna precedente", "quadrato.n.x3" = "forma della riga precedente", "triangolo.n.x4" = "conta un passo in piu", "triangolo.v.x3" = "riempimento sbagliato")),
    sc("trasformazione", "la figura grande diventa piccola", 2, function(r, c) paste0(c("triangolo", "cerchio")[r], c(".v.l", ".v.s")[c]),
       c("cerchio.v.l" = "non cambia nulla", "triangolo.v.s" = "forma dell'altra riga", "cerchio.n.s" = "cambia anche il riempimento", "quadrato.v.s" = "forma estranea")),
    sc("progressione", "le figure raddoppiano da una a due", 2, function(r, c) paste0(c("quadrato", "stella")[r], ".n.x", c),
       c("stella.n.x1" = "non cambia nulla", "stella.n.x3" = "aggiunge due figure", "quadrato.n.x2" = "forma dell'altra riga", "stella.n.x4" = "aggiunge tre figure")),
    sc("trasformazione", "la figura nera diventa vuota", 2, function(r, c) paste0(c("rombo", "esagono")[r], c(".n", ".v")[c]),
       c("esagono.n" = "non cambia nulla", "rombo.v" = "forma dell'altra riga", "esagono.g" = "riempimento sbagliato", "cerchio.v" = "forma estranea")),
    sc("incrocio", "la riga decide la forma, la colonna il riempimento", 3, function(r, c) paste0(s1(r - 1), ".", fills(c - 1)),
       c("triangolo.g" = "riempimento della colonna precedente", "quadrato.n" = "forma della riga precedente", "triangolo.v" = "riempimento della prima colonna", "cerchio.n" = "forma della prima riga")),
    sc("progressione", "la riga decide la cornice, i punti crescono di uno", 3,
       function(r, c) paste0(c("quadrato", "cerchio", "esagono")[r], ".v.l+punti.", c("5", "46", "456")[c]),
       c("esagono.v.l+punti.46" = "punti della colonna precedente", "cerchio.v.l+punti.456" = "cornice della riga precedente", "esagono.v.l+punti.1379" = "un punto di troppo", "esagono.v.l+punti.5" = "ricomincia da capo")),
    sc("incrocio", "la riga decide la forma, la colonna la grandezza", 3, function(r, c) paste0(c("pentagono", "croce", "rombo")[r], ".g.", c("s", "m", "l")[c]),
       c("rombo.g.m" = "grandezza della colonna precedente", "croce.g.l" = "forma della riga precedente", "rombo.n.l" = "cambia il riempimento", "rombo.g.s" = "grandezza della prima colonna")),
    sc("distribuzione", "in ogni riga e colonna compaiono le stesse tre figure", 3, function(r, c) paste0(pick("stella", "cerchio", "quadrato")(r + c - 2), ".n"),
       c("stella.n" = "gia presente nella riga", "quadrato.n" = "gia presente nella riga", "cerchio.v" = "forma giusta, riempimento sbagliato", "triangolo.n" = "forma estranea")),
    sc("progressione", "la colonna decide quanti punti, la riga a che altezza", 3,
       given("punti.2", "punti.13", "punti.123", "punti.5", "punti.46", "punti.456", "punti.8", "punti.79", "?"),
       c("punti.79" = "numero della colonna precedente", "punti.456" = "altezza della riga precedente", "punti.123" = "altezza della prima riga", "punti.4789" = "un punto di troppo")),
    sc("combinazione", "la terza figura unisce i tratti delle prime due", 3,
       given("tratti.h", "tratti.v", "tratti.hv", "tratti.d", "tratti.a", "tratti.da", "tratti.tb", "tratti.v", "?"),
       c("tratti.tb" = "copia la prima figura", "tratti.v" = "copia la seconda figura", "tratti.tbh" = "aggiunge un tratto sbagliato", "tratti.tv" = "perde un tratto")),
    sc("distribuzione", "le tre forme ruotano nelle righe; la riga decide il riempimento", 3, function(r, c) paste0(pick("triangolo", "cerchio", "quadrato")(r + c - 2), ".", fills(r - 1)),
       c("cerchio.g" = "riempimento della riga precedente", "quadrato.n" = "forma gia presente nella riga", "triangolo.n" = "forma gia presente nella riga", "cerchio.v" = "riempimento della prima riga")),
    sc("progressione", "il numero cresce di uno sia per riga sia per colonna", 3, function(r, c) paste0("rombo.n.x", r + c - 1),
       c("rombo.n.x4" = "ripete la cella accanto", "rombo.n.x6" = "un passo di troppo", "rombo.n.x3" = "ripete la cella iniziale", "rombo.v.x5" = "numero giusto, riempimento sbagliato")),
    sc("combinazione", "la terza figura mette la seconda dentro la prima", 3,
       given("cerchio.v.l", "quadrato.n.s", "cerchio.v.l+quadrato.n.s", "rombo.v.l", "cerchio.n.s", "rombo.v.l+cerchio.n.s", "esagono.v.l", "triangolo.n.s", "?"),
       c("esagono.v.l" = "solo la prima figura", "esagono.v.l+cerchio.n.s" = "figura interna della riga precedente", "esagono.v.l+triangolo.v.s" = "riempimento interno sbagliato", "rombo.v.l+triangolo.n.s" = "cornice della riga precedente")),
    sc("distribuzione", "forme e riempimenti ruotano in direzioni opposte", 3, function(r, c) paste0(pick("pentagono", "croce", "stella")(r + c - 2), ".", fills(r - c)),
       c("croce.g" = "forma giusta, riempimento sbagliato", "croce.n" = "forma giusta, riempimento sbagliato", "stella.v" = "riempimento giusto, forma sbagliata", "pentagono.v" = "riempimento giusto, forma sbagliata")),
    sc("combinazione", "dalla prima figura si tolgono i tratti della seconda", 3,
       given("tratti.hvda", "tratti.da", "tratti.hv", "tratti.tblr", "tratti.lr", "tratti.tb", "tratti.tbhv", "tratti.h", "?"),
       c("tratti.tbhv" = "non toglie nulla", "tratti.h" = "tiene cio che andava tolto", "tratti.tbh" = "toglie il tratto sbagliato", "tratti.tb" = "toglie un tratto di troppo")),
    sc("incrocio", "riga = cornice, colonna = figura interna, riempimento che ruota", 3,
       function(r, c) paste0(c("quadrato", "cerchio", "rombo")[r], ".v.l+", c("stella", "croce", "triangolo")[c], ".", fills(r + c - 2), ".s"),
       c("rombo.v.l+triangolo.n.s" = "riempimento sbagliato", "cerchio.v.l+triangolo.g.s" = "cornice della riga precedente", "rombo.v.l+croce.g.s" = "figura interna della colonna precedente", "rombo.v.l+triangolo.v.s" = "riempimento sbagliato")),
    sc("combinazione", "restano solo i punti presenti in entrambe le prime due figure", 3,
       given("punti.1235", "punti.357", "punti.35", "punti.4568", "punti.258", "punti.58", "punti.1479", "punti.169", "?"),
       c("punti.14679" = "unisce tutti i punti", "punti.467" = "tiene i punti non comuni", "punti.149" = "un punto non comune di troppo", "punti.47" = "toglie i punti comuni dalla prima")),
    sc("distribuzione", "cornici e figure interne ruotano in direzioni opposte", 3,
       function(r, c) paste0(pick("quadrato", "cerchio", "esagono")(r + c - 2), ".v.l+", pick("triangolo", "stella", "croce")(r - c), ".n.s"),
       c("cerchio.v.l+stella.n.s" = "figura interna sbagliata", "cerchio.v.l+croce.n.s" = "figura interna sbagliata", "quadrato.v.l+triangolo.n.s" = "cornice sbagliata", "esagono.v.l+triangolo.n.s" = "cornice sbagliata")),
    sc("progressione", "la terza casella contiene la somma delle prime due", 3,
       function(r, c) paste0("quadrato.g.x", rbind(c(1, 2, 3), c(3, 1, 4), c(2, 4, 6))[r, c]),
       c("quadrato.g.x5" = "aggiunge uno alla seconda", "quadrato.g.x4" = "copia la seconda", "quadrato.g.x2" = "sottrae invece di sommare", "quadrato.g.x3" = "copia la prima riga")),
    sc("combinazione", "restano i tratti presenti in una sola delle prime due figure", 3,
       given("tratti.hvd", "tratti.da", "tratti.hva", "tratti.tbh", "tratti.hv", "tratti.tbv", "tratti.lrvd", "tratti.vda", "?"),
       c("tratti.lrvda" = "unisce tutti i tratti", "tratti.vd" = "tiene solo i tratti comuni", "tratti.lr" = "toglie la seconda dalla prima", "tratti.lrd" = "tiene la diagonale sbagliata")),
    sc("distribuzione", "forme e riempimenti ruotano in direzioni opposte; la colonna decide il numero", 3,
       function(r, c) paste0(pick("cerchio", "stella", "rombo")(r + c - 2), ".", fills(r - c), ".x", c),
       c("stella.g.x3" = "riempimento sbagliato", "rombo.v.x3" = "forma sbagliata", "stella.v.x2" = "numero della colonna precedente", "cerchio.v.x3" = "forma sbagliata")),
    sc("progressione", "il punto nero avanza in senso orario, quello vuoto in senso antiorario", 3,
       function(r, c) { ring <- c(1, 2, 3, 6, 9, 8, 7, 4); k <- 2 * (r - 1) + c - 1; paste0("cerchio.n.p", ring[k + 1], "+cerchio.v.p", ring[8 - k]) },
       c("cerchio.n.p4+cerchio.v.p2" = "il nero avanza di un passo di troppo", "cerchio.n.p7+cerchio.v.p3" = "il vuoto non avanza", "cerchio.n.p7+cerchio.v.p1" = "il vuoto avanza di un passo di troppo", "cerchio.n.p8+cerchio.v.p2" = "il nero non avanza")),
    sc("combinazione", "restano i punti presenti in una sola delle prime due figure", 3,
       given("punti.1259", "punti.257", "punti.179", "punti.3468", "punti.458", "punti.356", "punti.13578", "punti.368", "?"),
       c("punti.135678" = "unisce tutti i punti", "punti.38" = "tiene solo i punti comuni", "punti.157" = "toglie la seconda dalla prima", "punti.13567" = "lascia un punto comune")),
    sc("distribuzione", "cornice e riempimento ruotano in direzioni opposte; la riga decide la figura interna", 3,
       function(r, c) paste0(pick("rombo", "cerchio", "quadrato")(r + c - 2), ".v.l+", c("croce", "stella", "triangolo")[r], ".", fills(r - c), ".s"),
       c("cerchio.v.l+triangolo.g.s" = "riempimento sbagliato", "cerchio.v.l+stella.v.s" = "figura interna della riga precedente", "rombo.v.l+triangolo.v.s" = "cornice sbagliata", "cerchio.v.l+triangolo.n.s" = "riempimento sbagliato")),
    sc("combinazione", "restano i tratti presenti in una sola figura; intanto le cornici ruotano", 3,
       function(r, c) paste0(pick("quadrato", "cerchio", "esagono")(r + c - 2), ".v.l+tratti.", rbind(c("hv", "vd", "hd"), c("da", "va", "vd"), c("hda", "vda", "hv"))[r, c], ".s"),
       c("cerchio.v.l+tratti.hvda.s" = "unisce tutti i tratti", "cerchio.v.l+tratti.da.s" = "tiene solo i tratti comuni", "esagono.v.l+tratti.hv.s" = "tratti giusti, cornice sbagliata", "cerchio.v.l+tratti.vd.s" = "copia la riga precedente"))
  )
  # Per le matrici scritte con given() l'ultima cella va dichiarata qui.
  answers <- c("8" = "punti.789", "9" = "tratti.tbv", "12" = "esagono.v.l+triangolo.n.s", "14" = "tratti.tbv", "16" = "punti.19", "19" = "tratti.lra", "22" = "punti.1567")
  for (k in names(answers)) items[[as.integer(k) + 2L]]$answer <- answers[[k]]
  stopifnot(!any(vapply(items, function(x) x$answer == "?", TRUE)))
  write_items(multiple_choice("MR", items, "Quale figura va al posto del punto interrogativo?", 5), "MR")
}

# ============================================================ RP
rot_grid <- function(m, k) { for (i in seq_len(k %% 4)) m <- t(m[nrow(m):1, , drop = FALSE]); m }
trim_grid <- function(m) m[rowSums(m) > 0, colSums(m) > 0, drop = FALSE]
grid_code <- function(m) paste(apply(m, 1, paste, collapse = ""), collapse = "/")
grid_class <- function(m) sort(vapply(0:3, function(k) grid_code(trim_grid(rot_grid(m, k))), ""))[1]
flip_grid <- function(m) m[, ncol(m):1, drop = FALSE]

norm_cubes <- function(p) { p <- sweep(p, 2, apply(p, 2, min)); p[do.call(order, as.data.frame(p)), , drop = FALSE] }
cube_code <- function(p) paste(apply(norm_cubes(p), 1, paste, collapse = ""), collapse = "-")
cube_rotations <- local({
  out <- list()
  for (perm in list(1:3, c(1, 3, 2), c(2, 1, 3), c(2, 3, 1), c(3, 1, 2), c(3, 2, 1))) for (s in 0:7) {
    m <- matrix(0, 3, 3); m[cbind(1:3, perm)] <- 1 - 2 * (s %/% c(1, 2, 4) %% 2)
    if (round(det(m)) == 1) out[[length(out) + 1]] <- m
  }
  out
})
cube_class <- function(p) sort(vapply(cube_rotations, function(m) cube_code(p %*% m), ""))[1]
flip_cubes <- function(p) { p[, 1] <- -p[, 1]; p }

build_RP <- function() {
  set.seed(2026122203)
  polyomino <- function(n) {
    p <- matrix(c(0, 0), 1)
    while (nrow(p) < n) {
      q <- p[sample(nrow(p), 1), ] + list(c(0, 1), c(1, 0), c(0, -1), c(-1, 0))[[sample(4, 1)]]
      if (!any(p[, 1] == q[1] & p[, 2] == q[2])) p <- rbind(p, q)
    }
    p <- sweep(p, 2, apply(p, 2, min)) + 1
    m <- matrix(0, max(p[, 1]), max(p[, 2])); m[p] <- 1; m
  }
  chiral <- function(m) grid_class(m) != grid_class(flip_grid(m))
  wrong_names <- c("specchiata", "un quadrato e in un posto diverso", "un quadrato e in un posto diverso ed e specchiata")
  # Quattro opzioni: figura, sua specchiata, figura alterata, alterata
  # specchiata. Nessuna opzione e "diversa dalle altre" a colpo d'occhio.
  flat_item <- function(order, difficulty, n, angles, marked = FALSE) {
    repeat {
      base <- polyomino(n); if (max(dim(base)) > 4 || min(dim(base)) < 2) next
      alt <- polyomino(n); if (!identical(sort(dim(alt)), sort(dim(base)))) next
      if (marked) {
        base <- matrix(1, 3, 3); alt <- base; k <- sample(9, 3); base[k] <- 2; alt[c(k[1:2], sample(setdiff(1:9, k), 1))] <- 2
      } else if (sum(abs(rot_grid(alt, 0)[seq_len(min(nrow(alt), nrow(base))), seq_len(min(ncol(alt), ncol(base)))] - base[seq_len(min(nrow(alt), nrow(base))), seq_len(min(ncol(alt), ncol(base)))])) > 2) next
      if (chiral(base) && chiral(alt) && !grid_class(alt) %in% c(grid_class(base), grid_class(flip_grid(base)))) break
    }
    # Rotazioni a scatti di 90 gradi piu un'inclinazione residua. La risposta
    # giusta non e mai nello stesso orientamento del modello.
    code <- function(m, k, a) { q <- grid_code(rot_grid(m, k)); if (a) paste0(q, "^", a) else q }
    a <- sample(angles, 4, replace = length(angles) < 4)
    list(type = if (order < 0) "practice" else "scored", order = abs(order), difficulty = difficulty,
         family = if (marked) "figura_segnata" else "figura_piana", rule = "stessa figura ruotata nel piano",
         stimulus = grid_code(base), answer = code(base, sample(1:3, 1), a[1]),
         wrong = stats::setNames(if (marked) c("specchiata", "un quadrato nero e in un posto diverso", "un quadrato nero e in un posto diverso ed e specchiata") else wrong_names,
                                 c(code(flip_grid(base), sample(0:3, 1), a[2]), code(alt, sample(0:3, 1), a[3]), code(flip_grid(alt), sample(0:3, 1), a[4]))))
  }
  snake <- function(n) {
    dirs <- rbind(diag(3), -diag(3))
    p <- matrix(c(0, 0, 0), 1); d <- dirs[sample(6, 1), ]
    while (nrow(p) < n) {
      if (runif(1) < 0.45) d <- dirs[sample(6, 1), ]
      q <- p[nrow(p), ] + d
      if (any(colSums(t(p) == q) == 3)) return(NULL)
      p <- rbind(p, q)
    }
    p
  }
  good_view <- function(p) min(cube_visible_share(norm_cubes(p))) >= 0.4
  pose <- function(p, avoid = NULL) {
    for (m in cube_rotations[sample(24)]) { q <- p %*% m; if (!cube_code(q) %in% avoid && good_view(q)) return(cube_code(q)) }
    NULL
  }
  solid_item <- function(order, difficulty, n) {
    repeat {
      p <- snake(n); if (is.null(p) || max(apply(p, 2, function(v) diff(range(v)))) > 3) next
      if (cube_class(p) == cube_class(flip_cubes(p))) next
      alt <- p; alt[n, ] <- alt[n - 1, ] + rbind(diag(3), -diag(3))[sample(6, 1), ]
      if (anyDuplicated(alt) || cube_class(alt) == cube_class(flip_cubes(alt)) || cube_class(alt) %in% c(cube_class(p), cube_class(flip_cubes(p)))) next
      stem <- pose(p); if (is.null(stem)) next
      o <- list(pose(p, stem), pose(flip_cubes(p)), pose(alt), pose(flip_cubes(alt)))
      if (!any(vapply(o, is.null, TRUE))) break
    }
    list(type = "scored", order = order, difficulty = difficulty, family = "solido", rule = "stesso solido ruotato nello spazio",
         stimulus = stem, answer = o[[1]],
         wrong = stats::setNames(c("solido specchiato", "l'ultimo cubo e in un posto diverso", "l'ultimo cubo e in un posto diverso ed e specchiato"), unlist(o[2:4])))
  }
  silhouette <- function(h) { top <- max(h); grid_code(do.call(rbind, lapply(top:1, function(z) as.integer(h >= z)))) }
  view_item <- function(order, difficulty, blocks) {
    repeat {
      m <- matrix(sample(0:3, 9, TRUE, c(.3, .35, .2, .15)), 3)
      if (sum(m) != blocks || any(colSums(m) == 0) || any(rowSums(m) == 0)) next
      cubes <- heights_to_cubes(grid_code(m))
      tops <- vapply(seq_len(nrow(cubes)), function(i) !any(cubes[, 1] == cubes[i, 1] & cubes[, 2] == cubes[i, 2] & cubes[, 3] > cubes[i, 3]), TRUE)
      if (min(cube_visible_share(cubes)[tops]) < 0.4) next
      from <- sample(c("F", "R"), 1)
      front <- apply(m, 2, max); side <- rev(apply(m, 1, max))
      h <- if (from == "F") front else side; other <- if (from == "F") side else front
      changed <- h; j <- sample(3, 1); changed[j] <- if (h[j] == 1) 2 else h[j] - 1
      codes <- c(silhouette(h), silhouette(rev(h)), silhouette(other), silhouette(changed))
      if (!anyDuplicated(codes)) break
    }
    list(type = "scored", order = order, difficulty = difficulty, family = "vista", rule = "sagoma della costruzione vista dalla direzione della freccia",
         prompt = "Quale disegno mostra la costruzione vista dalla parte della freccia?",
         stimulus = paste0(grid_code(m), ">", from), answer = codes[1],
         wrong = stats::setNames(c("vista specchiata", "vista dall'altro lato", "una colonna ha l'altezza sbagliata"), codes[2:4]))
  }
  d <- round(seq(-2.5, 2.4, length.out = 20), 2)
  items <- list(flat_item(-1, -3, 4, 0), flat_item(-2, -2.8, 9, 0, TRUE))
  for (k in 1:10) items[[length(items) + 1]] <- flat_item(k, d[k], c(4, 9, 5, 9, 5, 9, 6, 9, 7, 9)[k], if (k <= 4) 0 else if (k <= 7) c(0, 45) else c(20, 45, 65, 30), k %% 2 == 0)
  for (k in 11:20) items[[length(items) + 1]] <- if (k %% 2) view_item(k, d[k], c(7, 8, 9, 11, 12)[(k - 9) / 2]) else solid_item(k, d[k], c(5, 5, 6, 7, 8)[(k - 10) / 2])
  write_items(multiple_choice("RP", items, "Quale figura è uguale al modello, solo girata?", 4), "RP")
}

# ============================================================ MO
build_MO <- function() {
  set.seed(2026122205)
  turn <- c(N = "N", B = "B", "1" = "2", "2" = "3", "3" = "4", "4" = "1")
  turn_m <- function(m) { q <- t(m[nrow(m):1, ]); q[] <- turn[q]; q }
  half <- function(m) turn_m(turn_m(m))
  code <- function(m) paste(apply(m, 1, paste, collapse = ""), collapse = "/")
  diagonals <- function(m) sum(m %in% 1:4)
  spin4 <- function(n_diag) repeat { # girandola 4x4: simmetria di 90 gradi
    q <- matrix(sample(c("N", "B", 1:4), 4, TRUE, c(1, 1, 1.4, 1.4, 1.4, 1.4)), 2)
    a <- turn_m(q); m <- rbind(cbind(q, a), cbind(half(turn_m(q)), half(q)))
    if (diagonals(m) == n_diag && any(c("N", "B") %in% m)) return(code(m))
  }
  spin3 <- function(n_diag) repeat { # 3x3: simmetria di 180 gradi
    m <- matrix(sample(c("N", "B", 1:4), 9, TRUE, c(1.2, 1.2, 1, 1, 1, 1)), 3)
    m[2, 2] <- sample(c("N", "B"), 1); h <- half(m); m[c(6, 7, 8, 9)] <- h[c(6, 7, 8, 9)]
    if (identical(unname(half(m)), unname(m)) && diagonals(m) == n_diag && any(c("N", "B") %in% m)) return(code(m))
  }
  target <- c("NN/BB", "NB/BN", "34/NN", "34/21", "31/13", "NNN/NBN/NNN", "BNB/NNN/BNB", "3N4/NBN/2N1", spin3(4), spin3(6), spin3(8),
              "B34B/3NN4/2NN1/B21B", "1NN2/NBBN/NBBN/4NN3", spin4(8), spin4(12), spin4(12))
  n <- vapply(strsplit(target, "/"), length, 1L)
  df <- data.frame(item_type = "scored", order = 1:16, family = paste0("mosaico_", n, "x", n), difficulty_rank = 1:16, difficulty_target = round(seq(-2.5, 2.4, length.out = 16), 2),
                   prompt = "Costruisci questa figura con i tasselli.", target, n_tiles = n^2, soft_limit_seconds = c("2" = 60, "3" = 120, "4" = 180)[as.character(n)],
                   scoring_key = target, max_points = 2,
                   scoring_rubric = "2 = figura corretta; 1 = un solo tassello sbagliato o girato male; 0 = due o più tasselli sbagliati, o figura incompleta.")
  write_items(common(df, "MO", "chiave-rapida"), "MO")
}

# ============================================================ MP
# Percorsi ammessi: incroci non ripetuti, niente strade chiuse o zone vietate,
# tappe nell'ordine dato.
map_routes <- function(item, max_len, constrained = TRUE) {
  size <- as.integer(strsplit(item$grid, "x")[[1]])
  id <- function(node) { p <- node_xy(node); (p[, 2] - 1L) * size[1] + p[, 1] }
  n <- prod(size)
  x <- (seq_len(n) - 1L) %% size[1] + 1L; y <- (seq_len(n) - 1L) %/% size[1] + 1L
  joined <- outer(seq_len(n), seq_len(n), function(i, j) abs(x[i] - x[j]) + abs(y[i] - y[j]) == 1L)
  if (constrained) {
    for (e in split_list(item$closed)) { k <- id(strsplit(e, "-")[[1]]); joined[k[1], k[2]] <- joined[k[2], k[1]] <- FALSE }
    blocked <- if (length(split_list(item$forbidden))) id(split_list(item$forbidden)) else integer()
    joined[blocked, ] <- FALSE; joined[, blocked] <- FALSE
  }
  near <- lapply(seq_len(n), function(i) which(joined[i, ]))
  via <- if (constrained && length(split_list(item$via))) id(split_list(item$via)) else integer()
  start <- id(item$start); goal <- id(item$end); found <- list()
  # Distanza minima ancora da percorrere passando dalle tappe rimaste.
  chain <- c(via, goal)
  gap <- function(i, j) abs(x[i] - x[j]) + abs(y[i] - y[j])
  tail_len <- rev(cumsum(rev(c(gap(chain[-length(chain)], chain[-1]), 0))))
  walk <- function(path, done) {
    here <- path[length(path)]
    if (here == goal) {
      if (done == length(via)) found[[length(found) + 1L]] <<- paste0(LETTERS[x[path]], y[path])
      return(invisible())
    }
    if (length(path) - 1L + gap(here, chain[done + 1L]) + tail_len[done + 1L] > max_len) return(invisible())
    for (k in near[[here]]) {
      if (k %in% path) next
      hit <- match(k, via)
      if (!is.na(hit) && hit != done + 1L) next # tappa fuori ordine
      walk(c(path, k), done + !is.na(hit))
    }
  }
  walk(start, 0L)
  found
}
shortest_route <- function(item, limit = 16) {
  first <- sum(abs(diff(node_xy(c(item$start, item$end)))))
  for (len in seq(first, limit, by = 2)) { r <- map_routes(item, len); if (length(r)) return(r) }
  NULL
}
build_MP <- function() {
  set.seed(2026122207)
  plan <- data.frame(n = c(3, 3, 4, 4, 4, 5, 5, 5, 5, 5, 5), via = c(0, 0, 0, 1, 1, 1, 2, 2, 2, 3, 3), closed = c(2, 3, 4, 3, 4, 5, 5, 6, 7, 7, 8),
                     forbidden = c(0, 0, 1, 1, 1, 2, 2, 2, 3, 3, 3), steps = c(4, 4, 6, 6, 8, 8, 10, 10, 12, 12, 12))
  rows <- list()
  for (k in seq_len(nrow(plan))) {
    p <- plan[k, ]
    nodes <- as.vector(outer(LETTERS[1:p$n], 1:p$n, paste0))
    edges <- c(outer(1:(p$n - 1), 1:p$n, function(i, j) paste0(LETTERS[i], j, "-", LETTERS[i + 1], j)), outer(1:p$n, 1:(p$n - 1), function(i, j) paste0(LETTERS[i], j, "-", LETTERS[i], j + 1)))
    set.seed(2026122207 + k)
    repeat {
      ends <- list(c("A1", paste0(LETTERS[p$n], p$n)), c(paste0("A", p$n), paste0(LETTERS[p$n], 1)))[[sample(2, 1)]]
      free <- sample(setdiff(nodes, ends))
      item <- list(grid = paste0(p$n, "x", p$n), start = ends[1], end = ends[2], via = paste(head(free, p$via), collapse = ";"),
                   forbidden = paste(sort(free[p$via + seq_len(p$forbidden)]), collapse = ";"), closed = paste(sort(sample(edges, p$closed)), collapse = ";"))
      best <- shortest_route(item, p$steps)
      if (length(best) != 1L || length(best[[1]]) - 1L != p$steps) next
      # Una strada chiusa che tocca una zona vietata sarebbe ridondante.
      if (any(vapply(split_list(item$closed), function(e) any(strsplit(e, "-")[[1]] %in% split_list(item$forbidden)), TRUE))) next
      break
    }
    text <- c("Vai dalla partenza P all'arrivo A con la strada più corta.",
              if (p$via == 1) "Passa dalla tappa 1." else if (p$via > 1) paste0("Passa dalle tappe in ordine: ", paste(seq_len(p$via), collapse = ", poi "), "."),
              if (p$closed) "Le strade con la X sono chiuse.", if (p$forbidden) "Non entrare nelle zone grigie.", "Non passare due volte dallo stesso incrocio.")
    message("[MP] percorso ", k, " trovato")
    rows[[k]] <- data.frame(item_type = if (k == 1) "practice" else "scored", order = if (k == 1) 1L else k - 1L,
      family = c("percorso_libero", "una_tappa", "tappe_in_ordine", "tappe_in_ordine")[p$via + 1], prompt = paste(text, collapse = " "), as.data.frame(item), route = paste(best[[1]], collapse = " "), route_length = p$steps)
  }
  df <- do.call(rbind, rows)
  df$difficulty_rank <- df$order
  df$difficulty_target <- c(-2.5, round(seq(-1.8, 2.3, length.out = 10), 2))
  df$scoring_key <- df$route
  df$max_points <- 2
  df$scoring_rubric <- "2 = percorso più corto che rispetta tutte le regole; 1 = rispetta tutte le regole ma è più lungo, oppure ha la lunghezza giusta con una sola violazione; 0 = due o più violazioni, o percorso incompleto."
  write_items(common(df, "MP", "chiave-rapida"), "MP")
}

# ============================================================ CL
build_CL <- function() {
  set.seed(2026122209)
  symbols <- c("○", "△", "□", "◆", "+", "★")
  make <- function(n) {
    repeat { key <- sample(rep(c("U", "D"), length.out = n)); if (max(rle(key)$lengths) <= 4) break }
    pos <- rep(NA_integer_, n); pos[key == "D"] <- sample(rep(1:4, length.out = sum(key == "D")))
    left <- right <- character(n)
    for (i in seq_len(n)) repeat {
      a <- sample(symbols, 4); b <- a
      if (key[i] == "D") b[pos[i]] <- sample(setdiff(symbols, a), 1)
      left[i] <- paste(a, collapse = ""); right[i] <- paste(b, collapse = "")
      if (!left[i] %in% left[seq_len(i - 1)]) break
    }
    data.frame(order = seq_len(n), left, right, key, changed_position = pos)
  }
  df <- rbind(cbind(item_type = "practice", make(10)), cbind(item_type = "scored", make(100)))
  write_items(data.frame(item_id = sprintf("CL-%s-%02d", ifelse(df$item_type == "scored", "SC", "PR"), df$order), subtest = "CL", df, source_status = "mock", review_status = "draft"), "CL")
}

# ============================================================ SS
build_SS <- function() {
  set.seed(2026122211)
  stopifnot(yaml::read_yaml(file.path(root, "spec", "subtests", "SS.yml"))$stimulus_composition$target_count == 100)
  comp <- yaml::read_yaml(file.path(root, "spec", "subtests", "SS.yml"))$stimulus_composition
  rows <- 20; cols <- 10
  distractors <- unlist(comp$distractor_counts)
  # Target sparsi: si parte da righe casuali e si scambiano celle finche
  # spariscono file lunghe, colonne lunghe e diagonali vistose.
  per_row <- sample(rep(4:6, c(6, 8, 6)))
  m <- t(vapply(per_row, function(k) sample(c(rep(TRUE, k), rep(FALSE, cols - k))), logical(cols)))
  runs <- function(v, limit) { q <- rle(v); sum(pmax(0, q$lengths[q$values] - limit)) }
  penalty <- function(m) {
    diagonals <- c(split(m, row(m) - col(m)), split(m, row(m) + col(m)))
    sum(apply(m, 1, runs, 3), apply(m, 2, runs, 4), vapply(diagonals, runs, 1, 4))
  }
  now <- penalty(m)
  while (now > 0) {
    i <- sample(rows, 1); j <- c(sample(which(m[i, ]), 1), sample(which(!m[i, ]), 1))
    q <- m; q[i, j] <- q[i, rev(j)]; new <- penalty(q)
    if (new <= now) { m <- q; now <- new }
  }
  token <- matrix(comp$target_token, rows, cols)
  repeat { # distrattori distribuiti fra le due meta del foglio
    token[!m] <- sample(rep(names(distractors), distractors))
    top <- table(factor(token[1:10, ], names(distractors))) / distractors
    if (all(top > .3 & top < .7)) break
  }
  main <- data.frame(item_type = "scored", row = as.vector(t(row(token))), column = as.vector(t(col(token))), token = as.vector(t(token)))
  pr <- c("circle_vertical", "square_vertical", "circle_horizontal", "circle_vertical", "triangle_vertical", "circle_vertical", "circle_horizontal", "circle_vertical", "square_horizontal", "circle_vertical",
          "triangle_horizontal", "circle_vertical", "circle_vertical", "circle_horizontal", "square_vertical", "circle_horizontal", "circle_vertical", "triangle_vertical", "circle_vertical", "circle_horizontal")
  df <- rbind(data.frame(item_type = "practice", row = rep(1:2, each = 10), column = rep(1:10, 2), token = pr), main)
  df$is_target <- as.integer(df$token == comp$target_token)
  write_items(data.frame(item_id = sprintf("SS-%s-%02d-%02d", ifelse(df$item_type == "scored", "SC", "PR"), df$row, df$column), subtest = "SS", df, source_status = "mock", review_status = "draft"), "SS")
}

# ============================================================ DM
build_DM <- function() {
  set.seed(2026122213)
  target <- c("linea.1475+punti.3", "cerchio.v.l+linea.258", "linea.7124+punti.9", "triangolo.v.l+punti.5", "semicerchio.v.l+linea.58", "linea.14863", "rettangolo.v.l+tratti.d.s", "linea.3578+cerchio.v.p1")
  foil <- c("linea.1475+punti.9", "cerchio.v.l+linea.456", "linea.7421+punti.9", "triangolo.v.l+tratti.h.s", "semicerchio.n.l+linea.58", "linea.74269", "rettangolo.v.l+tratti.a.s", "linea.3578+cerchio.n.p1")
  repeat { # i due membri di una coppia non sono mai vicini sulla tavola
    place <- sample(16); a <- place[1:8]; b <- place[9:16]
    near <- abs((a - 1) %/% 4 - (b - 1) %/% 4) + abs((a - 1) %% 4 - (b - 1) %% 4)
    if (all(near > 1) && all(table((a - 1) %/% 4) == 2)) break
  }
  df <- data.frame(item_id = c(sprintf("DM-SC-%02d", 1:8), sprintf("DM-DI-%02d", 1:8)), subtest = "DM", role = rep(c("target", "distractor"), each = 8), pair = rep(1:8, 2), board_position = place, code = c(target, foil), source_status = "mock", review_status = "draft")
  write_items(df[order(df$role != "target", df$pair), ], "DM")
}

if (sys.nframe() == 0L) {
  ids <- commandArgs(trailingOnly = TRUE)
  if (!length(ids)) ids <- c("MR", "RP", "MO", "MP", "CL", "SS", "DM")
  for (id in ids) get(paste0("build_", id))()
}
