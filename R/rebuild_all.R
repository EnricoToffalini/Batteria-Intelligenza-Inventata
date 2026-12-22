#!/usr/bin/env Rscript

# Rigenera tutto cio che deriva da spec/, items/, manual/ e sito/ (circa un minuto e mezzo).
#
#   Rscript R/rebuild_all.R
#
# Non tocca gli item: build_visual_items.R va lanciato a mano e solo per
# ricreare un banco da zero. I passi di uno stesso gruppo sono indipendenti e
# girano insieme; un gruppo parte quando il precedente e finito.

root <- normalizePath(".", winslash = "/", mustWork = TRUE)
if (!dir.exists(file.path(root, "spec"))) stop("Lanciare lo script dalla cartella principale del repository.")
groups <- list(
  "chiavi e moduli" = c("R/build_rubric_keys.R", "R/build_record_forms.R"),
  "campione e libretti" = c("R/1_simula_campione.R", "R/build_booklets.R"),
  "norme dei subtest e controllo delle regole" = c("R/2_norme_subtest.R", "R/routing_qa.R"),
  "indici e attendibilita" = "R/3_indici_affidabilita.R",
  "manuale e protocollo" = "R/build_manual.R",
  "sito" = "R/build_site.R"
)
run_step <- function(script) {
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), shQuote(script), stdout = TRUE, stderr = TRUE))
  list(ok = is.null(attr(out, "status")), out = out)
}
for (name in names(groups)) {
  message("[", name, "]")
  cl <- parallel::makeCluster(length(groups[[name]]))
  results <- parallel::parLapply(cl, file.path(root, groups[[name]]), run_step)
  parallel::stopCluster(cl)
  for (i in seq_along(results)) {
    message(if (results[[i]]$ok) "  ok      " else "  ERRORE  ", groups[[name]][i])
    if (!results[[i]]$ok) stop(paste(utils::tail(results[[i]]$out, 15), collapse = "\n"), call. = FALSE)
  }
}
message("[OK] Tutto rigenerato. Ora: Rscript tests/run_all.R")
