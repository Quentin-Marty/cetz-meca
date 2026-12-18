// src/themes/palettes.typ — built-in themes and the selection of the theme (--input theme=…).
// Bricks contain NO colour, thickness or dash pattern: they ask for a style ("stroke", "accent-2"…)
// and a weight ("thin", "thick"…). Styles carry no physical meaning: a document may alias them,
// e.g. `#let load = "accent-2"`.
//
// Built-in theme: chosen at compile time, `typst compile --input theme=screen|print|bw` (any other name is an
// error, never a silent screen). Custom theme: `set-theme(my-theme)` at the start of a
// CeTZ canvas — it is stored in the canvas context, which every primitive reads when it draws.
//
// A theme = a dictionary with one entry (c: colour, dash: pattern[, deco: "zigzag"|"wave"|"coil"][, t: fill colour]
// [, zone: fill of ("zone", style), default = the plain fill][, text: colour of the labels, default = c]
// [, frame: dash of a matrix-block, where the frames of neighbouring elements overlap, default = dash])
// per style below; optional keys: `weights` (thicknesses), `paper` (background colour),
// `flat-tint` (fill colour of every style without its own `t`, e.g. white on paper), `text-paint` (one colour for every
// label, used by tools/overlap.py).
//   stroke     ordinary lines, axes, outlines
//   guide      construction lines, grids, reminders
//   dimension  dimensions, measurements
//   accent-1 … accent-11  neutral accents
// Optional key `series`: the styles of `series(k)` (default: src/themes/series.typ).
// Optional key `cycle`: ordered ((style, dash), …) used by the plot series (src/plots) when a series
// gives no style; black and white tells series apart by dash patterns since it has no colour.
#import "@preview/cetz:0.5.2"

#let default-weights = (thin: 0.5pt, normal: 1pt, medium: 1.5pt, thick: 2.5pt, heavy: 3.5pt, band: 5pt)

#let _screen = (
  stroke: (c: black, dash: none),
  guide: (c: luma(150), dash: none),
  dimension: (c: luma(60), dash: none),
  accent-1: (c: rgb("#4a7fb5"), dash: none),
  accent-2: (c: rgb("#8e5bb5"), dash: none),  // distinct from accent-3: applied load ≠ unknown
  accent-3: (c: rgb("#f39f71"), dash: none),
  accent-4: (c: rgb("#c0392b"), dash: none),
  accent-5: (c: rgb("#6aa84f"), dash: none),
  accent-6: (c: rgb("#4a7fb5"), dash: none),
  accent-7: (c: rgb("#f39f71"), dash: none),
  accent-8: (c: rgb("#6aa84f"), dash: none),
  accent-9: (c: rgb("#b58fd6"), dash: none),
  accent-10: (c: rgb("#4a7fb5"), dash: none),
  accent-11: (c: rgb("#f39f71"), dash: none),
  cycle: (("accent-1", none), ("accent-3", none), ("accent-5", none), ("accent-9", none), ("accent-4", none)),
)

// Patterns of the zones in black and white: black on opaque white, never a grey nor a gradient (a laser printer
// halftones both). 9pt / 8pt tiles: still open when a figure is printed at 40 %.
#let _pattern(size, ..marks) = tiling(size: (size, size), {
  place(rect(width: 100%, height: 100%, fill: white, stroke: none))
  for m in marks.pos() { place(m) }
})
// One diagonal and its copy one tile away, both longer than the tile and crossing its edges at mid-length: the
// lines join from tile to tile.
#let _hatching(y0, y1, s: 9pt) = _pattern(s, ..(-s / 2, s / 2).map(d => line(start: (d - s, y0 * s), end: (d + 2 * s, y1 * s), stroke: 0.4pt)))
#let _rising = _hatching(2, -1)   // like /
#let _falling = _hatching(-1, 2)  // like \
#let _dots = _pattern(8pt, ..(1.3pt, 5.3pt).map(d => move(dx: d, dy: d, circle(radius: 0.7pt, fill: black, stroke: none))))

#let themes = (
  screen: _screen,
  // Colour print: same styles, darker shades (readable on paper).
  print: _screen.pairs().map(((k, v)) => (k, if k == "cycle" { v } else { (c: v.c.darken(25%), dash: v.dash) })).to-dict(),
  // Strict black and white: grey levels + dash patterns to tell styles apart ; fills are white (they still hide
  // what is behind), zones have a pattern. Nothing that colours a label is lighter than luma(110).
  bw: (
    flat-tint: white,
    stroke: (c: black, dash: none, zone: _rising),
    guide: (c: luma(170), dash: none, zone: _falling, text: luma(110)),  // light grids, readable labels
    dimension: (c: luma(80), dash: none, zone: _falling),
    accent-1: (c: luma(90), dash: none, zone: _rising),
    accent-2: (c: luma(60), dash: "dashed", zone: _falling),
    accent-3: (c: black, dash: none, zone: _falling),
    accent-4: (c: black, dash: none, zone: _dots),
    accent-5: (c: luma(110), dash: none, zone: _rising),
    accent-6: (c: luma(60), dash: none, zone: _rising),
    accent-7: (c: luma(60), dash: "dotted", zone: _falling),
    accent-8: (c: luma(60), dash: none, zone: _dots),
    accent-9: (c: luma(110), dash: none, zone: _falling),
    accent-10: (c: black, dash: none, zone: _falling, frame: "dashed"),
    accent-11: (c: luma(80), dash: none, zone: _falling),
    // one style per element: all black, neighbours differ by their pattern and by the dash of their matrix block
    series: ("stroke", "accent-10", "accent-4", "accent-10"),
    cycle: (("accent-3", none), ("accent-3", "dashed"), ("accent-6", "dotted"), ("accent-1", "dash-dotted"), ("accent-5", "densely-dashed")),
  ),
)

// Name given on the command line, and the built-in theme it selects.
#let theme-name = sys.inputs.at("theme", default: "screen")
#let theme = themes.at(theme-name, default: none)
#if theme == none { panic("unknown theme " + repr(theme-name) + ": one of " + themes.keys().map(repr).join(", ")) }
#let is-print = theme-name in ("print", "bw")  // no coloured backgrounds

