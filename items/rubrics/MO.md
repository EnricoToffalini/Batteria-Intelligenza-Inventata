# MO — istruzioni e chiavi

16 item scored, punteggio 0/1/2, nessun item di prova. La fonte è
`items/source/MO.csv`.

## Istruzione

Mostrare un tassello per tipo: nero, bianco, diviso in diagonale.

> Con questi tasselli devi costruire una figura uguale a quella del libro. Puoi
> girarli come vuoi. Quando hai finito, dimmelo.

Consegnare i tasselli mescolati: tutti i tipi, in numero superiore al
necessario. Dire quanti ne servono, non quali.

## Dimostrazione

Con chi parte dall'item 1 l'esaminatore costruisce prima un quadrato metà nero e
metà bianco con due tasselli diagonali, poi lo smonta.

## Criterio unico

| Punti | Costruzione |
|---|---|
| 2 | identica al modello |
| 1 | un solo tassello sbagliato o girato male |
| 0 | due o più tasselli sbagliati, figura incompleta o non costruita |

La figura intera ruotata di 30 gradi o meno è accettata; oltre, vale 0 e si
annota «ruotata». Il tempo indicativo è 60 secondi (4 tasselli), 120 (9) e 180
(16): alla scadenza si dice «Finisci quando sei pronto» e si concede ancora
qualche secondo. Il tempo si annota ma **non toglie punti**.

## Chiave rapida

`N` nero, `B` bianco; `1`–`4` tassello diagonale con l'angolo nero in alto a
sinistra, in alto a destra, in basso a destra, in basso a sinistra. Le righe
sono separate da `/`. La tabella è generata da `Rscript R/build_rubric_keys.R`: non si corregge a mano.

<!-- chiave:inizio -->

| Ordine | Item | Figura | Tasselli | Secondi indicativi |
|---|---|---|---|---|
| 1 | MO-SC-01 | NN/BB | 4 | 60 |
| 2 | MO-SC-02 | NB/BN | 4 | 60 |
| 3 | MO-SC-03 | 34/NN | 4 | 60 |
| 4 | MO-SC-04 | 34/21 | 4 | 60 |
| 5 | MO-SC-05 | 31/13 | 4 | 60 |
| 6 | MO-SC-06 | NNN/NBN/NNN | 9 | 120 |
| 7 | MO-SC-07 | BNB/NNN/BNB | 9 | 120 |
| 8 | MO-SC-08 | 3N4/NBN/2N1 | 9 | 120 |
| 9 | MO-SC-09 | 2BB/2N4/BB4 | 9 | 120 |
| 10 | MO-SC-10 | 224/BNB/244 | 9 | 120 |
| 11 | MO-SC-11 | 111/4N2/333 | 9 | 120 |
| 12 | MO-SC-12 | B34B/3NN4/2NN1/B21B | 16 | 180 |
| 13 | MO-SC-13 | 1NN2/NBBN/NBBN/4NN3 | 16 | 180 |
| 14 | MO-SC-14 | BN1B/434N/N212/B3NB | 16 | 180 |
| 15 | MO-SC-15 | 4B11/441B/B322/33B2 | 16 | 180 |
| 16 | MO-SC-16 | 4221/1BB3/1BB3/3442 | 16 | 180 |

<!-- chiave:fine -->
