# Colonne dell'item bank

Il formato iniziale è volutamente ridotto. Le colonne obbligatorie sono:

| Colonna | Significato |
|---|---|
| `item_id` | ID stabile, ad esempio `SP-SC-03` |
| `subtest` | ID del subtest, ad esempio `SP` |
| `item_type` | `practice` oppure `scored` |
| `order` | Ordine provvisorio di somministrazione |
| `family` | Famiglia di item, utile per evitare troppa ripetizione |
| `difficulty_rank` | Difficoltà progettuale da 1 in su, non una stima empirica |
| `difficulty_target` | Posizione progettuale usata nelle simulazioni, non calibrata |
| `prompt` | Consegna da leggere o mostrare |
| `scoring_key` | Criterio sintetico della risposta corretta |
| `max_points` | Punteggio massimo dell'item |
| `scoring_rubric` | Regola concreta per assegnare il punteggio |
| `rubric_ref` | Collegamento alla rubrica dettagliata in Markdown |
| `source_status` | `mock`, `pilot` o `empirical` |
| `review_status` | `draft`, `reviewed` oppure `retired` |

`source_status = empirical` significa soltanto che l'item è stato rivisto sulla
base di dati documentati: non implica norme empiriche o validità clinica.

## Colonne per gli item a scelta multipla

Sono obbligatorie quando il `response_format` del subtest contiene
`multiple_choice` (RS, RR, MR, RP). I test le verificano.

| Colonna | Significato |
|---|---|
| `option_a` … `option_d` | Le alternative, tutte compilate e diverse fra loro (MR ne ha cinque, fino a `option_e`) |
| `correct_answer` | La lettera dell'alternativa corretta: `A`, `B`, `C`, `D` (o `E`) |
| `distractor_rationale` | Perché ogni distrattore è un errore plausibile |

`scoring_key` deve riportare il **testo** dell'alternativa indicata da
`correct_answer`: è il controllo che intercetta l'errore più facile da
introdurre modificando un item a mano, cioè spostare un'opzione senza
aggiornare la lettera.

Un distrattore non è un riempitivo. Deve corrispondere a un errore che qualcuno
può davvero fare: campo semantico corretto ma relazione sbagliata, stadio
sbagliato di una trasformazione, quasi sinonimo del termine di partenza.

## Come sono scritte le figure

Le figure sono codici di testo, disegnati da `R/draw.R`. Un codice
sbagliato produce un errore, non una figura vuota.

**MR e DM.** Un elemento è `forma.opzioni`; più elementi si uniscono con `+`.

| Parte | Valori |
|---|---|
| forma | `cerchio` `quadrato` `triangolo` `rombo` `pentagono` `esagono` `stella` `croce` `semicerchio` `rettangolo` |
| riempimento | `v` vuoto, `g` grigio, `n` nero |
| grandezza | `s` piccola, `m` media, `l` grande |
| quantità | `x2` … `x6` |
| posizione | `p1` … `p9`, come i tasti di un telefono (1 in alto a sinistra) |
| punti | `punti.159` = punti neri in 1, 5 e 9 |
| tratti | `tratti.hvda`: orizzontale, verticale, diagonale \, diagonale /; `t b l r` = lati |
| linea | `linea.1478` = linea che unisce quelle posizioni |

Esempio: `esagono.v.l+triangolo.n.s` è un triangolo nero piccolo in un esagono
vuoto grande. In MR la colonna `stimulus` contiene la matrice: `|` separa le
celle, `/` le righe, `?` è la casella da trovare.

**RP.** Figure piane: righe separate da `/`, `0` vuoto, `1` chiaro, `2` nero;
`^45` = inclinata di 45 gradi. Solidi: un cubo per ogni gruppo di tre cifre (x, y,
z), uniti da `-`. Viste: altezze delle colonne di cubi (prima riga in fondo), poi
`>F` (freccia davanti) o `>R` (freccia a destra).

**MO.** `N` nero, `B` bianco, `1`–`4` tassello diagonale con l'angolo nero in alto
a sinistra, in alto a destra, in basso a destra, in basso a sinistra.

**MP.** Incroci come `B3` (colonna, riga dall'alto); `closed` = strade chiuse
(`B2-B3`), `forbidden` = zone grigie, `via` = tappe in ordine, `route` = soluzione.

**CL, SS e DM** hanno un formato proprio, senza punteggio per riga: CL due stringhe
e la chiave `U`/`D`; SS una casella per riga con `is_target`; DM un disegno per
riga con ruolo, coppia e posizione sulla tavola.

## Che cosa succede se cambi un item bank

`order` è la posizione nella forma e può cambiare; `item_id` è l'identità
dell'item e non cambia mai. Dopo una modifica si lancia
`Rscript R/rebuild_all.R` e poi `Rscript tests/run_all.R`.
