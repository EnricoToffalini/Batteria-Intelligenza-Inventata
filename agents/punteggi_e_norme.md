# Somministrazione, punteggi, norme e dati

## Somministrazione e punteggi

- Le regole stanno in `spec/`; `R/administer.R` le interpreta. Un nuovo subtest non
  richiede nuovo codice di routing.
- CL, SS e DM producono un record di conteggi (`derived_from_response_components`),
  non righe per item.
- Risposta errata, omissione, sotto basale, sopra ceiling, mancante per motivo
  esterno e invalidato sono stati diversi. Un dato mancante non diventa mai un
  errore.

## Norme

- Mai chiamare empiriche o ufficiali le norme simulate; i file simulati hanno
  `SIMULAT` nel nome.
- Seed espliciti; `norms_BII/manifest_SIMULATO.csv` registra le fonti usate.
- Dati veri in file separati, mai mescolati ai simulati.
- Linea teorica: modello gerarchico con g dominante; il QI è un indicatore e non il
  costrutto; il QI totale si interpreta per primo, gli indici con cautela.
