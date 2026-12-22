# Le norme simulate devono coprire tutti i subtest e tutte le eta, ed essere
# plausibili: PP con media 10 e DS 3 a ogni eta, crescenti con il grezzo,
# decrescenti con l'eta a parita di grezzo. L'ultimo controllo protegge da un
# errore vero: nella prima versione le tabelle non dipendevano dall'eta.

spec_env <- new.env(); sys.source(file.path(root, "R", "load_spec.R"), envir = spec_env)
spec <- spec_env$read_bii_spec(root)
read <- function(f) utils::read.csv(file.path(root, "norms_BII", f), stringsAsFactors = FALSE)
norms <- read("norme_subtest_SIMULATE.csv"); scored <- read("campione_punteggi_SIMULATO.csv")
raw <- read("campione_grezzi_SIMULATO.csv"); indices <- read("norme_indici_SIMULATE.csv"); rel <- read("attendibilita_SIMULATA.csv")
check <- function(ok, ...) if (!isTRUE(ok)) stop(..., call. = FALSE)
ids <- unlist(spec$battery$subtest_order)
check(setequal(unique(norms$task), ids), "Le norme non coprono tutti i subtest.")
summary_rows <- list()
for (id in ids) {
  st <- spec$subtests[[id]]; n <- norms[norms$task == id, ]
  ages <- if (is.null(st$age_eligibility_months)) c(72, 263) else unlist(st$age_eligibility_months)
  bands <- unique(n[c("age_lo_m", "age_hi_m")])
  check(min(bands$age_lo_m) == ages[1] && max(bands$age_hi_m) == ages[2] && all(bands$age_lo_m[-1] == bands$age_hi_m[-nrow(bands)] + 1), id, ": fasce d'eta mancanti.")
  check(nrow(n) == nrow(bands) * (st$scoring$raw_max + 1), id, ": range grezzo diverso dalla spec.")
  for (b in split(n, n$age_lo_m)) check(!is.unsorted(b$PP) && identical(as.integer(b$grezzo), 0:as.integer(st$scoring$raw_max)), id, ": PP non crescente con il grezzo.")
  same_raw <- vapply(split(n, n$grezzo), function(x) { x <- x[order(x$age_lo_m), ]; sum(diff(x$PP) > 0) }, 1)
  check(sum(same_raw) <= 0.01 * nrow(n), id, ": a parita di grezzo il PP cresce con l'eta (", sum(same_raw), " casi).")
  middle <- n[n$grezzo == round(st$scoring$raw_max / 2), ]
  check(middle$PP[1] - middle$PP[nrow(middle)] >= 3, id, ": le norme non cambiano abbastanza con l'eta.")
  pp <- scored[[paste0(id, "_PP")]]; year <- raw$age_m %/% 12
  m <- tapply(pp, year, mean, na.rm = TRUE); m <- m[is.finite(m)]
  check(abs(mean(pp, na.rm = TRUE) - 10) < .3 && all(abs(m - 10) < 1), id, ": media dei PP lontana da 10 in qualche eta.")
  check(abs(stats::sd(pp, na.rm = TRUE) - 3) < .35, id, ": DS dei PP lontana da 3.")
  g <- tapply(raw[[paste0(id, "_grezzo")]], year, mean, na.rm = TRUE)
  summary_rows[[id]] <- data.frame(M = round(mean(pp, na.rm = TRUE), 2), DS = round(stats::sd(pp, na.rm = TRUE), 2), grezzo_9 = round(g[["9"]], 1), grezzo_6 = round(g[["6"]], 1), grezzo_21 = round(g[["21"]], 1),
    minimo_primo_anno = min(n$PP[n$age_lo_m == ages[1]]), massimo_adulti = max(n$PP[n$age_hi_m == 263]), errori_eta = sum(same_raw))
}
if (Sys.getenv("BII_DETTAGLI") != "") print(do.call(rbind, summary_rows))

for (id in c(names(spec$battery$indices), names(spec$battery$quotients))) {
  ss <- scored[[paste0(id, "_SS")]]
  check(abs(mean(ss) - 100) < 1 && abs(stats::sd(ss) - 15) < 1, id, ": SS diverso da M = 100, DS = 15.")
  check(abs(stats::cor(ss, raw$age_m)) < .05, id, ": il punteggio standard dipende dall'eta.")
  n <- indices[indices$indice == id, ]
  check(all(n$IC95_inf <= n$IC95_sup) && !anyNA(n), id, ": intervalli di confidenza non validi.")
}
r <- stats::setNames(rel$attendibilita, rel$misura)
check(r[["QI_totale"]] == max(r) && r[["QI_totale"]] > .90, "Il QI totale deve essere la misura piu attendibile (> .90).")
check(all(rel$varianza_g[rel$misura %in% names(spec$battery$indices)] < rel$varianza_g[rel$misura == "QI_totale"]), "g deve pesare nel QI totale piu che in ogni indice.")

# Norme e item bank devono appartenere alla stessa versione.
manifest <- read("manifest_SIMULATO.csv")
fingerprint <- function(f) { t <- tempfile(); con <- file(t, "wb"); writeLines(readLines(f, warn = FALSE), con, sep = "\n", useBytes = TRUE); close(con); unname(tools::md5sum(t)) }
changed <- manifest$file[vapply(manifest$file, function(f) !file.exists(file.path(root, f)) || fingerprint(file.path(root, f)) != manifest$md5[manifest$file == f], TRUE)]
if (length(changed)) message("[ATTENZIONE] Norme calcolate prima dell'ultima modifica di: ", paste(changed, collapse = ", "), ". Rilanciare R/rebuild_all.R.")
