#!/usr/bin/env Rscript

# Norme dei subtest: da punteggio grezzo a punteggio ponderato (M = 10, DS = 3).
#
#   Rscript R/2_norme_subtest.R
#
# Continuous norming con GAMLSS: distribuzione beta-binomiale, media monotona
# crescente con l'eta, dispersione che puo variare con l'eta. Il modello usa
# l'eta continua; le tabelle si leggono al centro di ogni fascia.

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
source(file.path(root, "R", "load_spec.R"))
spec <- read_bii_spec(root)
sample_raw <- read.csv(file.path(root, "norms_BII", "campione_grezzi_SIMULATO.csv"))

bands <- do.call(rbind, lapply(spec$battery$norming$task_age_band_segments, function(s) {
  lo <- seq(s$min_months, s$max_months, by = s$width_months)
  data.frame(age_lo_m = lo, age_hi_m = lo + s$width_months - 1)
}))
ym <- function(m) sprintf("%d;%d", m %/% 12, m %% 12)
bands$age_band <- paste0(ym(bands$age_lo_m), "-", ym(bands$age_hi_m))

norm_task <- function(task, raw, age_y, bands, max_score) {
  library(gamlss)
  d <- data.frame(age_y = age_y, y = raw, miss = max_score - raw)
  d <- d[!is.na(d$y), ]
  bands <- bands[bands$age_lo_m >= floor(min(d$age_y) * 12 + 0.01), ]
  fit <- gamlss(cbind(y, miss) ~ pbm(age_y, mono = "up"), sigma.formula = ~ pb(age_y),
                family = BB, data = d, control = gamlss.control(trace = FALSE, n.cyc = 60))
  p <- predictAll(fit, newdata = data.frame(age_y = (bands$age_lo_m + bands$age_hi_m + 1) / 24), data = d)
  out <- merge(bands, data.frame(grezzo = 0:max_score))
  k <- match(out$age_band, bands$age_band)
  below <- ifelse(out$grezzo == 0, 0, pBB(pmax(out$grezzo - 1, 0), p$mu[k], p$sigma[k], max_score))
  # Percentile a meta intervallo: meta di chi ottiene lo stesso punteggio sta sotto.
  mid <- (below + pBB(out$grezzo, p$mu[k], p$sigma[k], max_score)) / 2
  out$percentile <- round(100 * mid, 1)
  out$PP <- pmin(19, pmax(1, round(10 + 3 * qnorm(mid))))
  cbind(task = task, out[order(out$age_lo_m, out$grezzo), c("age_band", "age_lo_m", "age_hi_m", "grezzo", "percentile", "PP")])
}

tasks <- unlist(spec$battery$subtest_order)
cl <- parallel::makeCluster(7)
parallel::clusterExport(cl, c("sample_raw", "bands", "spec", "norm_task"))
tables <- parallel::parLapplyLB(cl, tasks, function(t) {
  suppressPackageStartupMessages(norm_task(t, sample_raw[[paste0(t, "_grezzo")]], sample_raw$age_y, bands, spec$subtests[[t]]$scoring$raw_max))
}, chunk.size = 1)
parallel::stopCluster(cl)

tables <- do.call(rbind, tables)
write.csv(tables, file.path(root, "norms_BII", "norme_subtest_SIMULATE.csv"), row.names = FALSE, fileEncoding = "UTF-8")
message("[OK] Norme dei subtest: ", length(tasks), " subtest, ", nrow(bands), " fasce d'eta.")
