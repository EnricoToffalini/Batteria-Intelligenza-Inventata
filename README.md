# BII — Batteria d'Intelligenza Inventata

La BII è una batteria di intelligenza **inventata per la didattica**: quindici
subtest, sei indici, un QI totale, per età da 6;0 a 21;11 anni. Serve a imparare
come si costruisce, si somministra, si corregge e si interpreta un test.

> **Uso esclusivamente didattico.** Non è uno strumento clinico. Gli item non
> sono stati provati su persone e tutte le norme sono simulate al computer.

## Da dove cominciare

| Che cosa | Dove |
|---|---|
| **Manuale**, con norme e criteri di correzione | [`stampa/manuale.pdf`](stampa/manuale.pdf), da stampare; [sul sito](https://enricotoffalini.github.io/BII-Batteria-Intelligenza-Inventata/manuale.html), a schermo |
| **Materiali da stampare** (A4 al 100%): libretto, fogli, tasselli, protocollo, griglie | [`stampa/`](stampa/) |
| **Che cosa resta da fare** | [`LAVORI_STUDENTI.md`](LAVORI_STUDENTI.md) |
| **Contributori** | [`CONTRIBUTORI.md`](CONTRIBUTORI.md) |
| Item, istruzioni e criteri di correzione | [`items/`](items/README.md) |
| Regole della batteria (partenza, basale, indici…) | [`spec/`](spec/) |
| Norme **simulate** e attendibilità | [`norms_BII/`](norms_BII/) |
| Modelli per raccogliere dati | [`data/`](data/README.md) |
| Calcolo dei punteggi e profilo | [`shiny/`](shiny/) |

Le altre cartelle: `manual/` e `sito/` contengono i testi da cui nascono i PDF e il
sito, `R/` gli script, `tests/` i controlli, `immagini/` le copertine, `agents/` le
istruzioni per chi sviluppa, `archivio/` il materiale superato.

## Come si usa

Servono R e [Quarto](https://quarto.org). Dalla cartella principale:

```powershell
Rscript R/rebuild_all.R                # rigenera tutto: libretti, norme, manuale, sito
Rscript tests/run_all.R                # controlla che tutto sia coerente
Rscript -e "shiny::runApp('shiny')"    # apre il calcolo dei punteggi
```

Pacchetti R: `yaml`, `gamlss`, `lavaan`, `shiny`, `bslib`, `tidyverse`, `knitr`,
`rmarkdown`, `png`, `pdftools`, `jsonlite`.

## Come si cambia un item

1. Si modifica la riga in `items/source/<ID>.csv` (e la rubrica, se serve).
2. Si lancia `Rscript R/rebuild_all.R`.
3. Si lancia `Rscript tests/run_all.R`: dice se la chiave non torna più.

Anche le figure sono scritte nei CSV, con codici brevi: `cerchio.n.s` è un
cerchio nero piccolo. Si legge tutto in [`items/ITEM_SCHEMA.md`](items/ITEM_SCHEMA.md).

## Sito

Il sito è in `docs/`, già pronto. Per pubblicarlo su GitHub: *Settings → Pages →
Deploy from a branch*, ramo `main`, cartella `/docs`. Le pagine si modificano in
`sito/` e si rigenerano con `Rscript R/build_site.R`.

La specifica narrativa originale è in
[`spec/BII_specifica_originale.md`](spec/BII_specifica_originale.md).
