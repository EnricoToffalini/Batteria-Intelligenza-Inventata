# Struttura, fonti e comandi

Una cartella per tipo di cosa, senza livelli intermedi.

| Cartella | Contenuto | Si modifica? |
|---|---|---|
| `spec/` | regole della batteria: `battery.yml`, un file per subtest, schemi | sì |
| `items/` | `source/` (CSV), `rubrics/` (chiavi e criteri), `design/` (progetto) | sì |
| `manual/` | testo, aspetto e figure di manuale e protocollo | sì |
| `sito/` | pagine e stile del sito | sì |
| `immagini/` | le quattro immagini raster | sì, con Codex |
| `R/` | tutti gli script | sì |
| `shiny/` | `app.R`, calcolo dei punteggi | sì |
| `tests/` | controlli | sì |
| `data/` | modelli e istruzioni per raccogliere dati; `collected/` è ignorata da Git | modelli sì, `record_forms/*.csv` no |
| `stampa/` | tutti i PDF, manuale compreso | **no, derivata** |
| `norms_BII/` | campione, norme, attendibilità simulate, controllo delle regole | **no, derivata** |
| `docs/` | sito pubblicato da GitHub Pages | **no, derivata** |
| `agents/` | istruzioni e decisioni per chi sviluppa | sì |
| `archivio/` | prototipi e script superati, non eseguiti né controllati | no |

## Dalla fonte al derivato

| Fonte | Derivato |
|---|---|
| `spec/` | norme, moduli, tabelle del manuale, schede del sito, numero di versione |
| `items/source/*.csv` | libretti, chiavi, griglie, protocollo, norme |
| `items/rubrics/*.md` | Appendice C del manuale |
| `manual/_manuale.qmd`, `manual/ADMINISTRATION.md`, `manual/_figure.R` | `stampa/manuale.pdf` e `docs/manuale.html` |
| `manual/manuale.qmd`, `manual/protocollo.qmd`, `manual/stile.typ` | copertina, indice e aspetto dei PDF |
| `sito/*.qmd`, `sito/stile.scss`, `sito/sigle.csv`, `LAVORI_STUDENTI.md`, `CONTRIBUTORI.md`, `stampa/` | `docs/` |

La tabella «Chiave rapida» nelle rubriche di MR, RP, MO e MP è generata, fra due
marcatori, dai CSV.

## Manuale: un testo, due versioni

Il testo si scrive **solo** in `manual/_manuale.qmd`. Lo includono
`manual/manuale.qmd` (PDF, con Typst) e `sito/manuale.qmd` (pagina del sito).
Tabelle, figure, riquadri e schede si scrivono con funzioni che hanno lo stesso
nome nelle due versioni: `tab()`, `figura()`, `avviso()`, `scheda()`,
`appendice()`. Quella per la carta è in `manual/_setup.R`, quella in HTML in
`sito/_sito.R`: se se ne aggiunge una, va scritta in tutti e due. Un blocco Typst
nel testo compare solo nel PDF.

## Script in `R/`

| Comando | Produce |
|---|---|
| `rebuild_all.R` | tutto quello che segue, nell'ordine giusto |
| `build_rubric_keys.R` | tabelle chiave di MR, RP, MO, MP |
| `build_record_forms.R` | moduli CSV in `data/record_forms/` |
| `build_booklets.R [nome]` | libretto, fogli, tasselli, griglie in `stampa/` |
| `1_simula_campione.R`, `2_norme_subtest.R`, `3_indici_affidabilita.R` | `norms_BII/` |
| `routing_qa.R` | `norms_BII/routing_qa.md`, controllo delle regole adattive |
| `build_manual.R [manuale\|protocollo]` | manuale e protocollo |
| `build_site.R` | `docs/` |
| `check_*.R`, `score_collected.R` | controllo e punteggi grezzi dei dati raccolti |

`build_visual_items.R`, `build_pg_items.R` e `build_sm_items.R` **sovrascrivono** i
CSV degli item e perdono le modifiche fatte a mano: non sono nel rebuild, si usano
solo per ricreare un banco da zero.

`load_spec.R`, `load_items.R`, `administer.R`, `simulate_subtest.R` e `draw.R`
contengono funzioni usate dagli altri; `score_SP.R` e `simulate_SP.R` sono
scorciatoie per il solo SP.

## Sito

Le nuvolette sulle sigle prendono subtest, abilità, indici e QI dalla spec, le altre
voci (PP, IC…) da `sito/sigle.csv`: per aggiungerne una basta una riga.

`docs/` è servita da GitHub Pages (Settings → Pages → `main`, `/docs`). Per vedere
una pagina mentre la si scrive: `quarto preview sito` (dopo aver lanciato
almeno una volta `R/build_site.R`, che prepara miniature e sigle). Aperta dal disco, senza
server, una pagina di `docs/` non aggiorna l'indice laterale. Prima di consegnare,
`Rscript R/build_site.R`, che copia anche i PDF: `docs/stampa/` deve restare
identica a `stampa/`, e un test lo controlla.
