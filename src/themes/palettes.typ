// src/themes/palettes.typ — built-in themes and the selection of the theme (--input theme=…).
// Bricks contain NO colour, thickness or dash pattern: they ask for a style ("stroke", "accent-2"…)
// and a weight ("thin", "thick"…). Styles carry no physical meaning: a document may alias them,
// e.g. `#let load = "accent-2"`.
//
// Built-in theme: chosen at compile time, `typst compile --input theme=screen|print|bw`
// (French aliases: ecran, impression, nb). Custom theme: `set-theme(my-theme)` at the start of a
// CeTZ canvas — it is stored in the canvas context, which every primitive reads when it draws.
//
// A theme = a dictionary with one entry (c: colour, dash: pattern[, deco: "zigzag"|"wave"|"coil"][, t: fill colour])
// per style below; optional keys: `weights` (thicknesses), `paper` (background colour),
// `flat-tint` (fill colour of every style without its own `t`, e.g. for black and white), `text-paint` (one colour for every
// label, used by tools/overlap.py).
//   stroke     ordinary lines, axes, outlines
//   guide      construction lines, grids, reminders
//   dimension  dimensions, measurements
//   accent-1 … accent-11  neutral accents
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

#let themes = (
  screen: _screen,
  // Colour print: same styles, darker shades (readable on paper).
  print: _screen.pairs().map(((k, v)) => (k, if k == "cycle" { v } else { (c: v.c.darken(25%), dash: v.dash) })).to-dict(),
  // Strict black and white: grey levels + dash patterns to tell styles apart ; one fill grey per accent
  // (two filled regions of different styles stay distinct).
  bw: (
    flat-tint: luma(225),
    stroke: (c: black, dash: none),
    guide: (c: luma(170), dash: none),
    dimension: (c: luma(80), dash: none),
    accent-1: (c: luma(90), dash: none, t: luma(210)),
    accent-2: (c: luma(60), dash: "dashed", t: luma(238)),
    accent-3: (c: black, dash: none, t: luma(246)),
    accent-4: (c: black, dash: none, t: luma(200)),
    accent-5: (c: luma(120), dash: none, t: luma(188)),
    accent-6: (c: luma(60), dash: none, t: luma(216)),
    accent-7: (c: luma(60), dash: "dotted", t: luma(232)),
    accent-8: (c: luma(60), dash: none, t: luma(196)),
    accent-9: (c: luma(200), dash: none, t: luma(242)),
    accent-10: (c: luma(160), dash: none, t: luma(220)),
    accent-11: (c: luma(80), dash: none, t: luma(205)),
    cycle: (("accent-3", none), ("accent-3", "dashed"), ("accent-6", "dotted"), ("accent-1", "dash-dotted"), ("accent-5", "densely-dashed")),
  ),
)
#let _aliases = (ecran: "screen", impression: "print", nb: "bw")

// Raw name given on the command line, and the built-in theme it selects.
#let theme-name = sys.inputs.at("theme", default: "screen")
#let _key = _aliases.at(theme-name, default: theme-name)
#let theme = themes.at(_key, default: themes.screen)
#let is-print = _key in ("print", "bw")  // no coloured backgrounds

