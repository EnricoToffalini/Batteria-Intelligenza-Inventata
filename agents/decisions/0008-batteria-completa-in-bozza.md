# 0008 — Batteria completa in bozza

Data: 2026-12-22. Stato: adottata. Sostituisce il procedere per gate descritto in
0004 e la regola provvisoria su CR di 0007.

## Decisione

La batteria viene completata tutta insieme, a un livello plausibile, invece che
per prototipi successivi. La revisione fine passa agli studenti, che lavorano su
materiali interi e provabili.

## Scelte di contenuto

- **Stimoli da CSV.** Le figure sono codici di testo disegnati da
  `R/stimuli/draw.R`. Uno studente cambia un item senza programmi di grafica.
- **SS.** I 100 distrattori non sono più 20 per tipo: 40 cerchi orizzontali, 20
  quadrati e 20 triangoli verticali, 10 e 10 orizzontali. Con la composizione
  precedente, chi guardava solo la forma otteneva 80 punti su 100; ora 60, e lo
  stesso vale per chi guarda solo la linea.
- **SS dura 1 minuto e 30** invece di 2–3 minuti, per ridurre il rischio che
  molti adulti finiscano il foglio. Da verificare con persone vere.
- **DM** si registra con due conteggi, come CL e SS.
- **MP** ha norme solo da 9;0 anni.

## Scelte sulle norme

- La simulazione parte dai singoli item e applica le regole di somministrazione.
- Le tabelle precedenti avevano un errore: ogni fascia era incrociata con le età
  di riferimento di tutte le fasce, e i valori venivano mediati. La stima non
  variava con l'età; la differenza fra fasce veniva solo dalla centratura forzata
  successiva. Ora si usa l'età di ciascuna fascia, senza centratura.
- Si aggiungono attendibilità, stabilità, intervalli di confidenza, differenze
  fra indici e omega gerarchico.
- I file con `OFFICIAL` nel nome sono sostituiti da file con `SIMULAT`.

## Conseguenze

Prototipi, gate, vecchi script e vecchia coda sono in `archivio/`, solo per
consultazione. I risultati numerici precedenti non sono confrontabili con i nuovi.
