// src/primitives/guide.typ — guide.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

// brick: guide | family: primitives
// sig: guide(..pts, style: "guide", weight: "thin", dash: "dashed")
// anchors: -
// uses: trace
// variants: dash="dashed"|"dotted"|none (solid) ; dash="dash-dotted" → axis of revolution or of symmetry (centre line) ; style="dimension" for extension lines
// alias: rappel, ligne de rappel, ligne de construction, position de repos, axe neutre, axe de révolution, axe de symétrie, trait mixte, extension line, construction line, centre line, axis of revolution
// ex: guide((0, 0), (0, 2))
#let guide(..pts, style: "guide", weight: "thin", dash: "dashed") = trace(..pts, style: style, weight: weight, dash: dash)
