# Gli stimoli visivi devono avere una e una sola risposta corretta, e la chiave
# deve essere quella giusta. Il test ricalcola le soluzioni dai CSV: chi
# modifica un item a mano scopre qui se la chiave e ancora valida.

builder <- new.env(parent = globalenv())
old <- setwd(root); sys.source(file.path(root, "R", "build_visual_items.R"), envir = builder); setwd(old)
bank <- function(id) utils::read.csv(file.path(root, "items", "source", paste0(id, ".csv")), stringsAsFactors = FALSE, encoding = "UTF-8", colClasses = "character", na.strings = character())
check <- function(ok, ...) if (!isTRUE(ok)) stop(..., call. = FALSE)
option <- function(it, letter) it[[paste0("option_", tolower(letter))]]

# --- MR: struttura, codici disegnabili, soluzione delle combinazioni ---------
mr <- bank("MR")
grDevices::cairo_pdf(tempfile(fileext = ".pdf")); builder$open_page() # lo stesso dispositivo dei libretti
marks <- function(code, type) {
  hit <- grep(paste0("^", type), strsplit(code, "+", fixed = TRUE)[[1]], value = TRUE)
  if (length(hit)) sort(strsplit(strsplit(hit, ".", fixed = TRUE)[[1]][2], "")[[1]]) else character()
}
rules <- list(
  union = union, minus = setdiff, common = intersect,
  xor = function(a, b) c(setdiff(a, b), setdiff(b, a))
)
solved <- 0
for (i in seq_len(nrow(mr))) {
  it <- mr[i, ]; rows <- strsplit(strsplit(it$stimulus, "/", fixed = TRUE)[[1]], "|", fixed = TRUE)
  n <- length(rows); cells <- unlist(rows)
  check(n %in% 2:3 && all(lengths(rows) == n), it$item_id, ": matrice non quadrata.")
  check(sum(cells == "?") == 1 && cells[n * n] == "?", it$item_id, ": il '?' deve stare in basso a destra.")
  opts <- vapply(LETTERS[1:5], function(l) option(it, l), "")
  check(!anyDuplicated(opts), it$item_id, ": opzioni duplicate.")
  for (code in c(cells, opts)) builder$draw_cell(code, 50, 50, 30)
  for (type in c("tratti", "punti")) if (it$family == "combinazione" && grepl(type, cells[1])) {
    f <- Filter(function(f) all(vapply(rows[1:2], function(r) setequal(f(marks(r[1], type), marks(r[2], type)), marks(r[3], type)), TRUE)), rules)
    expected <- unique(lapply(f, function(f) sort(f(marks(rows[[3]][1], type), marks(rows[[3]][2], type)))))
    check(length(expected) == 1, it$item_id, ": nessuna regola o piu regole compatibili con le prime due righe.")
    fits <- vapply(opts, function(o) setequal(marks(o, type), expected[[1]]), TRUE)
    # Con una cornice possono esserci due opzioni con i segni giusti: decide la cornice.
    if (!grepl("+", cells[1], fixed = TRUE)) check(sum(fits) == 1, it$item_id, ": piu opzioni soddisfano la regola.")
    check(fits[[it$correct_answer]], it$item_id, ": la chiave non segue la regola.")
    solved <- solved + 1
  }
  # Distribuzioni con tre forme semplici: la forma corretta e quella mancante.
  if (it$family == "distribuzione") {
    head_shape <- function(x) sub("\\..*$", "", x)
    expected <- setdiff(head_shape(rows[[1]]), head_shape(rows[[3]][1:2]))
    check(head_shape(option(it, it$correct_answer)) == expected, it$item_id, ": la forma corretta non completa la riga.")
  }
}
check(solved >= 5, "MR: troppo poche combinazioni ricalcolate.")

