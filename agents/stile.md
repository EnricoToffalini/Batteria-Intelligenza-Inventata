# Identità grafica e testi

Manuale, protocollo, fogli da stampare, sito e Shiny devono sembrare la stessa
pubblicazione. Il riferimento è il manuale (`manual/stile.typ`).

## Colori e caratteri

| Nome | Valore | Uso |
|---|---|---|
| verde | `#0b5c55` | titoli, filetti forti, barre, bottoni |
| sabbia | `#dcbb90` | filetti sottili, bordi |
| crema | `#f8f3ea` | riquadri, schede |
| verde chiaro | `#e6f0ee` | testate delle tabelle, fascia della norma |
| grigio | circa `#595959` | didascalie, piè di pagina |

Titoli, tabelle e didascalie: Segoe UI (poi Helvetica Neue, Arial, Liberation
Sans). Testo: Libertinus Serif, incorporato nel sito in `sito/font/`. La Shiny usa
solo il carattere senza grazie.

I valori sono ripetuti in quattro punti, perché i linguaggi sono diversi. Se uno
cambia, cambiano tutti (`tests/test_site.R` lo controlla):
`manual/stile.typ`, `R/draw.R`, `sito/stile.scss`, `shiny/app.R`.

## Regole

- **Gli stimoli restano in bianco, grigio e nero.** I colori stanno solo in
  copertine, divisori, intestazioni, piè di pagina e chiavi per l'esaminatore.
- Fogli disegnati in R: intestazione con `head_sheet()`, piede con `foot()`. Le
  chiavi portano l'etichetta «Chiave: solo esaminatore».
- Le schede dei subtest hanno gli stessi dati nel manuale e nel sito
  (`dati_scheda()` in `manual/_setup.R`). Le figure sono in `manual/_figure.R`.
- **Il manuale si legge su carta.** Testo a 11,5 punti, tabelle a 10, didascalie e
  testate intorno a 9; scritte nelle figure non sotto 8,5. La misura si cambia in
  `manual/manuale.qmd` (`fontsize` e `corpo`, uguali): il resto è in proporzione.
- Riquadri: fondo crema, filetto verde a sinistra. Niente gradienti, ombre o
  angoli molto arrotondati.
- Le immagini **raster** si fanno generare a Codex, nella serie delle copertine
  (verde, sabbia, crema); le figure **vettoriali** si disegnano in R.
- Titoli nella forma «SP – Significato delle Parole», con la lineetta corta.
- Testi in italiano, frasi brevi. Nella stampa non compaiono nomi tecnici di file o
  colonne: li traduce `per_stampa()`.
- Ogni pagina o documento dice che l'uso è didattico e che le norme sono simulate.

## Controllo

Rendere e guardare ogni PDF o pagina cambiata; il sito anche a larghezza da
telefono. Nel manuale controllare numeri di pagina e tabelle divise.
