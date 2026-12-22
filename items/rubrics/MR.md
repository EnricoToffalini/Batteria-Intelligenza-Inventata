# MR — istruzioni e chiavi

24 item scored e 2 di prova, cinque alternative, una sola corretta. La fonte è
`items/source/MR.csv`.

## Istruzione

> Guarda queste figure. Vanno insieme secondo una regola, ma ne manca una.
> Quale di queste cinque va al posto del punto interrogativo?

Indicare la matrice, il punto interrogativo e poi le cinque alternative. La
persona può dire la lettera o indicare la figura. Non si nomina mai la regola.
Dopo circa un minuto senza risposta si invita una volta a scegliere.

## Item di prova

Se la risposta è sbagliata si spiega la regola e si rifà l'item una volta.

- **MR-PR-01**: «Qui il cerchio vuoto diventa nero. Quindi anche il quadrato vuoto diventa nero.»
- **MR-PR-02**: «In ogni riga c'è la stessa forma. Le figure diventano una, due, tre.»

## Casi particolari

- Due risposte: chiedere «Quale scegli?» e valutare la seconda.
- Autocorrezione prima dell'item successivo: vale l'ultima risposta.
- Nessuna risposta: `omitted`, 0 punti.

## Chiave rapida

La tabella è generata da `Rscript R/build_rubric_keys.R`: non si corregge a mano.

<!-- chiave:inizio -->

| Ordine | Item | Risposta | Famiglia | Regola |
|---|---|---|---|---|
| 1 | MR-SC-01 | A | trasformazione | la figura grande diventa piccola |
| 2 | MR-SC-02 | A | progressione | le figure raddoppiano da una a due |
| 3 | MR-SC-03 | E | trasformazione | la figura nera diventa vuota |
| 4 | MR-SC-04 | D | incrocio | la riga decide la forma, la colonna il riempimento |
| 5 | MR-SC-05 | B | progressione | la riga decide la cornice, i punti crescono di uno |
| 6 | MR-SC-06 | A | incrocio | la riga decide la forma, la colonna la grandezza |
| 7 | MR-SC-07 | B | distribuzione | in ogni riga e colonna compaiono le stesse tre figure |
| 8 | MR-SC-08 | D | progressione | la colonna decide quanti punti, la riga a che altezza |
| 9 | MR-SC-09 | C | combinazione | la terza figura unisce i tratti delle prime due |
| 10 | MR-SC-10 | D | distribuzione | le tre forme ruotano nelle righe; la riga decide il riempimento |
| 11 | MR-SC-11 | C | progressione | il numero cresce di uno sia per riga sia per colonna |
| 12 | MR-SC-12 | B | combinazione | la terza figura mette la seconda dentro la prima |
| 13 | MR-SC-13 | A | distribuzione | forme e riempimenti ruotano in direzioni opposte |
| 14 | MR-SC-14 | E | combinazione | dalla prima figura si tolgono i tratti della seconda |
| 15 | MR-SC-15 | C | incrocio | riga = cornice, colonna = figura interna, riempimento che ruota |
| 16 | MR-SC-16 | A | combinazione | restano solo i punti presenti in entrambe le prime due figure |
| 17 | MR-SC-17 | B | distribuzione | cornici e figure interne ruotano in direzioni opposte |
| 18 | MR-SC-18 | C | progressione | la terza casella contiene la somma delle prime due |
| 19 | MR-SC-19 | E | combinazione | restano i tratti presenti in una sola delle prime due figure |
| 20 | MR-SC-20 | E | distribuzione | forme e riempimenti ruotano in direzioni opposte; la colonna decide il numero |
| 21 | MR-SC-21 | D | progressione | il punto nero avanza in senso orario, quello vuoto in senso antiorario |
| 22 | MR-SC-22 | B | combinazione | restano i punti presenti in una sola delle prime due figure |
| 23 | MR-SC-23 | D | distribuzione | cornice e riempimento ruotano in direzioni opposte; la riga decide la figura interna |
| 24 | MR-SC-24 | C | combinazione | restano i tratti presenti in una sola figura; intanto le cornici ruotano |

<!-- chiave:fine -->
