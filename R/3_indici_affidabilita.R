#!/usr/bin/env Rscript

# Indici, QI, attendibilita e struttura fattoriale sul campione simulato.
#
#   Rscript R/3_indici_affidabilita.R

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
source(file.path(root, "R", "load_spec.R"))
suppressPackageStartupMessages(library(lavaan))
spec <- read_bii_spec(root)
OUT <- file.path(root, "norms_BII")
tasks <- unlist(spec$battery$subtest_order)
norms <- read.csv(file.path(OUT, "norme_subtest_SIMULATE.csv"))
first <- read.csv(file.path(OUT, "campione_grezzi_SIMULATO.csv"))
again <- read.csv(file.path(OUT, "campione_ripetizioni_SIMULATO.csv"))
composites <- c(lapply(spec$battery$indices, function(x) unlist(x$modes$complete)),
                lapply(spec$battery$quotients, function(x) unlist(x$components)))

# --- 1. Punteggi ponderati -------------------------------------------------------
to_pp <- function(raw, task) {
  t <- norms[norms$task == task, ]
  lo <- sort(unique(t$age_lo_m)); band_lo <- c(NA, lo)[findInterval(first$age_m, lo) + 1]
  t$PP[match(paste(band_lo, raw), paste(t$age_lo_m, t$grezzo))]
}
pp <- function(data, suffix) sapply(tasks, function(t) to_pp(data[[paste0(t, suffix)]], t))
PP <- pp(first, "_grezzo"); PP2 <- pp(again, "_grezzo_parallela"); PP3 <- pp(again, "_grezzo_retest")

# --- 2. Indici: somma dei PP -> M = 100, DS = 15 per gruppo d'eta ----------------
groups <- spec$battery$norming$index_age_groups
group <- NA_character_[seq_len(nrow(first))]
for (g in groups) group[first$age_m >= g$min_months & first$age_m <= g$max_months] <- g$id
standard <- function(m, id) {
  s <- rowSums(m[, composites[[id]]]); base <- rowSums(PP[, composites[[id]]])
  mu <- tapply(base, group, mean)[group]; sd_ <- tapply(base, group, sd)[group]
  as.vector(pmin(160, pmax(40, round(100 + 15 * (s - mu) / sd_))))
}
SS <- sapply(names(composites), function(id) standard(PP, id))
SS2 <- sapply(names(composites), function(id) standard(PP2, id))
SS3 <- sapply(names(composites), function(id) standard(PP3, id))

# --- 3. Attendibilita ------------------------------------------------------------
pair <- function(a, b) diag(cor(a, b, use = "pairwise.complete.obs"))
reliability <- rbind(
  data.frame(misura = tasks, tipo = "subtest", attendibilita = pair(PP, PP2), stabilita_1_mese = pair(PP, PP3), DS = 3),
  data.frame(misura = names(composites), tipo = "indice", attendibilita = pair(SS, SS2), stabilita_1_mese = pair(SS, SS3), DS = 15)
)
reliability$SEM <- reliability$DS * sqrt(1 - reliability$attendibilita)

# --- 4. Struttura fattoriale e omega gerarchico -----------------------------------
domains <- split(unlist(composites[names(spec$battery$indices)]), rep(vapply(spec$battery$indices, `[[`, "", "domain"), lengths(composites[names(spec$battery$indices)])))
measurement <- paste(names(domains), "=~", vapply(domains, paste, "", collapse = " + "), collapse = "\n")
d <- as.data.frame(PP)
models <- list(
  "Un solo fattore" = paste("g =~", paste(unlist(domains), collapse = " + ")),
  "Sei fattori correlati" = measurement,
  "Gerarchico (g + sei fattori)" = paste0(measurement, "\ng =~ ", paste(names(domains), collapse = " + "))
)
fits <- lapply(models, cfa, data = d, std.lv = TRUE, estimator = "MLR")
stopifnot(all(vapply(fits, lavInspect, TRUE, "converged")))
fit_table <- t(sapply(fits, fitMeasures, c("chisq.scaled", "df.scaled", "cfi.robust", "tli.robust", "rmsea.robust", "srmr", "bic")))

