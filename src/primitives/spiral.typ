// src/primitives/spiral.typ — spiral.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

// brick: spiral | family: primitives
// sig: spiral(c, r0: 0.08, r1: 0.58, turns: 2, start: -90deg, n: 120, style: "stroke", weight: "medium")
// anchors: -
// uses: trace
// variants: r0 < r1 ; turns
// alias: spirale, hélice plane, spiral
// ex: spiral((0, 0), r1: 0.5)
#let spiral(c, r0: 0.08, r1: 0.58, turns: 2, start: -90deg, n: 120, style: "stroke", weight: "medium") = {
  trace(..range(n + 1).map(k => {
    let a = k * turns * 360deg / n + start
    let r = r0 + (r1 - r0) * k / n
    (c.at(0) + r * calc.cos(a), c.at(1) + r * calc.sin(a))
  }), style: style, weight: weight)
}
