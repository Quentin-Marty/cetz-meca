// src/misc/pedestal.typ — pedestal.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/trace.typ": trace

// brick: pedestal | family: misc
// sig: pedestal(x, y0, y1, base: 1.1, top: 0.8, style: "stroke", weight: "thin", fill: "guide")
// anchors: -
// uses: trace
// variants: trapezoid centred on x, from y0 (base, half-width base) to y1 (top, half-width top)
// alias: socle, support rigide, piédestal, embase trapézoïdale, pedestal, stand, base
// ex: pedestal(0, -2.2, -1.2)
#let pedestal(x, y0, y1, base: 1.1, top: 0.8, style: "stroke", weight: "thin", fill: "guide") = {
  trace((x - base, y0), (x - top, y1), (x + top, y1), (x + base, y0), close: true, style: style, weight: weight, fill: fill)
}
