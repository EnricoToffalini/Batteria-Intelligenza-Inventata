#!/usr/bin/env Rscript

# Campione di standardizzazione SIMULATO, a partire dai singoli item.
#
#   Rscript R/1_simula_campione.R
#
# Per ogni persona: eta -> abilita latenti (g + fattore + specifico) -> risposte
# agli item -> regole di somministrazione della spec -> punteggio grezzo.
# Nessun dato e reale. I parametri sono ipotesi, scelte perche i risultati
# somiglino a quelli tipici delle batterie Wechsler descritti in letteratura.

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
suppressWarnings(RNGversion("4.0.0"))
SEED <- 20261222
N_PER_MONTH <- 10

# --- 1. Struttura delle differenze individuali --------------------------------
# g = saturazione in g; s = saturazione nel fattore di dominio (oltre g).
# Il resto della varianza e specifico del subtest.
loadings <- read.table(header = TRUE, text = "
task factor   g   s
SP   Gc     .74 .42
RS   Gc     .74 .38
CS   Gc     .64 .42
MR   Gf     .76 .28
RR   Gf     .73 .28
QS   Gf     .70 .28
MO   Gv     .63 .40
RP   Gv     .62 .40
MP   Gv     .57 .35
SM   Gwm    .61 .42
PG   Gwm    .54 .42
CL   Gs     .40 .62
SS   Gs     .40 .62
CR   Glr    .52 .45
DM   Glr    .45 .45
")

# --- 2. Sviluppo ----------------------------------------------------------------
# Media dell'abilita a 6 e a 22 anni, e velocita (k alto = plateau precoce).
# Gf, Gwm e Gs crescono in fretta e poi si fermano; Gc continua piu a lungo.
growth <- read.table(header = TRUE, row.names = 1, text = "
factor  from   to    k
Gc     -1.70 1.45 1.2
Gf     -1.55 1.20 2.6
Gv     -1.50 1.15 2.4
Gwm    -1.50 1.20 2.4
Gs     -1.60 1.25 2.4
Glr    -1.20 1.00 2.2
")
SD_THETA <- 0.95   # differenze fra coetanei, in unita di difficoltà degli item
SLOPE <- 1.7       # discriminazione degli item
STEP <- 0.55       # distanza fra le soglie degli item 0/1/2
STABILITY <- 0.95  # correlazione delle abilita latenti a un mese di distanza

mean_theta <- function(age_months, factor) {
  p <- growth[factor, ]; t <- (age_months - 72) / (263 - 72)
  p$from + (p$to - p$from) * (1 - exp(-p$k * t)) / (1 - exp(-p$k))
}

simulate_latent <- function(age_months) {
  n <- length(age_months)
  g <- rnorm(n)
  domain <- sapply(rownames(growth), function(f) rnorm(n))
  sapply(seq_len(nrow(loadings)), function(j) {
    l <- loadings[j, ]
    l$g * g + l$s * domain[, l$factor] + sqrt(1 - l$g^2 - l$s^2) * rnorm(n)
  }) |> `colnames<-`(loadings$task)
}

# --- 3. Dalle abilita ai punteggi grezzi ----------------------------------------
simulate_task <- function(task, z, age_months, root) {
  engine <- new.env(); sys.source(file.path(root, "R", "administer.R"), envir = engine)
  st <- engine$bii_spec(root)$subtests[[task]]
  theta <- mean_theta(age_months, loadings$factor[loadings$task == task]) + SD_THETA * z
  n <- length(theta)
  if (task == "CL") { # righe completate in 2 minuti e pochi errori
    done <- pmin(100, pmax(1, round(42 + 14 * theta + rnorm(n, 0, 3.5))))
    errors <- rbinom(n, done, plogis(-3.2 - 0.4 * theta))
    return(pmax(0, done - 2 * errors))
  }
  if (task == "SS") { # bersagli barrati in 90 secondi e falsi allarmi
    hits <- pmin(100, pmax(0, round(45 + 14 * theta + rnorm(n, 0, 5))))
    return(pmax(0, hits - rpois(n, exp(0.1 - 0.4 * theta))))
  }
  if (task == "DM") { # riconoscimento: al massimo otto figure indicate
    hits <- rbinom(n, 8, plogis(0.6 + 0.9 * theta))
    false_alarms <- pmin(8 - hits, rbinom(n, 8, plogis(-1.9 - 0.3 * theta)))
    return(pmax(0, hits - false_alarms))
  }
  context <- engine$load_item_bank(task, root)
  difficulty <- as.numeric(context$items$difficulty_target)
  top <- max(engine$bii_item_scores(st))
  options <- length(grep("^option_[a-e]$", names(context$items)))
  # Chi non sa la risposta a scelta multipla a volte indovina.
  guess <- if (task == "CR") 0.25 else if (options > 0) 0.8 / options else 0
  scores <- sapply(difficulty, function(b) {
    u <- runif(n); thresholds <- if (top == 1) b else b + c(-STEP, STEP)
    x <- rowSums(sapply(thresholds, function(h) u < plogis(SLOPE * (theta - h))))
    ifelse(x == 0 & runif(n) < guess, 1, x)
  })
  eligible <- if (is.null(st$age_eligibility_months)) c(72, 263) else unlist(st$age_eligibility_months)
  vapply(seq_len(n), function(i) {
    if (age_months[i] < eligible[1] || age_months[i] > eligible[2]) return(NA_real_)
    sum(engine$route_subtest(task, scores[i, ], age_months[i], context = context)$assigned_score)
  }, numeric(1))
}

# --- 4. Tre somministrazioni simulate -------------------------------------------
# prima:    il campione normativo
# parallela: stesse abilita, nuovi errori casuali -> attendibilita
# retest:   abilita leggermente cambiate dopo un mese -> stabilita
set.seed(SEED)
age_months <- rep(72:263, each = N_PER_MONTH)
z <- simulate_latent(age_months)
z_retest <- STABILITY * z + sqrt(1 - STABILITY^2) * simulate_latent(age_months)

jobs <- expand.grid(task = loadings$task, occasion = c("prima", "parallela", "retest"), stringsAsFactors = FALSE)
run_job <- function(k) {
  suppressWarnings(RNGversion("4.0.0")); set.seed(SEED + k)
  source_z <- if (jobs$occasion[k] == "retest") z_retest else z
  simulate_task(jobs$task[k], source_z[, jobs$task[k]], age_months, root)
}
cl <- parallel::makeCluster(7)
parallel::clusterExport(cl, ls())
raw <- parallel::parLapplyLB(cl, seq_len(nrow(jobs)), run_job, chunk.size = 1)
parallel::stopCluster(cl)

out <- data.frame(ID = seq_along(age_months), age_m = age_months, age_y = round(age_months / 12, 3))
for (k in seq_len(nrow(jobs))) {
  suffix <- c(prima = "_grezzo", parallela = "_grezzo_parallela", retest = "_grezzo_retest")[[jobs$occasion[k]]]
  out[[paste0(jobs$task[k], suffix)]] <- raw[[k]]
}
first <- c("ID", "age_m", "age_y", paste0(loadings$task, "_grezzo"))
write.csv(out[first], file.path(root, "norms_BII", "campione_grezzi_SIMULATO.csv"), row.names = FALSE, na = "")
write.csv(out[c("ID", "age_m", "age_y", setdiff(names(out), first))], file.path(root, "norms_BII", "campione_ripetizioni_SIMULATO.csv"), row.names = FALSE, na = "")
message("[OK] Campione simulato: ", nrow(out), " persone, ", nrow(loadings), " subtest.")
