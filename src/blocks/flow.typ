// src/blocks/flow.typ — flow-box, flow-arrow.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/arrow.typ": arrow
#import "../primitives/common.typ": _add, _mid, _xy
#import "../primitives/shapes.typ": rectangle
#import "../primitives/tag.typ": tag

// brick: flow-box | family: blocks
// sig: flow-box(c, w, h, body, style: "stroke", weight: "medium", radius: 0.1, fill: auto)
// anchors: -
// uses: rectangle, tag
// variants: c = centre ; fill=auto (tint of the style) | none | style | ("zone", style) ; body centred
// alias: boîte, bloc, étape, case de schéma-bloc, organigramme, block, box, step, flowchart
// ex: flow-box((0, 0), 2.4, 0.9, [signal $s(t)$], style: "accent-1")
#let flow-box(c, w, h, body, style: "stroke", weight: "medium", radius: 0.1, fill: auto) = {
  let (x, y) = _xy(c, "flow-box")
  let fill = if fill == auto { style } else { fill }
  rectangle((x - w / 2, y - h / 2), (x + w / 2, y + h / 2), radius: radius, style: style, weight: weight, fill: fill)
  tag(c, align(center, body), on: fill)
}

// brick: flow-arrow | family: blocks
// sig: flow-arrow(..pts, label: none, below: none, gap: 0.08, style: "stroke", weight: "normal")
// anchors: -
// uses: arrow, tag
// variants: several points = bent arrow ; label (above, or right of a vertical segment) and below = texts at the middle of the first segment
// alias: flèche de schéma-bloc, liaison, transition, enchaînement, opération, flow arrow, connector
// ex: flow-arrow((2.4, 0), (6.1, 0), label: [Fourier])
#let flow-arrow(..pts, label: none, below: none, gap: 0.08, style: "stroke", weight: "normal") = {
  let p = pts.pos()
  arrow(..p, style: style, weight: weight)
  let m = _mid(p.at(0), p.at(1))
  let vertical = p.at(0).at(0) == p.at(1).at(0)
  if label != none {
    if vertical { tag(_add(m, (gap + 0.07, 0)), label, anchor: "west") } else { tag(_add(m, (0, gap)), label, anchor: "south") }
  }
  if below != none { tag(_add(m, (0, -gap)), below, anchor: "north") }
}
