# AGENTS.md — istruzioni per chi lavora nel repository BII

La BII è una batteria di intelligenza inventata, plausibile e utilizzabile in
aula. **Non è uno strumento clinico** e le sue norme sono simulate. È una base che
gli studenti revisionano, correggono e usano per provare a raccogliere dati.

## Prima di tutto

- Si modificano le **fonti**, mai i derivati: `stampa/`, `docs/`, `norms_BII/` e
  `data/record_forms/*.csv` si rigenerano con `Rscript R/rebuild_all.R`.
- Mai chiamare empiriche o ufficiali le norme simulate; dati veri e simulati non
  si mescolano.
- Non copiare item da test pubblicati.
- Per una richiesta aperta («procedi»), scegliere in `LAVORI_STUDENTI.md` una voce
  che non richieda persone o stampe (A1, A2, A4, D1, D2) e dire quale. Non si
  procede per gate: si completa il lavoro chiesto, lo si controlla e si riferiscono
  i limiti.
- La coerenza della batteria conta più della conservazione di vecchi risultati
  simulati: se un item o una regola va cambiata, si cambia e si rigenera.

## Che cosa leggere

| Se il lavoro riguarda… | Leggere |
|---|---|
| dove sta che cosa, comandi, fonti e derivati | [`agents/struttura.md`](agents/struttura.md) |
| item, rubriche, figure degli stimoli | [`agents/item.md`](agents/item.md) |
| somministrazione, punteggi, norme, dati | [`agents/punteggi_e_norme.md`](agents/punteggi_e_norme.md) |
| manuale, fogli, sito, Shiny: aspetto e testi | [`agents/stile.md`](agents/stile.md) |
| ID, nomi dei file, versioni | [`agents/convenzioni.md`](agents/convenzioni.md) |
| perché una scelta è stata fatta | [`agents/decisions/`](agents/decisions/) |

## Codice

R semplice ed esplicito, leggibile da uno studente: CSV, pochi comandi, nessun
framework. Modifiche piccole e coerenti. Aggiungere un test quando un errore
trovato potrebbe ripetersi.

## Prima di finire

1. `Rscript R/rebuild_all.R` se è cambiata una fonte;
2. `Rscript tests/run_all.R`;
3. guardare i PDF o le pagine cambiate, non solo il codice;
4. `CHANGELOG.md`, e una nota in `agents/decisions/` per le scelte importanti;
5. dire che cosa è stato verificato e che cosa no.
