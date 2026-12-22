# MP — istruzioni e chiavi

10 item scored e 1 di prova, punteggio 0/1/2, solo da 9;0 anni. La fonte è
`items/source/MP.csv`; le soluzioni disegnate sono in
`stampa/griglie_correzione.pdf`.

## Istruzione

> Questa è una mappa. Parti da P e arriva ad A con la strada più corta. Le
> strade con la X sono chiuse e nelle zone grigie non si entra. Se ci sono dei
> numeri, passaci in ordine. Pensaci prima, poi disegna la strada.

Leggere anche il testo stampato sopra ogni mappa. La persona traccia con la
matita e può cancellare una volta. Dopo due minuti si invita a concludere.

## Item di prova

Se la risposta è sbagliata, si mostra la strada corretta e la strada chiusa.

## Criterio unico

| Punti | Percorso |
|---|---|
| 2 | rispetta tutte le regole ed è il più corto possibile |
| 1 | rispetta tutte le regole ma è più lungo; oppure non è più lungo del migliore e viola una sola regola una sola volta |
| 0 | due o più violazioni, percorso più lungo con una violazione, percorso incompleto |

Sono violazioni: usare una strada chiusa, entrare in una zona grigia, saltare
una tappa, invertire due tappe, passare due volte dallo stesso incrocio.

## Chiave rapida

Gli incroci si leggono come una scacchiera: lettera = colonna, numero = riga
dall'alto. Il percorso più corto è unico in ogni mappa. La tabella è generata da `Rscript R/build_rubric_keys.R`: non si corregge a mano.

<!-- chiave:inizio -->

| Ordine | Item | Percorso più corto | Tratti | Tappe |
|---|---|---|---|---|
| 1 | MP-SC-01 | A1 A2 A3 B3 C3 | 4 | — |
| 2 | MP-SC-02 | A4 A3 B3 C3 D3 D2 D1 | 6 | — |
| 3 | MP-SC-03 | A4 B4 B3 C3 D3 D2 D1 | 6 | D3 |
| 4 | MP-SC-04 | A4 B4 C4 C3 C2 B2 B1 C1 D1 | 8 | B2 |
| 5 | MP-SC-05 | A1 B1 C1 D1 E1 E2 E3 E4 E5 | 8 | B1 |
| 6 | MP-SC-06 | A1 B1 B2 B3 B4 A4 A5 B5 C5 D5 E5 | 10 | A5;B5 |
| 7 | MP-SC-07 | A5 A4 B4 B3 C3 D3 D2 C2 C1 D1 E1 | 10 | B3;D3 |
| 8 | MP-SC-08 | A1 A2 B2 B1 C1 C2 C3 B3 B4 C4 C5 D5 E5 | 12 | B1;B3 |
| 9 | MP-SC-09 | A1 A2 B2 C2 D2 D3 C3 C4 C5 D5 D4 E4 E5 | 12 | B2;D3;C5 |
| 10 | MP-SC-10 | A5 B5 C5 D5 D4 D3 E3 E2 D2 C2 C1 D1 E1 | 12 | B5;D2;C1 |

<!-- chiave:fine -->
