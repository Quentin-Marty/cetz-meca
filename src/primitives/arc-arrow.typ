// src/primitives/arc-arrow.typ — arc-arrow.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _mark

// brick: arc-arrow | family: primitives
// sig: arc-arrow(c, r, start, stop, head: "end", scale: 0.5, style: "stroke", weight: "normal")
// anchors: -
// uses: -
// variants: head=end|start|both|none ; r = (rx, ry) → elliptic arc
// alias: arc, arc fléché, rotation, angle, curved arrow
// ex: arc-arrow((0, 0), 0.5, 0deg, 90deg)
#let arc-arrow(c, r, start, stop, head: "end", scale: 0.5, style: "stroke", weight: "normal") = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: arc
  arc(c, start: start, stop: stop, radius: r, anchor: "origin", mark: _mark(head, scale), stroke: pen(theme: th, style, weight))
})
