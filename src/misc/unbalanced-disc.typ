// src/misc/unbalanced-disc.typ — unbalanced-disc.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../actions/arcs.typ": arc-label
#import "../primitives/arrow.typ": arrow
#import "../primitives/markers.typ": node
#import "../primitives/shapes.typ": ellipse
#import "../primitives/tag.typ": tag
#import "../primitives/guide.typ": guide
#import "../primitives/common.typ": _anchor-beyond

// brick: unbalanced-disc | family: misc
// sig: unbalanced-disc(c, R, r, angle, hole: 0.24, fill: "accent-1", hole-style: "accent-4", label: $r$, angle-label: $theta$)
// anchors: -
// uses: ellipse, node, guide, arrow, arc-label, tag
// variants: hole at distance r from the axis, angle from the downward vertical ; r beside the visible part of the radius, θ under the start of the angle arc (it needs an angle of about 40° or more when the hole is near the rim) ; label/angle-label = none to hide
// alias: balourd, disque percé, excentrique, masse excentrée, excitateur, vibreur, unbalanced mass, eccentric, exciter, rotor
// ex: unbalanced-disc((0, 0), 1.7, 1.15, 32deg)
#let unbalanced-disc(c, R, r, angle, hole: 0.24, fill: "accent-1", hole-style: "accent-4", label: $r$, angle-label: $theta$) = {
  let (x, y) = _xy(c, "unbalanced-disc")
  let h = (x + r * calc.sin(angle), y - r * calc.cos(angle))
  ellipse(c, R, R, weight: "medium", fill: fill)
  guide((x, y + 0.24 * R), (x, y - 0.88 * R), style: "stroke")
  arrow(c, h, scale: 0.5)
  node(c, r: 0.09, style: "stroke", outline: "thin")
  node(h, r: hole, style: hole-style, fill: false, outline: "medium")
  // r beside the visible part of the radius, on the side away from the angle arc ; θ under the start of the arc
  let (nx, ny) = if angle >= 0deg { (calc.cos(angle), calc.sin(angle)) } else { (-calc.cos(angle), -calc.sin(angle)) }
  let m = (r - hole) / 2  // middle of the visible part of the radius (outside the hole)
  if label != none { tag((x + m * calc.sin(angle) + 0.08 * nx, y - m * calc.cos(angle) + 0.08 * ny), label, anchor: _anchor-beyond(nx, ny)) }
  let ar = calc.min(0.75, 0.85 * (r - hole))
  arc-label(c, ar, -90deg, -90deg + angle, label: angle-label, scale: 0.4, style: "dimension", weight: "thin",
    label-at: (x + 0.17, y - ar - 0.17), anchor: "north")  // clear of the vertical
}
