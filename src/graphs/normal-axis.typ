// src/graphs/normal-axis.typ — normal-axis.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _one-of, _away
#import "../primitives/trace.typ": trace
#import "../primitives/shapes.typ": ellipse
#import "../primitives/markers.typ": node
#import "../primitives/tag.typ": tag

// brick: normal-axis | family: graphs
// sig: normal-axis(p, dir: "out", r: 0.1, label: none, anchor: "east", gap: 0.06, style: "stroke", weight: "normal")
// anchors: -
// uses: ellipse, node, trace, tag
// variants: axis normal to the drawing plane at p ; dir="out" → circle with a centre dot (towards the reader), "in" → circle with a cross (away from the reader) ; label beside the circle, anchor = anchor of the label ("east" = left of the symbol)
// alias: axe hors plan, axe normal à la figure, vecteur sortant, vecteur entrant, point dans un cercle, croix dans un cercle, out of plane axis, normal axis, into the page, out of the page
// ex: normal-axis((0, 0), label: $e_3$)
#let normal-axis(p, dir: "out", r: 0.1, label: none, anchor: "east", gap: 0.06, style: "stroke", weight: "normal") = {
  let (x, y) = _xy(p, "normal-axis")
  let _ = _one-of(dir, ("out", "in"), "normal-axis", "dir")
  ellipse((x, y), r, r, style: style, weight: weight, fill: "paper")
  if dir == "out" {
    node((x, y), r: 0.3 * r, style: style)
  } else {
    let d = 0.7 * r
    trace((x - d, y - d), (x + d, y + d), style: style, weight: weight)
    trace((x - d, y + d), (x + d, y - d), style: style, weight: weight)
  }
  if label != none { tag((x, y), label, anchor: anchor, offset: _away(anchor, r + gap)) }
}
