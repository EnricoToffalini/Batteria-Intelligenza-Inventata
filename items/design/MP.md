# MP — scheda di progetto

MP misura la pianificazione di percorsi con vincoli. È supplementare, solo da 9;0 anni, e contribuisce a qVS nelle analisi facoltative.

## Come è costruito

Le mappe crescono da 3×3 a 5×5 incroci e aggiungono strade chiuse, zone
vietate e tappe in ordine. In ogni mappa la soluzione più corta è **unica**: è
stata scelta per ricerca esaustiva, e `tests/test_visual_items.R` la ricalcola
dal CSV. Chi modifica una mappa scopre subito se la chiave è ancora valida.

## Punti aperti

- La prova richiede anche controllo e attenzione, non solo abilità visuo-spaziale: aspettarsi correlazioni con Gf.
- La definizione di «una sola violazione» va provata su protocolli veri.
- Le differenze di difficoltà fra item vicini sono congetture.
