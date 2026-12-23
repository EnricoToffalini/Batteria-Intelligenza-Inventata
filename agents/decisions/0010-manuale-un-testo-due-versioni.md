# 0010 — Manuale: un testo, due versioni

Data: 2026-12-23. Stato: adottata.

## Decisione

- Il testo del manuale è in un solo file, `manual/_manuale.qmd`. Due file brevi lo
  includono: `manual/manuale.qmd` per il PDF e `sito/manuale.qmd` per il sito.
- Le parti che cambiano aspetto (tabelle, figure, riquadri, schede) passano da
  funzioni con lo stesso nome, definite due volte: in Typst e in HTML.
- Solo il manuale ha una versione a schermo. Protocollo, libretto, fogli e griglie
  servono su carta, con misure esatte: restano PDF.
- Nel PDF il testo è a 11,5 punti e le norme a 10. Ogni subtest comincia ancora su
  una pagina nuova.
- Le nuvolette si aggiungono nel browser, senza segnare le sigle nel testo.
- Il punteggio standard si abbrevia **PStd** e non più SS, che è anche il subtest
  Scansione Selettiva. Le colonne dei file in `norms_BII/` restano `SS`: le usano gli
  script. Scartate PS (è SP al contrario) e PC (si usa anche per il percentile).

## Alternative scartate

- *Un solo `.qmd` con due formati*: copertina e indice del PDF e barra del sito
  starebbero nello stesso file, e il sito dovrebbe comporre anche il PDF.
- *Convertire il PDF in HTML*: perde tabelle, titoli e collegamenti.
- *Manuale diviso in più pagine*: la ricerca nel testo e i rimandi sono più semplici
  in una pagina sola; le tabelle delle norme sono chiuse e si aprono una alla volta.
