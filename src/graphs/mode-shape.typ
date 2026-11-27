// src/graphs/mode-shape.typ — mode-shape.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _one-of
#import "@preview/cetz:0.5.2"
#import "../primitives/curves.typ": curve
#import "../primitives/guide.typ": guide
#import "../primitives/markers.typ": node
#import "../primitives/ground.typ": ground

// brick: mode-shape | family: graphs
// sig: mode-shape(o, l, f, vertical: false, rest: "dashed", mirror: false, nodes: (), node-r: 0.1, clamp: none, n: 160, style: "accent-3", weight: "thick")
// anchors: -
// uses: curve, guide, node, ground
// variants: horizontal (deflection up) or vertical (deflection to the right) ; rest = "dashed"|"solid"|none (rest line) ; mirror = also −f, thin dashed ; nodes = positions s ∈ [0, l] of zero crossings ; clamp = half-width of a clamped (hatched) end at o, none = free (cantilever mode)
// alias: déformée, mode propre, mode de console, poutre encastrée, forme modale, mode de vibration, flèche, mode shape, deflection, eigenmode
// ex: mode-shape((0, 0), 3.6, t => 0.65 * calc.sin(t / 3.6 * 180deg), mirror: true)
#let mode-shape(o, l, f, vertical: false, rest: "dashed", mirror: false, nodes: (), node-r: 0.1, clamp: none, n: 160, style: "accent-3", weight: "thick") = {
  let (x, y) = _xy(o, "mode-shape")
  let _ = _one-of(rest, ("dashed", "dotted", "solid", none), "mode-shape", "rest")
  let pt(s, v) = if vertical { (x + v, y + s) } else { (x + s, y + v) }
  if clamp != none { let c = if vertical { clamp } else { -clamp }; ground(pt(0, -c), pt(0, c)) }  // hatches away from the beam
  if rest != none { guide(pt(0, 0), pt(l, 0), dash: if rest == "solid" { none } else { rest }) }
  curve(s => pt(s, f(s)), 0, l, param: true, n: n, style: style, weight: weight)
  if mirror { curve(s => pt(s, -f(s)), 0, l, param: true, n: n, style: style, weight: "thin", dash: "dashed") }
  for s in nodes { node(pt(s, 0), r: node-r) }
}
