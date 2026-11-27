// src/primitives/arrow.typ — arrow.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _mark

// brick: arrow | family: primitives
// sig: arrow(..pts, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto)
// anchors: -
// uses: -
// variants: head=end|start|both|bars|origin|none ; several points = bent arrow
// alias: flèche, vecteur, tête de flèche, arrowhead, vector
// ex: arrow((0, 0), (1.5, 0), style: "accent-2", weight: "thick")
#let arrow(..pts, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: line
  line(..pts.pos(), mark: _mark(head, scale), stroke: pen(theme: th, style, weight, dash: dash))
})
