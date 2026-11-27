// src/graphs/discrete-mode.typ — discrete-mode.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../primitives/guide.typ": guide
#import "../primitives/trace.typ": trace
#import "../primitives/arrow.typ": arrow
#import "../primitives/markers.typ": node
#import "../primitives/tag.typ": tag
#import "../supports/fixed-support.typ": fixed-support

// brick: discrete-mode | family: graphs
// sig: discrete-mode(o, l, v, h: 1.2, values: (), names: (), walls: true, style: "accent-3", weight: "thick")
// anchors: -
// uses: guide, fixed-support, trace, arrow, node, tag
// variants: mode shape of a chain of masses fixed at both ends: rest line of length l from o, masses equally spaced, displacement v_i × h drawn as arrow + node, polyline through the masses ; values = labels of the displacements (outside), names = labels of the masses (inside) ; walls = fixed supports at both ends
// alias: déformée discrète, mode d'une chaîne de masses, vecteur propre, mode à n ddl, corde à masses, discrete mode shape, eigenvector, mode of a mass chain
// ex: discrete-mode((0, 0), 9, (1, -0.5), values: ([$1$], [$-0.5$]), names: ($m_1$, $m_2$))
#let discrete-mode(o, l, v, h: 1.2, values: (), names: (), walls: true, style: "accent-3", weight: "thick") = {
  let (x0, y) = _xy(o, "discrete-mode")
  let dx = l / (v.len() + 1)
  guide((x0, y), (x0 + l, y), weight: "normal", dash: none)
  if walls {
    fixed-support((x0, y), width: 1, spacing: 0.35)
    fixed-support((x0 + l, y), normal: (1, 0), width: 1, spacing: 0.35)
  }
  let pts = v.enumerate().map(((i, a)) => (x0 + dx * (i + 1), y + h * a))
  trace((x0, y), ..pts, (x0 + l, y), style: style, weight: weight)
  for (i, a) in v.enumerate() {
    let (x, ya) = pts.at(i)
    arrow((x, y), (x, ya), style: style)
    let up = a > 0
    node((x, ya), r: 0.13, style: style, label: values.at(i, default: none), anchor: if up { "south" } else { "north" }, gap: 0.09, label-style: style)
    if i < names.len() { tag((x, y + if up { -0.18 } else { 0.18 }), names.at(i), anchor: if up { "north" } else { "south" }) }
  }
}
