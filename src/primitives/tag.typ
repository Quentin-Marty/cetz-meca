// src/primitives/tag.typ — tag.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add, _fill

// brick: tag | family: primitives
// sig: tag(p, body, style: none, anchor: "center", offset: (0, 0), size: none, angle: 0deg, padding: 0, on: none)
// anchors: -
// uses: -
// variants: style=none (plain text) | any style (coloured text ; theme key `text` of the style, else its colour) ; size = relative text size (0.85em) ; on = fill of the area under the label: on a ("zone", style) drawn as a pattern (black and white) the label gets a plain background
// alias: étiquette, label, texte, nom, annotation, legend
// ex: tag((1, 0.3), $k$, style: "accent-5", anchor: "south")
#let tag(p, body, style: none, anchor: "center", offset: (0, 0), size: none, angle: 0deg, padding: 0, on: none) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: content
  let q = if offset == (0, 0) { p } else if type(p) == array and p.len() == 2 { _add(p, offset) } else { (rel: offset, to: p) }
  let b = if size == none { body } else { text(size: size, body) }
  // theme key `text-paint` (used by tools/overlap.py) forces the colour of every label
  let tp = th.at("text-paint", default: none)
  let b = if tp != none { text(fill: tp, b) } else if style == none { b } else { let s = _style(style, th); text(fill: s.at("text", default: s.c), b) }
  let b = if type(_fill(on, th)) == tiling { box(fill: paper-of(th), outset: 0.1em, b) } else { b }
  if angle == 0deg and padding == 0 { content(q, anchor: anchor, b) } else { content(q, anchor: anchor, angle: angle, padding: padding, b) }
})
