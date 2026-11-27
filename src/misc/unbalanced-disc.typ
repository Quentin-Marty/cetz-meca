// src/misc/unbalanced-disc.typ — unbalanced-disc.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../actions/arcs.typ": arc-label
#import "../primitives/arrow.typ": arrow
#import "../primitives/markers.typ": node
#import "../primitives/shapes.typ": ellipse
#import "../primitives/tag.typ": tag
#import "../primitives/trace.typ": trace

// brick: unbalanced-disc | family: misc
// sig: unbalanced-disc(c, R, r, angle, hole: 0.24, fill: "accent-1", hole-style: "accent-4", label: $r$, angle-label: $theta$)
// anchors: -
// uses: ellipse, node, trace, arrow, arc-label, tag
// variants: hole at distance r from the axis, angle from the downward vertical ; label/angle-label = none to hide
// alias: balourd, disque percé, excentrique, masse excentrée, excitateur, vibreur, unbalanced mass, eccentric, exciter, rotor
// ex: unbalanced-disc((0, 0), 1.7, 1.15, 32deg)
#let unbalanced-disc(c, R, r, angle, hole: 0.24, fill: "accent-1", hole-style: "accent-4", label: $r$, angle-label: $theta$) = {
  let (x, y) = c
  let h = (x + r * calc.sin(angle), y - r * calc.cos(angle))
  ellipse(c, R, R, weight: "medium", fill: fill)
  trace((x, y + 0.4), (x, y - 1.5), weight: "thin", dash: "dashed")
  arrow(c, h, scale: 0.5)
  node(c, r: 0.09, style: "stroke", outline: "thin")
  node(h, r: hole, style: hole-style, fill: false, outline: "medium")
  if label != none { tag((x + 0.5, y - 0.38), label, anchor: "west") }
  arc-label(c, 0.75, -90deg, -90deg + angle, label: angle-label, scale: 0.4, style: "dimension", weight: "thin",
    label-at: (x + 0.17, y - 0.92), anchor: "north")
}
