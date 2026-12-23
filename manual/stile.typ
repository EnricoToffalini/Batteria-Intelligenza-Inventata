// Aspetto comune di manuale e protocollo.
#let verde = rgb("#0b5c55")
#let sabbia = rgb("#dcbb90")
#let crema = rgb("#f8f3ea")
#let grigio = luma(35%)
// Il primo carattere disponibile: Windows, macOS, Linux.
#let bastoni = ("Segoe UI", "Helvetica Neue", "Arial", "Liberation Sans")

// Spazio da compilare a mano e caselle dei punti.
#let campo(w: 1.1cm) = box(width: w, height: 0.85em, stroke: (bottom: 0.6pt + luma(45%)))
#let punto(n) = box(width: 1.35em, height: 1.35em, baseline: 0.32em, radius: 50%, stroke: 0.5pt + luma(55%), align(center + horizon, text(size: 0.88em)[#n]))
#let punti(..n) = n.pos().map(punto).join(h(0.25em))

// corpo e la dimensione del testo (la stessa di fontsize nel .qmd): da qui dipendono
// tabelle, titoletti, intestazioni e didascalie.
#let stile(corpo: 10pt, piede: "", titolo_corrente: true, capitoli: true, doc) = {
  set page(
    header: if titolo_corrente { context {
      let qui = here().page()
      let nuovi = query(heading.where(level: 1)).filter(h => h.location().page() == qui)
      let prima = query(heading.where(level: 1).before(here()))
      if nuovi.len() == 0 and prima.len() > 0 {
        set text(font: bastoni, size: corpo * 0.76, fill: grigio)
        prima.last().body
        v(-0.6em)
        line(length: 100%, stroke: 0.4pt + sabbia)
      }
    } },
    footer: context {
      set text(font: bastoni, size: corpo * 0.76, fill: grigio)
      grid(columns: (1fr, auto), piede, text(fill: verde, weight: "bold", size: corpo * 0.9, counter(page).display("1")))
    },
  )
  set heading(numbering: (..n) => if capitoli and n.pos().len() <= 2 { numbering("1.1", ..n) })
  set par(leading: 0.58em, spacing: 0.88em)
  set list(marker: text(fill: verde)[•], indent: 0.2em)
  show heading: set text(font: bastoni, fill: verde)
  show heading: set block(sticky: true)
  show heading.where(level: 1): it => if not capitoli {
    block(width: 100%, above: 1.5em, below: 0.7em, sticky: true, { text(size: 13pt, weight: "bold", it.body); v(-0.6em); line(length: 100%, stroke: 0.7pt + sabbia) })
  } else {
    pagebreak(weak: true)
    block(width: 100%, below: 1.3em, sticky: true, {
      if it.numbering != none { text(size: 30pt, fill: sabbia, weight: "bold", counter(heading).display("1")); h(0.35em) }
      text(size: 19pt, weight: "bold", it.body)
      v(-0.55em)
      line(length: 100%, stroke: 1.2pt + verde)
    })
  }
  show heading.where(level: 2): set text(size: calc.max(13pt, corpo * 1.25))
  show heading.where(level: 2): set block(above: 1.6em, below: 0.8em)
  show heading.where(level: 3): it => block(above: 1.15em, below: 0.6em, sticky: true, text(size: corpo, weight: "bold", it.body))
  show heading.where(level: 4): it => block(above: 1.1em, below: 0.6em, sticky: true, text(size: corpo * 0.95, weight: "semibold", fill: grigio, it.body))
  show quote.where(block: true): it => block(width: 100%, sticky: true, breakable: false, above: 0.9em, below: 1em, fill: crema, stroke: (left: 2.5pt + sabbia), inset: (x: 10pt, y: 8pt), it.body)
  set table(stroke: (x, y) => (bottom: 0.3pt + luma(82%)), inset: (x: 6pt, y: 4.2pt), fill: (x, y) => if y == 0 { rgb("#e6f0ee") })
  set table.hline(stroke: 0.7pt + verde)
  show table: set text(size: corpo * 0.9)
  show table: set par(justify: false)
  show table.cell.where(y: 0): set text(font: bastoni, size: corpo * 0.8, weight: "bold", fill: verde)
  show raw: set text(size: 0.92em)
  doc
}

// Scheda in testa a ogni subtest.
#let scheda(nome: "", dati: (), esempio: [], nota: "") = block(width: 100%, fill: crema, radius: 3pt, inset: 9pt, breakable: false, below: 1.1em,
  grid(columns: (1fr, 6.6cm), column-gutter: 14pt, align: (left + horizon, center + horizon),
    grid(columns: (auto, 1fr), column-gutter: 12pt, row-gutter: 8pt,
      ..dati.map(d => (text(font: bastoni, size: 0.78em, fill: verde, weight: "bold", d.at(0)), text(size: 0.92em, d.at(1)))).flatten()),
    block(fill: white, stroke: 0.5pt + sabbia, radius: 2pt, inset: 6pt, width: 100%, { esempio; v(-0.3em); text(font: bastoni, size: 0.72em, fill: grigio, nota) })))

#let didascalia(corpo) = block(above: 0.7em, below: 1.4em, text(font: bastoni, size: 0.8em, fill: grigio, corpo))
#let avviso(titolo, corpo) = block(width: 100%, breakable: false, fill: crema, stroke: (left: 3pt + verde), inset: (x: 12pt, y: 10pt), above: 1.2em, below: 1.4em, { text(font: bastoni, weight: "bold", size: 0.95em, fill: verde, titolo); parbreak(); corpo })
