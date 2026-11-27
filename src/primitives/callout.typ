// src/primitives/callout.typ — callout: a marked point with a leader line to its label.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _sub, _len, _add, _mul
#import "markers.typ": node
#import "guide.typ": guide
#import "tag.typ": tag

// brick: callout | family: primitives
// sig: callout(p, q, body, r: 0.11, fill: true, outline: none, gap: 0.04, anchor: auto, style: "accent-4")
// anchors: -
// uses: node, guide, tag
// variants: marker of radius r at p (fill / outline as node), solid leader line from the edge of the marker (+ gap) to q, label at q ; anchor auto = side of the label facing p
// alias: repère, renvoi, flèche de rappel, ligne de rappel, nœud de vibration, annotation d'un point, callout, leader line, marker label
// ex: callout((0, 0), (0.6, 0.7), [node])
#let callout(p, q, body, r: 0.11, fill: true, outline: none, gap: 0.04, anchor: auto, style: "accent-4") = {
  let d = _sub(q, p)
  let u = _mul(d, 1 / _len(d))
  node(p, r: r, style: style, fill: fill, outline: outline)
  guide(_add(p, _mul(u, r + gap)), q, style: style, dash: none)
  let a = if anchor != auto { anchor } else {
    let v = if u.at(1) > 0.38 { "south" } else if u.at(1) < -0.38 { "north" } else { "" }
    let h = if u.at(0) > 0.38 { "west" } else if u.at(0) < -0.38 { "east" } else { "" }
    if v != "" and h != "" { v + "-" + h } else if v != "" { v } else { h }
  }
  tag(_add(q, _mul(u, 0.05)), body, anchor: a, style: style)
}
