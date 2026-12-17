// src/primitives/callout.typ — callout: a marked point with a leader line to its label.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _sub, _len, _add, _mul, _unit, _anchor-beyond
#import "markers.typ": node
#import "guide.typ": guide
#import "tag.typ": tag

// brick: callout | family: primitives
// sig: callout(p, q, body, r: 0.11, fill: true, outline: none, gap: 0.04, anchor: auto, style: "accent-4")
// anchors: -
// uses: node, guide, tag
// variants: marker of radius r at p (fill / outline as node: true, false, "tint", a style, ("zone", style)), solid leader line from the edge of the marker (+ gap) to q, label at q ; anchor auto = side of the label facing p
// alias: repère, renvoi, flèche de rappel, ligne de rappel, nœud de vibration, annotation d'un point, callout, leader line, marker label
// ex: callout((0, 0), (0.6, 0.7), [node])
#let callout(p, q, body, r: 0.11, fill: true, outline: none, gap: 0.04, anchor: auto, style: "accent-4") = {
  let d = _sub(q, p)
  let u = _unit(d, "callout")
  node(p, r: r, style: style, fill: fill, outline: outline)
  guide(_add(p, _mul(u, r + gap)), q, style: style, dash: none)
  let a = if anchor != auto { anchor } else { _anchor-beyond(..u) }
  tag(_add(q, _mul(u, 0.05)), body, anchor: a, style: style)
}