# --- RP: solo la risposta corretta e una rotazione del modello ----------------
rp <- bank("RP")
for (i in seq_len(nrow(rp))) {
  it <- rp[i, ]
  same <- vapply(LETTERS[1:4], function(l) {
    o <- option(it, l)
    if (it$family == "solido") return(builder$cube_class(builder$parse_cubes(o)) == builder$cube_class(builder$parse_cubes(it$stimulus)))
    if (it$family == "vista") {
      q <- strsplit(it$stimulus, ">", fixed = TRUE)[[1]]; m <- builder$parse_grid(q[1])$m
      h <- if (q[2] == "F") apply(m, 2, max) else rev(apply(m, 1, max))
      return(identical(unname(colSums(builder$parse_grid(o)$m)), as.numeric(h)) || all(colSums(builder$parse_grid(o)$m) == h))
    }
    builder$grid_class(builder$parse_grid(o)$m) == builder$grid_class(builder$parse_grid(it$stimulus)$m)
  }, TRUE)
  check(identical(names(which(same)), it$correct_answer), it$item_id, ": soluzioni ", paste(names(which(same)), collapse = ","), " ma chiave ", it$correct_answer, ".")
}

# --- MO: figure costruibili con il kit stampato -------------------------------
mo <- bank("MO")
for (i in seq_len(nrow(mo))) {
  tiles <- strsplit(gsub("/", "", mo$target[i]), "")[[1]]
  check(length(tiles) == as.integer(mo$n_tiles[i]) && sqrt(length(tiles)) %% 1 == 0, mo$item_id[i], ": numero di tasselli errato.")
  check(all(tiles %in% c("N", "B", 1:4)), mo$item_id[i], ": tassello sconosciuto.")
  check(max(sum(tiles == "N"), sum(tiles == "B"), sum(tiles %in% 1:4)) <= 16, mo$item_id[i], ": servono piu tasselli di quelli del kit.")
}

# --- MP: percorso piu corto unico e uguale alla chiave ------------------------
mp <- bank("MP")
for (i in seq_len(nrow(mp))) {
  best <- builder$shortest_route(as.list(mp[i, ]), as.integer(mp$route_length[i]) + 2)
  check(length(best) == 1, mp$item_id[i], ": il percorso piu corto non e unico.")
  check(paste(best[[1]], collapse = " ") == mp$route[i], mp$item_id[i], ": chiave diversa dal percorso ricalcolato.")
}

# --- CL, SS, DM ---------------------------------------------------------------
spec_env <- new.env(); sys.source(file.path(root, "R", "load_spec.R"), envir = spec_env)
spec <- spec_env$read_bii_spec(root)
cl <- bank("CL"); s <- cl[cl$item_type == "scored", ]
check(nrow(s) == spec$subtests$CL$n_scored_items && sum(s$key == "U") == 50, "CL: servono 100 coppie, 50 uguali.")
check(all((cl$left == cl$right) == (cl$key == "U")), "CL: chiave incoerente con le stringhe.")
check(all(unlist(strsplit(c(cl$left, cl$right), "")) %in% unlist(spec$subtests$CL$symbol_vocabulary)), "CL: simbolo fuori vocabolario.")
differences <- mapply(function(a, b) sum(strsplit(a, "")[[1]] != strsplit(b, "")[[1]]), cl$left, cl$right)
check(all(differences == (cl$key == "D")), "CL: le coppie diverse devono differire di un solo simbolo.")
check(max(rle(s$key)$lengths) <= 4, "CL: piu di quattro risposte uguali di seguito.")

ss <- bank("SS"); s <- ss[ss$item_type == "scored", ]
composition <- spec$subtests$SS$stimulus_composition
expected <- c(stats::setNames(composition$target_count, composition$target_token), unlist(composition$distractor_counts))
check(nrow(s) == spec$subtests$SS$stimulus_count && all(table(s$token)[names(expected)] == expected), "SS: composizione diversa dalla spec.")
check(all((ss$token == composition$target_token) == (ss$is_target == "1")), "SS: colonna is_target incoerente.")
has <- function(x) sum(expected[grepl(x, names(expected))])
check(composition$target_count - (has("circle") - composition$target_count) <= 60 && composition$target_count - (has("vertical") - composition$target_count) <= 60,
      "SS: guardare una sola caratteristica non deve superare 60 punti.")

dm <- bank("DM")
check(sum(dm$role == "target") == 8 && sum(dm$role == "distractor") == 8 && setequal(as.integer(dm$board_position), 1:16), "DM: servono 8 bersagli e 8 distrattori in 16 posizioni.")
check(!anyDuplicated(dm$code), "DM: disegni ripetuti.")
for (code in dm$code) builder$draw_cell(code, 50, 50, 30)
invisible(grDevices::dev.off())
