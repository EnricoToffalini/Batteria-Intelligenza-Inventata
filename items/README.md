# Item bank BII

Gli item sono semplici file CSV: si possono leggere e modificare con Excel,
LibreOffice Calc o un editor di testo. Ogni riga è un item; le colonne sono
descritte in [ITEM_SCHEMA.md](ITEM_SCHEMA.md).
La provenienza e le regole per sostituire i materiali sono in
[PROVENANCE.md](PROVENANCE.md).

Tutti i quindici subtest hanno una forma completa in stato `draft`: pronta per
revisione umana e prove didattiche, non calibrata.

I CSV di PG, SM e dei subtest visivi (MR, RP, MO, MP, CL, SS, DM) sono nati da
generatori con seed fisso (`R/build_pg_items.R`, `R/build_sm_items.R`,
`R/build_visual_items.R`), che documentano i vincoli rispettati. La fonte
modificabile a mano resta il CSV, ed è sul CSV che i test verificano i vincoli:
rilanciare un generatore cancella le modifiche.

Per ogni subtest, il piano in [`design/`](design/) dice che cosa quel subtest
deve e **non** deve diventare, e quali vincoli rispettano gli item attuali.
Leggerlo prima di sostituire un item: è lì che è scritto, per esempio, perché in
CS una risposta gentile senza meccanismo vale 1 e non 2, o perché in QS ogni item
deve avere un passaggio intermedio identificabile.

`RR.csv` usa sei simboli geometrici e **nessun altro**: il set è dichiarato in
`spec/subtests/RR.yml` e un test fallisce se ne compare un settimo.

Se apri questi CSV con Excel e vedi caratteri strani al posto di lettere
accentate o simboli, importa il file scegliendo la codifica **UTF-8** invece di
aprirlo con un doppio clic.

Non cambiare mai un `item_id` già usato. Se un item non va più bene, marcarlo
come ritirato o sostituirlo con un nuovo ID. La colonna `order` invece può
cambiare: è la posizione nella forma, non l'identità dell'item.

## Dopo aver modificato un item bank

Libretti, moduli, norme, manuale e sito derivano dagli item: si rigenerano, non
si modificano a mano.

```powershell
Rscript R/rebuild_all.R
Rscript tests/run_all.R
```
