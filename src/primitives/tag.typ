// src/primitives/tag.typ — tag.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add

// brick: tag | family: primitives
// sig: tag(p, body, style: none, anchor: "center", offset: (0, 0), size: none, angle: 0deg, padding: 0)
// anchors: -
// uses: -
// variants: style=none (plain text) | any style (coloured text) ; size = relative text size (0.85em)
// alias: étiquette, label, texte, nom, annotation, legend
// ex: tag((1, 0.3), $k$, style: "accent-5", anchor: "south")
#let tag(p, body, style: none, anchor: "center", offset: (0, 0), size: none, angle: 0deg, padding: 0) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: content
  let q = if offset == (0, 0) { p } else if type(p) == array and p.len() == 2 { _add(p, offset) } else { (rel: offset, to: p) }
  let b = if size == none { body } else { text(size: size, body) }
  // theme key `text-paint` (used by tools/overlap.py) forces the colour of every label
  let tp = th.at("text-paint", default: none)
  let b = if tp != none { text(fill: tp, b) } else if style == none { b } else { text(fill: ink(theme: th, style), b) }
  if angle == 0deg and padding == 0 { content(q, anchor: anchor, b) } else { content(q, anchor: anchor, angle: angle, padding: padding, b) }
})
