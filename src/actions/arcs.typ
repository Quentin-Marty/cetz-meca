// src/actions/arcs.typ — arc-label, moment.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "labeled-arrow.typ": _anchor-beyond
#import "../primitives/arc-arrow.typ": arc-arrow
#import "../primitives/common.typ": _add
#import "../primitives/tag.typ": tag

// brick: arc-label | family: actions
// sig: arc-label(c, r, start, stop, label: none, head: "end", scale: 0.5, label-at: auto, anchor: auto, style: "stroke", weight: "normal")
// anchors: -
// uses: arc-arrow, tag
// variants: label-at=auto → beside the middle of the arc ; head=end|start|both|none
// alias: arc nommé, arc étiqueté, labelled arc
// ex: arc-label((0, 0), 0.6, 0deg, 70deg, label: $theta$)
#let arc-label(c, r, start, stop, label: none, head: "end", scale: 0.5, label-at: auto, anchor: auto, style: "stroke", weight: "normal") = {
  arc-arrow(c, r, start, stop, head: head, scale: scale, style: style, weight: weight)
  if label != none {
    let m = (start + stop) / 2
    let rr = if type(r) == array { r.at(0) } else { r }
    let p = if label-at == auto { _add(c, ((rr + 0.12) * calc.cos(m), (rr + 0.12) * calc.sin(m))) } else { label-at }
    tag(p, label, style: style, anchor: if anchor == auto { _anchor-beyond(calc.cos(m), calc.sin(m)) } else { anchor })
  }
}

// brick: moment | family: actions
// sig: moment(c, r, start, stop, label: none, head: "end", label-at: auto, anchor: auto, style: "stroke", weight: "medium")
// anchors: -
// uses: arc-label
// variants: as arc-label
// alias: moment, couple, moment fléchissant, rotation imposée, torque, bending moment, couple
// ex: moment((0, 0), 0.85, -55deg, 55deg, label: $M$)
#let moment(c, r, start, stop, weight: "medium", ..args) = arc-label(c, r, start, stop, weight: weight, ..args)
