// src/graphs/axes.typ — axis, axes.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../actions/labeled-arrow.typ": labeled-arrow

// brick: axis | family: graphs
// sig: axis(a, b|l, label: none, gap: 0.08, style: "stroke", weight: "normal", scale: 1)
// anchors: -
// uses: labeled-arrow
// variants: label beyond the tip by default (anchor and offset computed: no label-at needed) ; any direction
// alias: axe, axe orienté, direction, vecteur unitaire, axis, unit vector
// ex: axis((0, 0), (5, 0), label: $x$)
#let axis(a, b, label: none, gap: 0.08, weight: "normal", ..args) = labeled-arrow(a, b, label: label, gap: gap, weight: weight, label-style: none, ..args)

// brick: axes | family: graphs
// sig: axes(o, lx, up, down: 0, left: 0, x: none, y: none, gap: 0.08, style: "stroke", weight: "normal")
// anchors: -
// uses: axis
// variants: graph axes (long, down > 0 for negative values) (a reference frame with oblique or out-of-plane vectors: triad) ; left = x axis start before o
// alias: repère, axes, référentiel, système d'axes, axes de graphe, coordinate system, frame, graph axes
// ex: axes((0, 0), 5, 2, x: $t$, y: $u$)
#let axes(o, lx, up, down: 0, left: 0, x: none, y: none, gap: 0.08, style: "stroke", weight: "normal") = {
  let (a, b) = _xy(o, "axes")
  axis((a - left, b), (a + lx, b), label: x, gap: gap, style: style, weight: weight)
  axis((a, b - down), (a, b + up), label: y, gap: gap, style: style, weight: weight)
}
