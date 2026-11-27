// src/primitives/guide.typ — guide.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

// brick: guide | family: primitives
// sig: guide(..pts, style: "guide", weight: "thin", dash: "dashed")
// anchors: -
// uses: trace
// variants: dash="dashed"|"dotted"|none (solid) ; style="dimension" for extension lines
// alias: rappel, ligne de rappel, ligne de construction, position de repos, axe neutre, extension line, construction line
// ex: guide((0, 0), (0, 2))
#let guide(..pts, style: "guide", weight: "thin", dash: "dashed") = trace(..pts, style: style, weight: weight, dash: dash)
