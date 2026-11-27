// src/misc/housing.typ — housing.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/trace.typ": trace

// brick: housing | family: misc
// sig: housing(..pts, style: "stroke", weight: "thick")
// anchors: -
// uses: trace
// variants: open or closed polyline (thick wall, no hatching)
// alias: carter, boîtier, enceinte, cadre rigide, puce, capteur, housing, casing, case
// ex: housing((0, 0), (0, 4.4), (3.6, 4.4), (3.6, 0))
#let housing(..pts, style: "stroke", weight: "thick") = trace(..pts, style: style, weight: weight)
