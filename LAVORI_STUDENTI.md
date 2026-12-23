# Che cosa resta da fare

La batteria è completa in ogni parte, ma è una **bozza plausibile**: nessuno
l'ha ancora provata. I lavori qui sotto sono indipendenti, salvo dove indicato, e
ognuno può essere affidato a un piccolo gruppo.

Prima di somministrare la BII a qualcuno, anche a scopo di prova, servono
l'accordo del docente e, per una raccolta dati, consenso e autorizzazione etica.
Per i minorenni serve il consenso dei genitori.

## A. Revisione a tavolino

| Lavoro | Che cosa produrre |
|---|---|
| **A1. Risolvere gli item senza guardare la chiave** (MR, RP, RR, RS) | Elenco degli item in cui due risposte sembrano difendibili |
| **A2. Leggere le rubriche** (SP, CS, QS) | Risposte plausibili che la rubrica non sa classificare |
| **A3. Controllare la stampa** (tutto `stampa/`) | Foto o note su scala, leggibilità, solidi di RP, righe di CL |
| **A4. Contenuti sensibili o svantaggiosi** | Item che dipendono da scuola, lingua o esperienze particolari |

## B. Prova con poche persone (5–10 adulti)

| Lavoro | Che cosa produrre |
|---|---|
| **B1. Somministrare un QI rapido e pensare ad alta voce** | Consegne non capite, strategie inattese |
| **B2. Cronometrare** (MO, MP, CL, SS) | Tempi reali contro tempi previsti; quanti finiscono CL e SS |
| **B3. Doppia correzione** (SP, CS, QS, MO, MP) | Accordo fra due correttori con `R/check_scorer_agreement.R` (SP, CS, QS) |

## C. Pilot (circa 100–200 persone, dopo A e B)

| Lavoro | Che cosa produrre |
|---|---|
| **C1. Raccolta dati** con i modelli in `data/templates/` | File controllati con gli script in `R/` |
| **C2. Analisi degli item** | Difficoltà, correlazione item-totale, scelta dei distrattori |
| **C3. Riordino e sostituzione** degli item che non funzionano | CSV aggiornati e motivazione |
| **C4. Struttura**: correlazioni, fattore generale, attendibilità | Confronto con `norms_BII/attendibilita_SIMULATA.csv` |

Per l'analisi degli item conviene somministrare **tutti** gli item, senza regole
di partenza e interruzione: altrimenti mancano dati proprio dove servono.

## D. Simulazione e norme

| Lavoro | Che cosa produrre |
|---|---|
| **D1. Cambiare le ipotesi** in `R/1_simula_campione.R` | Che cosa succede a ωh e agli indici se g pesa meno |
| **D2. Dimensione del campione** | Quanto oscillano le norme con 2, 5 o 10 persone per mese |
| **D3. Norme da dati veri** | Stessi script 2 e 3, con un campione reale in un file separato |

I dati veri non si mescolano mai con quelli simulati, e i file che ne derivano
hanno un nome che lo dice. Avere dati veri non basta per parlare di norme
valide: contano anche numerosità e rappresentatività del campione.

## Regole pratiche

- Si cambia **un subtest per volta**, poi `rebuild_all.R` e `run_all.R`.
- Non si copiano item da test pubblicati, nemmeno modificati.
- Nessun nome, email o dato identificativo di chi è stato esaminato nel repository.
- Chi contribuisce, anche con poco, può comparire fra i
  [contributori](https://enricotoffalini.github.io/BII-Batteria-Intelligenza-Inventata/contributori.html):
  basta una riga in `CONTRIBUTORI.md`.
- Ogni cambiamento di item, punteggi o regole si annota in `CHANGELOG.md`.
- I punti dubbi già noti sono in fondo a ogni `items/design/<ID>.md`.
