// src/actions/distributed-load.typ — distributed-load.
#import "../themes/mod.typ": *
#import "../primitives/arrow.typ": arrow
#import "../primitives/common.typ": _add, _sub
#import "../primitives/trace.typ": trace

// brick: distributed-load | family: actions
// sig: distributed-load(pts, vec, toward: false, envelope: false, scale: 0.45, style: "stroke", weight: "normal")
// anchors: -
// uses: arrow, trace
// variants: vec = vector or function (p, i) => vector (variable intensity) ; toward=true → arrows end on the points ; envelope=true → line through the free ends of the arrows (load diagram, linear stress)
// alias: charge répartie, chargement réparti, pression, diagramme de charge, contrainte linéaire, charge triangulaire, densité linéique, q(x), f(x), distributed load, pressure, load diagram, triangular load
// ex: distributed-load(range(9).map(k => (0.2 + k * 0.55, 1.0)), (0, -0.7))
#let distributed-load(pts, vec, toward: false, envelope: false, scale: 0.45, style: "stroke", weight: "normal") = {
  let vs = pts.enumerate().map(((i, p)) => if type(vec) == function { vec(p, i) } else { vec })
  for (p, v) in pts.zip(vs) {
    if toward { arrow(_sub(p, v), p, scale: scale, style: style, weight: weight) } else { arrow(p, _add(p, v), scale: scale, style: style, weight: weight) }
  }
  if envelope and pts.len() > 1 { trace(..pts.zip(vs).map(((p, v)) => if toward { _sub(p, v) } else { _add(p, v) }), style: style, weight: weight) }
}
