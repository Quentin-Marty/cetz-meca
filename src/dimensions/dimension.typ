// src/dimensions/dimension.typ — dimension, displacement.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../actions/labeled-arrow.typ": labeled-arrow
#import "../primitives/common.typ": _add, _end, _len, _mul, _sub, _unit, _anchor-beyond, _two, _resolve
#import "../primitives/guide.typ": guide
#import "../primitives/tick.typ": tick

// brick: dimension | family: dimensions
// sig: dimension(a, b, label, ends: "both", side: -1, gap: 0.08, scale: 1, anchor: auto, offset: auto, label-at: auto, style: "dimension", weight: "thin", label-style: none)
// anchors: -
// uses: labeled-arrow
// variants: ends=both (arrows) | bars (|—|) | origin (|—>, abscissa from an origin) ; label at the middle, beside the line on side -1 (right of a→b: below a left→right line, right of an upward one) or 1, never on it ; anchor/offset = explicit placement
// alias: cote, cotation, longueur, distance, dimension, measure, span
// ex: dimension((0, -0.65), (6, -0.65), $L$)
#let dimension(a, b, label, ends: "both", side: -1, gap: 0.08, scale: 1, anchor: auto, offset: auto, label-at: auto, style: "dimension", weight: "thin", label-style: none) = _resolve(_two(a, b), ((a, b)) => {
  let (an, off) = if anchor == auto and offset == auto {
    let (ux, uy) = _unit(_sub(b, a), "dimension")
    let (nx, ny) = (-side * uy, side * ux)  // normal on the label side
    (_anchor-beyond(nx, ny), (gap * nx, gap * ny))
  } else { (if anchor == auto { "north" } else { anchor }, if offset == auto { (0, -0.08) } else { offset }) }
  labeled-arrow(a, b, label: label, at: 0.5, anchor: an, offset: if label-at == auto { off } else { (0, 0) }, label-at: label-at, head: ends, scale: scale, style: style, weight: weight, label-style: label-style)
})

// brick: displacement | family: dimensions
// sig: displacement(a, b|l, label: none, tick: none, at: 1, anchor: auto, offset: auto, style: "stroke", weight: "normal", scale: 1)
// anchors: -
// uses: labeled-arrow, guide
// variants: tick = (below, above) lengths of a start mark across the arrow, e.g. (0.25, 0.2) ; none = no mark ; any direction ; a, b may be CeTZ anchors
// alias: déplacement, ddl, degré de liberté, position, x(t), u(t), coordonnée, displacement, dof, coordinate
// ex: displacement((3.5, 2.35), 1, label: $u(t)$, style: "accent-3")
#let displacement(a, b, label: none, tick: none, weight: "normal", ..args) = _resolve(_two(a, b), ((a, b)) => {
  if tick != none {
    let d = _sub(b, a)
    let (ux, uy) = _unit(d, "displacement")
    let (nx, ny) = (-uy, ux)
    guide(_add(a, (-nx * tick.at(0), -ny * tick.at(0))), _add(a, (nx * tick.at(1), ny * tick.at(1))), style: "dimension", dash: none)
  }
  labeled-arrow(a, b, label: label, weight: weight, ..args)
})
