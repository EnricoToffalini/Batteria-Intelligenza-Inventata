# MR — scheda di progetto

MR misura il ragionamento induttivo su matrici ed è l'indicatore più diretto di Gf. Entra nel QI rapido e nel QI totale.

## Come è costruito

Le famiglie si alternano: trasformazione, progressione, incrocio di attributi,
distribuzione (ogni figura una volta per riga e colonna), combinazione (unione,
sottrazione, elementi comuni, elementi non comuni). La difficoltà attesa cresce
con il numero di regole da tenere insieme e con la loro astrattezza.

Ogni distrattore corrisponde a un errore preciso, descritto in
`distractor_rationale`: copiare una casella, applicare una sola regola su due,
sbagliare riga. `tests/test_visual_items.R` ricalcola le risposte delle famiglie
«combinazione» e verifica che le opzioni siano tutte diverse.

## Punti aperti

- L'ordine di difficoltà è un'ipotesi: va confrontato con le proporzioni di risposte corrette del pilot.
- Nei primi item 2×2 più regole possono sembrare plausibili: chiedere a qualche lettore di spiegare la scelta.
- Item 21 (due punti che si muovono) potrebbe essere più difficile di quelli che lo seguono.
