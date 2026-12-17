// src/elements/mass.typ — wheel, mass, point-mass.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/common.typ": _add, _group, _resolve
#import "../primitives/markers.typ": node
#import "../primitives/shapes.typ": rectangle
#import "../primitives/tag.typ": tag

// brick: wheel | family: elements
// sig: wheel(c, r: 0.15, style: "stroke", weight: "normal")
// anchors: -
// uses: node
// variants: -
// alias: roue, galet, rouleau, wheel, roller
// ex: wheel((0, 0.15))
#let wheel(c, r: 0.15, style: "stroke", weight: "normal") = node(c, r: r, style: style, fill: false, outline: weight)

// brick: mass | family: elements
// sig: mass(a, l: 1, h: 1, label: none, wheels: 0, r: 0.15, fill: none, style: "stroke", weight: "medium", dash: auto, id: none)
// anchors: left, right, top, bottom, center, bottom-left, top-right
// uses: rectangle, wheel, tag
// variants: wheels=0 (block) | 2 (cart, wagon, car) ; a = bottom-left corner (point or CeTZ anchor) ; fill=none|style|("zone", style)
// alias: masse, bloc, solide, chariot, wagonnet, wagon, voiture, véhicule, plancher rigide, m, mass, block, cart, car, body
// ex: mass((3, 0), l: 1, h: 2, label: $m$, wheels: 2)
#let mass(a, l: 1, h: 1, label: none, wheels: 0, r: 0.15, fill: none, style: "stroke", weight: "medium", dash: auto, id: none) = _resolve((a,), ((a,)) => {
  let (x, y) = a
  rectangle(a, (x + l, y + h), style: style, weight: weight, fill: fill, dash: dash)
  if wheels > 0 {
    let i = 0.2 * l
    let r = calc.min(r, 0.25 * l)  // two wheels never overlap on a small mass
    for k in range(wheels) { wheel((x + i + k * (l - 2 * i) / calc.max(wheels - 1, 1), y - r), r: r) }
  }
  if label != none { tag((x + l / 2, y + h / 2), label, on: fill) }
  _group(id, (left: (x, y + h / 2), right: (x + l, y + h / 2), top: (x + l / 2, y + h), bottom: (x + l / 2, y),
    center: (x + l / 2, y + h / 2), bottom-left: a, top-right: (x + l, y + h)), ())
})

// brick: point-mass | family: elements
// sig: point-mass(c, r: 0.2, label: none, anchor: "west", offset: auto, style: "stroke", label-style: auto)
// anchors: -
// uses: node, tag
// variants: label beside the mass on the side given by anchor, at r + 0.1 (offset = explicit shift instead)
// alias: masse ponctuelle, boule, masse concentrée, lumped mass, bob, point mass
// ex: point-mass((0, 3), label: $m$)
#let point-mass(c, r: 0.2, label: none, anchor: "west", offset: auto, style: "stroke", label-style: auto) = {
  let ls = if label-style != auto { label-style } else if style == "stroke" { none } else { style }
  if offset == auto { node(c, r: r, style: style, label: label, anchor: anchor, gap: 0.1, label-style: ls) } else {
    node(c, r: r, style: style)
    if label != none { tag(c, label, anchor: anchor, offset: offset, style: ls) }
  }
}
