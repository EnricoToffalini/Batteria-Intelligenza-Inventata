# Item, rubriche e figure

- ID stabili (`MR-SC-01`), chiave esplicita, un distrattore = un errore
  descrivibile. Schema in `items/ITEM_SCHEMA.md`.
- Prima di sostituire un item leggere `items/design/<ID>.md`: dice che cosa il
  subtest deve e non deve diventare.
- Figure solo tramite i codici di `R/draw.R`. Dopo averle cambiate, rendere il PDF e
  **guardarlo**.
- `tests/test_visual_items.R` ricalcola le soluzioni: se fallisce, è sbagliato
  l'item o la chiave, non il test.
- I subtest con `symbol_vocabulary` non usano altri simboli.
- Nelle rubriche 0/1/2 il significato dei livelli è costante in tutto il subtest. Il
  punteggio pieno richiede il meccanismo, non buone maniere o scioltezza verbale.
- Non copiare da test pubblicati. Dichiarare la provenienza in
  `items/PROVENANCE.md`, comprese le immagini create con IA.
