# 0009 — Struttura piatta e sito in docs/

Data: 2026-12-22. Stato: adottata. Le decisioni precedenti citano i percorsi di
allora.

## Decisione

- Una cartella per tipo di cosa, al massimo due livelli. Tutti i PDF stanno in
  `stampa/`, tutti gli script in `R/`.
- `docs/` contiene solo il sito generato, per GitHub Pages. Le fonti sono in `sito/`:
  così la cartella principale resta leggibile e `docs/` si può rifare in ogni momento.
- Le istruzioni per gli agenti sono in `agents/`, e `AGENTS.md` vi rimanda.
- Un'unica identità grafica, descritta in `agents/stile.md`, con il manuale come
  riferimento.

## Alternative scartate

- *Sito dalla cartella principale*: mescola pagine generate e fonti.
- *PDF solo in `docs/`*: chi guarda il repository non li troverebbe. Restano in
  `stampa/` e vengono copiati; Git conserva una sola copia dei file identici.
- *Shiny nel sito*: GitHub Pages non esegue R. L'applicazione si apre in locale.
