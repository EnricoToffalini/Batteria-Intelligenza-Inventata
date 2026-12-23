# Funzioni delle pagine del sito. Dati, figure e testi delle schede vengono dagli
# stessi file del manuale: qui c'e solo l'HTML.
FIG <- "fig"; WEB <- TRUE
source(file.path("..", "manual", "_setup.R"))
GITHUB <- "https://github.com/EnricoToffalini/BII-Batteria-Intelligenza-Inventata/blob/main/"

html <- function(...) cat("\n```{=html}\n", ..., "\n```\n\n", sep = "")
h <- function(x) { x <- gsub("&", "&amp;", as.character(x), fixed = TRUE); gsub("<", "&lt;", x, fixed = TRUE) }
num2 <- function(x) ifelse(is.na(x), "–", formatC(x, format = "f", digits = 2, decimal.mark = ","))
avviso <- function(titolo, testo) html("<div class=\"avviso\"><p class=\"avviso-titolo\">", titolo, "</p><p>", gsub("\\*\\*(.+?)\\*\\*", "<strong>\\1</strong>", testo, perl = TRUE), "</p></div>")
figura_web <- function(path, testo, alt, width = "100%") html("<figure class=\"figura\"><img src=\"", path, "\" alt=\"", h(alt), "\" style=\"max-width:", width, "\"><figcaption>", h(testo), "</figcaption></figure>")
tabella <- function(d, align = NULL) { cat("\n\n::: {.tabella}\n\n"); print(knitr::kable(d, format = "pipe", align = align, row.names = FALSE)); cat("\n\n:::\n\n") }

# --- le funzioni del manuale, in HTML --------------------------------------------
# Stessi nomi e argomenti di manual/_setup.R; quelli che riguardano la carta
# (widths, size, pad, whole) qui non servono.
figura <- function(path, testo, width = "100%", alt = "") figura_web(path, testo, alt, width)
appendice <- function(titolo, id) cat("\n\n# ", titolo, " {.unnumbered #", id, "}\n\n", sep = "")
file_pdf <- function(x) gsub("([A-Za-z0-9_]+\\.pdf)", "[\\1](stampa/\\1)", x)
tab <- function(df, widths = NULL, align = NULL, header = names(df), title = "", gruppi = NULL, richiudi = FALSE, ...) {
  if (is.null(align)) align <- ifelse(vapply(df, is.numeric, TRUE), "right", "left")
  df[] <- lapply(df, function(v) if (is.numeric(v)) format(v, trim = TRUE) else gsub("<", "&lt;", v, fixed = TRUE))
  if (length(gruppi)) header[-1] <- paste0(rep(gruppi[-1], each = 3), "<br>", header[-1])
  names(df) <- header
  if (richiudi) html("<details class=\"norme\"><summary>", title, "</summary>")
  tabella(df, substr(align, 1, 1))
  if (richiudi) html("</details>")
}
chiave_mosaici <- function() {
  b <- bank("MO"); b <- b[b$item_type == "scored", ]
  html("<div class=\"mosaici\">", paste0("<div><img src=\"", mapply(mosaic_svg, b$target, seq_len(nrow(b))), "\" alt=\"Mosaico ", seq_len(nrow(b)), ": ", b$target, "\"><strong>", seq_len(nrow(b)), "</strong> <small>", b$n_tiles, " tasselli</small></div>", collapse = ""), "</div>")
}

# Scheda di un subtest: nel manuale senza collegamenti, nella pagina Subtest con.
scheda <- function(id, altro = "") {
  prova <- function(i) paste0("«", h(bank(i)$prompt[1]), "»")
  testi <- c(SP = prova("SP"), CS = prova("CS"), QS = prova("QS"), RS = "«Scarpa sta a piede come guanto sta a…»<br>mano · testa · gamba · collo",
    SM = "1 – 9 → 9 – 1<br>(a ritroso)", CR = "treno … foglia<br>poi, dopo 15 minuti:<br>treno … ?")
  esempio <- if (id %in% names(testi)) paste0("<div class=\"testo\"><span>", testi[[id]], "</span></div>") else paste0("<img src=\"", example_svg(id), "\" alt=\"Esempio di stimolo di ", h(name_of(id)), "\">")
  dati <- dati_scheda(id)
  html("<div class=\"scheda\"><dl>", paste0("<dt>", names(dati), "</dt><dd>", h(dati), "</dd>", collapse = ""),
    altro, "</dl><div class=\"esempio\">", esempio, "<small>", nota_esempio(id), "</small></div></div>")
}
scheda_web <- function(id) {
  cat("\n\n### ", id, " – ", name_of(id), "\n\n", sep = "")
  scheda(id, paste0("<dt>Manuale</dt><dd><a href=\"manuale.html#somm-", id, "\">somministrazione</a> · <a href=\"manuale.html#corr-", if (id %in% c("CL", "SS", "DM")) "tempo_e_memoria" else id, "\">correzione</a></dd>",
    "<dt>Fonti</dt><dd><a href=\"", GITHUB, "items/source/", id, ".csv\">item</a> · <a href=\"", GITHUB, "items/design/", id, ".md\">progetto</a></dd>"))
}

# Le miniature le prepara R/build_site.R dai PDF in stampa/.
stampati <- function(d) html("<div class=\"stampati\">", paste0("<a class=\"stampato\" href=\"stampa/", d$file, ".pdf\"><span class=\"pagina\"><img src=\"fig/pagina_", d$file, ".png\" alt=\"\"></span><span class=\"testo\"><strong>", h(d$titolo), "</strong>", h(d$testo), "<small>", h(d$copie), "</small></span></a>", collapse = "\n"), "</div>")
