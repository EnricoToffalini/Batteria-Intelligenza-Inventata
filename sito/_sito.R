# Funzioni delle pagine del sito. Dati, figure e testi delle schede vengono dagli
# stessi file del manuale: qui c'e solo l'HTML.
FIG <- "fig"
source(file.path("..", "manual", "_setup.R"))
GITHUB <- "https://github.com/EnricoToffalini/BII-Batteria-Intelligenza-Inventata/blob/main/"

html <- function(...) cat("\n```{=html}\n", ..., "\n```\n\n", sep = "")
h <- function(x) { x <- gsub("&", "&amp;", as.character(x), fixed = TRUE); gsub("<", "&lt;", x, fixed = TRUE) }
num2 <- function(x) ifelse(is.na(x), "–", formatC(x, format = "f", digits = 2, decimal.mark = ","))
avviso <- function(titolo, testo) html("<div class=\"avviso\"><p class=\"avviso-titolo\">", titolo, "</p><p>", testo, "</p></div>")
figura_web <- function(path, testo, alt, width = "100%") html("<figure class=\"figura\"><img src=\"", path, "\" alt=\"", h(alt), "\" style=\"max-width:", width, "\"><figcaption>", h(testo), "</figcaption></figure>")
tabella <- function(d, align = NULL) { cat("\n\n::: {.tabella}\n\n"); print(knitr::kable(d, format = "pipe", align = align, row.names = FALSE)); cat("\n\n:::\n\n") }

scheda_web <- function(id) {
  prova <- function(i) paste0("«", h(bank(i)$prompt[1]), "»")
  testi <- c(SP = prova("SP"), CS = prova("CS"), QS = prova("QS"), RS = "«Scarpa sta a piede come guanto sta a…»<br>mano · testa · gamba · collo",
    SM = "1 – 9 → 9 – 1<br>(a ritroso)", CR = "treno … foglia<br>poi, dopo 15 minuti:<br>treno … ?")
  esempio <- if (id %in% names(testi)) paste0("<div class=\"testo\"><span>", testi[[id]], "</span></div>") else paste0("<img src=\"", example_svg(id), "\" alt=\"Esempio di stimolo di ", h(name_of(id)), "\">")
  dati <- dati_scheda(id)[c("Misura", "Ruolo", "Grezzo", "Durata")]
  cat("\n\n### ", id, " – ", name_of(id), "\n\n", sep = "")
  html("<div class=\"scheda\"><dl>", paste0("<dt>", names(dati), "</dt><dd>", h(dati), "</dd>", collapse = ""),
    "<dt>Fonti</dt><dd><a href=\"", GITHUB, "items/source/", id, ".csv\">item</a> · <a href=\"", GITHUB, "items/rubrics/", if (id %in% c("CL", "SS", "DM")) "tempo_e_memoria" else id, ".md\">correzione</a> · <a href=\"", GITHUB, "items/design/", id, ".md\">progetto</a></dd>",
    "</dl><div class=\"esempio\">", esempio, "<small>", nota_esempio(id), "</small></div></div>")
}

# Le miniature le prepara R/build_site.R dai PDF in stampa/.
stampati <- function(d) html("<div class=\"stampati\">", paste0("<a class=\"stampato\" href=\"stampa/", d$file, ".pdf\"><span class=\"pagina\"><img src=\"fig/pagina_", d$file, ".png\" alt=\"\"></span><span class=\"testo\"><strong>", h(d$titolo), "</strong>", h(d$testo), "<small>", h(d$copie), "</small></span></a>", collapse = "\n"), "</div>")
