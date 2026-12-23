# Convenzioni di identificazione e versionamento

## ID di subtest

- Usare l'ID canonico maiuscolo di due lettere già stabilito dalla batteria
  (`SP`, `RS`, `CS`, `MR`, `RR`, `QS`, `MO`, `RP`, `MP`, `SM`, `PG`, `CL`,
  `SS`, `CR`, `DM`).
- L'ID è stabile: un subtest ritirato non cede il suo ID a un nuovo costrutto.
- Nella spec usare l'ID, non il nome visualizzato, per chiavi e dipendenze.

## Sigle dei punteggi

- `PP` punteggio ponderato, `PStd` punteggio standard, `IC` intervallo di confidenza.
- `SS` è solo il subtest Scansione Selettiva. Fanno eccezione le colonne `SS` e
  `*_SS` dei file in `norms_BII/`, lette dagli script: non si mostrano mai così.

## ID degli item

- Formato: `<SUBTEST>-<TIPO>-<NN>`, per esempio `MR-SC-01` o `SP-PR-02`.
- `<TIPO>` è `SC` per item scored e `PR` per item di prova.
- `<NN>` è un numero a due cifre nell'ordine di somministrazione iniziale.
  L'ID non cambia se l'item viene spostato: l'ordine corrente è un campo
  separato nella spec/item bank.
- Non riutilizzare un ID ritirato. Marcarne invece lo stato come
  `retired`/`superseded` e indicare l'eventuale sostituto.

## Figure

- Le figure degli item sono codici nei CSV, disegnati da `R/draw.R`.
- Le poche immagini raster stanno in `immagini/`, con origine dichiarata
  in `items/PROVENANCE.md`.

## Versioni e stati

- La versione della batteria sta solo in `spec/battery.yml` (`version`); copertina del
  manuale e sito la leggono da lì. `schema_version` riguarda il formato dei file.
- Formato `X.Y.Z`; quando una cifra sale, quelle alla sua destra tornano a zero:

  | Cifra | Sale quando | Per esempio |
  |---|---|---|
  | `Z` | correzioni che non cambiano punteggi o norme | refusi, grafica, sito |
  | `Y` | cambiano item, regole, punteggi o norme, o si chiude una fase di revisione | un item sostituito; `0.1.0` = prima revisione umana completa |
  | `X` | i punteggi non sono più confrontabili con prima | nuova struttura della batteria |

- Finché `X` è 0 la batteria è una bozza e tutto può cambiare. **Il passaggio a
  `1.0.0` lo decide solo Enrico**: un agente non lo fa e non lo propone nei file.
- A ogni nuova versione corrisponde un titolo in `CHANGELOG.md`.
- Gli output rigenerati riportano almeno la versione, hash della spec, seed,
  data di build e, quando disponibile, commit Git.
- I file simulati hanno `SIMULAT` nel nome. Non
  introdurre nuovi file, schermate o documenti chiamati `OFFICIAL`.
