// src/actions/distributed-load.typ — distributed-load.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/arrow.typ": arrow
#import "../primitives/common.typ": _add, _sub

// brick: distributed-load | family: actions
// sig: distributed-load(pts, vec, toward: false, scale: 0.45, style: "stroke", weight: "normal")
// anchors: -
// uses: arrow
// variants: vec = vector or function (p, i) => vector (variable intensity) ; toward=true → arrows end on the points
// alias: charge répartie, chargement réparti, pression, densité linéique, q(x), f(x), distributed load, pressure
// ex: distributed-load(range(9).map(k => (0.2 + k * 0.55, 1.0)), (0, -0.7))
#let distributed-load(pts, vec, toward: false, scale: 0.45, style: "stroke", weight: "normal") = {
  for (i, p) in pts.enumerate() {
    let v = if type(vec) == function { vec(p, i) } else { vec }
    if toward { arrow(_sub(p, v), p, scale: scale, style: style, weight: weight) } else { arrow(p, _add(p, v), scale: scale, style: style, weight: weight) }
  }
}