est <- standardizedSolution(fits[[3]])
first_order <- est[est$op == "=~" & est$lhs != "g", ]
second <- est[est$op == "=~" & est$lhs == "g", ]
g_on_factor <- setNames(second$est.std, second$rhs)
gl <- setNames(first_order$est.std * g_on_factor[first_order$lhs], first_order$rhs)
residual_factor <- first_order$est.std * sqrt(pmax(0, 1 - g_on_factor[first_order$lhs]^2))
sl <- data.frame(subtest = first_order$rhs, dominio = first_order$lhs, g = gl, dominio_senza_g = residual_factor, row.names = NULL)
# Quota della varianza del punteggio composito dovuta a g (omega gerarchico) e,
# per gli indici, quella dovuta al solo dominio.
R <- cor(PP, use = "pairwise.complete.obs")
omega <- function(ids, which) {
  j <- match(ids, sl$subtest); v <- sum(R[ids, ids])
  if (which == "g") sum(sl$g[j])^2 / v else sum(tapply(sl$dominio_senza_g[j], sl$dominio[j], sum)^2) / v
}
k <- match(names(composites), reliability$misura)
reliability$varianza_g <- reliability$varianza_dominio <- NA_real_
reliability$varianza_g[k] <- vapply(composites, omega, 1, "g")
reliability$varianza_dominio[k] <- vapply(composites, omega, 1, "dominio")
reliability$varianza_dominio[reliability$misura %in% names(spec$battery$quotients)] <- NA
num <- vapply(reliability, is.numeric, TRUE); reliability[num] <- round(reliability[num], 3)
write.csv(reliability, file.path(OUT, "attendibilita_SIMULATA.csv"), row.names = FALSE, na = "")
sl[3:4] <- round(sl[3:4], 3)
write.csv(sl, file.path(OUT, "saturazioni_SIMULATE.csv"), row.names = FALSE)

# --- 5. Tabelle degli indici, con intervallo di confidenza ------------------------
# Intervallo al 95% attorno al punteggio vero stimato (regressione alla media).
index_table <- do.call(rbind, lapply(names(composites), function(id) {
  ids <- composites[[id]]; base <- rowSums(PP[, ids]); r <- reliability$attendibilita[reliability$misura == id]
  do.call(rbind, lapply(groups, function(g) {
    x <- base[group == g$id]; s <- seq(length(ids), 19 * length(ids))
    ss <- pmin(160, pmax(40, round(100 + 15 * (s - mean(x)) / sd(x))))
    true <- 100 + r * (ss - 100); half <- 1.96 * 15 * sqrt(r * (1 - r))
    data.frame(indice = id, age_group = g$id, sommaPP = s, SS = ss, percentile = round(100 * pnorm((ss - 100) / 15), 1), IC95_inf = round(true - half), IC95_sup = round(true + half))
  }))
}))
write.csv(index_table, file.path(OUT, "norme_indici_SIMULATE.csv"), row.names = FALSE, fileEncoding = "UTF-8")

# --- 6. Differenze fra indici: quanto devono essere grandi, quanto sono rare ------
ids <- names(spec$battery$indices); pairs <- t(combn(ids, 2))
r <- setNames(reliability$attendibilita, reliability$misura)
gap <- abs(SS[, pairs[, 1]] - SS[, pairs[, 2]])
differences <- data.frame(indice_1 = pairs[, 1], indice_2 = pairs[, 2],
  differenza_critica_95 = ceiling(1.96 * 15 * sqrt(2 - r[pairs[, 1]] - r[pairs[, 2]])),
  superata_dal_10_percento = ceiling(apply(gap, 2, quantile, .90)), superata_dal_5_percento = ceiling(apply(gap, 2, quantile, .95)))
write.csv(differences, file.path(OUT, "differenze_indici_SIMULATE.csv"), row.names = FALSE)

colnames(PP) <- paste0(colnames(PP), "_PP"); colnames(SS) <- paste0(colnames(SS), "_SS")
write.csv(cbind(first[c("ID", "age_m", "age_y")], PP, SS), file.path(OUT, "campione_punteggi_SIMULATO.csv"), row.names = FALSE, na = "")
write.csv(round(R, 2), file.path(OUT, "correlazioni_SIMULATE.csv"))

con <- file(file.path(OUT, "analisi_fattoriale_SIMULATA.txt"), "w", encoding = "UTF-8")
writeLines(c("Dati SIMULATI (didattici): non sono evidenze sulla struttura dell'intelligenza.", "",
  capture.output(print(round(fit_table, 3))), "", "Saturazioni (Schmid-Leiman):", capture.output(print(sl, row.names = FALSE))), con)
close(con)

# --- 7. Da dove vengono questi file -----------------------------------------------
sources <- c(list.files(file.path(root, "spec"), "ya?ml$", recursive = TRUE, full.names = TRUE), list.files(file.path(root, "items", "source"), "csv$", full.names = TRUE), list.files(file.path(root, "R"), "^[1-3]_", full.names = TRUE))
# Impronta indipendente dai fine riga di Windows o Linux.
fingerprint <- function(f) { t <- tempfile(); con <- file(t, "wb"); writeLines(readLines(f, warn = FALSE), con, sep = "\n", useBytes = TRUE); close(con); unname(tools::md5sum(t)) }
write.csv(data.frame(file = sub(paste0(root, "/"), "", sources, fixed = TRUE), md5 = vapply(sources, fingerprint, ""), row.names = NULL), file.path(OUT, "manifest_SIMULATO.csv"), row.names = FALSE)
message("[OK] Indici, attendibilita e analisi fattoriale.")
