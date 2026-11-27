// src/dimensions/angle-mark.typ — angle-mark.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../actions/arcs.typ": arc-label

// brick: angle-mark | family: dimensions
// sig: angle-mark(c, r, start, stop, label: none, head: "none", label-at: auto, anchor: auto, style: "dimension", weight: "thin")
// anchors: -
// uses: arc-label
// variants: head=none|end
// alias: angle, cote angulaire, secteur, theta, angle mark, angular dimension
// ex: angle-mark((0, 0), 2.6, 0deg, 8deg, label: $theta$)
#let angle-mark(c, r, start, stop, head: "none", style: "dimension", weight: "thin", ..args) = arc-label(c, r, start, stop, head: head, style: style, weight: weight, ..args)
