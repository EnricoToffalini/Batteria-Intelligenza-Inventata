# RP — istruzioni e chiavi

20 item scored e 2 di prova, quattro alternative. La fonte è
`items/source/RP.csv`.

## Istruzione

Item 1–10, 12, 14, 16, 18 e 20:

> Guarda la figura in alto. Una di queste quattro è la stessa figura, solo
> girata. Le altre sono diverse. Quale è uguale?

Item 11, 13, 15, 17 e 19:

> Questa è una costruzione fatta con dei cubi. Se la guardi dalla parte della
> freccia, che forma vedi?

Prima dell'item 11 aggiungere: «Adesso ci sono due tipi di domande. Te lo dico
io ogni volta.» Il foglio non si può ruotare e non si danno figure ritagliate.

## Item di prova

Se la risposta è sbagliata si mostra la soluzione: «Questa, se la giri, diventa
uguale. Quest'altra invece è come allo specchio: anche girandola non torna.»

## Casi particolari

- La figura specchiata è sempre sbagliata. Se è l'errore abituale, annotarlo.
- Due risposte: chiedere «Quale scegli?» e valutare la seconda.

## Chiave rapida

La tabella è generata da `Rscript R/build_rubric_keys.R`: non si corregge a mano.

<!-- chiave:inizio -->

| Ordine | Item | Risposta | Famiglia |
|---|---|---|---|
| 1 | RP-SC-01 | C | figura_piana |
| 2 | RP-SC-02 | A | figura_segnata |
| 3 | RP-SC-03 | D | figura_piana |
| 4 | RP-SC-04 | B | figura_segnata |
| 5 | RP-SC-05 | D | figura_piana |
| 6 | RP-SC-06 | B | figura_segnata |
| 7 | RP-SC-07 | C | figura_piana |
| 8 | RP-SC-08 | B | figura_segnata |
| 9 | RP-SC-09 | D | figura_piana |
| 10 | RP-SC-10 | A | figura_segnata |
| 11 | RP-SC-11 | B | vista |
| 12 | RP-SC-12 | C | solido |
| 13 | RP-SC-13 | A | vista |
| 14 | RP-SC-14 | D | solido |
| 15 | RP-SC-15 | A | vista |
| 16 | RP-SC-16 | D | solido |
| 17 | RP-SC-17 | B | vista |
| 18 | RP-SC-18 | A | solido |
| 19 | RP-SC-19 | C | vista |
| 20 | RP-SC-20 | C | solido |

<!-- chiave:fine -->
