// src/dimensions/dimension.typ — dimension, displacement.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../actions/labeled-arrow.typ": labeled-arrow
#import "../primitives/common.typ": _add, _end, _len, _mul, _sub
#import "../primitives/guide.typ": guide
#import "../primitives/tick.typ": tick

// brick: dimension | family: dimensions
// sig: dimension(a, b, label, ends: "both", scale: 0.5, anchor: "north", offset: (0, -0.08), label-at: auto, style: "dimension", weight: "thin")
// anchors: -
// uses: labeled-arrow
// variants: ends=both (arrows) | bars (|—|) | origin (|—>, abscissa from an origin) ; label at the middle
// alias: cote, cotation, longueur, distance, dimension, measure, span
// ex: dimension((0, -0.65), (6, -0.65), $L$)
#let dimension(a, b, label, ends: "both", scale: 0.5, anchor: "north", offset: (0, -0.08), label-at: auto, style: "dimension", weight: "thin", label-style: none) = {
  labeled-arrow(a, b, label: label, at: 0.5, anchor: anchor, offset: if label-at == auto { offset } else { (0, 0) }, label-at: label-at, head: ends, scale: scale, style: style, weight: weight, label-style: label-style)
}

// brick: displacement | family: dimensions
// sig: displacement(a, b|l, label: none, tick: (0.25, 0.2), at: 1, anchor: auto, offset: auto, style: "stroke", weight: "normal", scale: 1)
// anchors: -
// uses: labeled-arrow, guide
// variants: tick = (below, above) lengths of the start mark across the arrow, none = no mark ; any direction
// alias: déplacement, ddl, degré de liberté, position, x(t), u(t), coordonnée, displacement, dof, coordinate
// ex: displacement((3.5, 2.35), 1, label: $u(t)$, style: "accent-3")
#let displacement(a, b, label: none, tick: (0.25, 0.2), weight: "normal", ..args) = {
  let b = _end(a, b)
  if tick != none {
    let d = _sub(b, a)
    let (nx, ny) = _mul((-d.at(1), d.at(0)), 1 / _len(d))
    guide(_add(a, (-nx * tick.at(0), -ny * tick.at(0))), _add(a, (nx * tick.at(1), ny * tick.at(1))), style: "dimension", dash: none)
  }
  labeled-arrow(a, b, label: label, weight: weight, ..args)
}
