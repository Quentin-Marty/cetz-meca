// src/primitives/markers.typ — node, cross.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

// brick: node | family: primitives
// sig: node(c, r: 0.1, style: "accent-4", fill: true, outline: none, dash: auto)
// anchors: -
// uses: -
// variants: fill=true (solid)|false|"tint" ; outline=none|weight (contour in the same style)
// alias: point, nœud, noeud, disque, rond, marqueur, dot, marker, circle
// ex: node((1, 0), r: 0.1)
#let node(c, r: 0.1, style: "accent-4", fill: true, outline: none, dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: circle
  let f = if fill == true { ink(theme: th, style) } else if fill == "tint" { tint(theme: th, style) } else { none }
  circle(c, radius: r, fill: f, stroke: if outline == none { none } else { pen(theme: th, style, outline, dash: dash) })
})

// brick: cross | family: primitives
// sig: cross(c, r: 0.07, style: "stroke", weight: "normal")
// anchors: -
// uses: trace
// variants: + shaped marker of half-size r
// alias: croix, marqueur, point de mesure, cross, plus marker
// ex: cross((1, 1), style: "accent-4")
#let cross(c, r: 0.07, style: "stroke", weight: "normal") = {
  let (x, y) = c
  trace((x - r, y), (x + r, y), style: style, weight: weight)
  trace((x, y - r), (x, y + r), style: style, weight: weight)
}
