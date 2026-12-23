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

- Stato della batteria: `0.0.0-dev` fino al primo incremento dichiarato.
- `spec_version` aumenta per ogni modifica psicometricamente o
  proceduralmente rilevante.
- Gli output rigenerati riportano almeno `spec_version`, hash della spec, seed,
  data di build e, quando disponibile, commit Git.
- I file simulati hanno `SIMULAT` nel nome. Non
  introdurre nuovi file, schermate o documenti chiamati `OFFICIAL`.
