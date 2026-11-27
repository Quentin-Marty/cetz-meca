// src/primitives/zigzag.typ — zigzag.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _len, _sub
#import "trace.typ": trace

// Points of a zigzag from a to b (teeth between the margins), shared by zigzag and spring.
#let _zigzag-points(a, b, n, h, margin) = {
  let d = _sub(b, a)
  let l = _len(d)
  let pt(s, e) = (a.at(0) + s * d.at(0) - e * d.at(1) / l, a.at(1) + s * d.at(1) + e * d.at(0) / l)
  let pts = (a, pt(margin, 0))
  for i in range(2 * n) {
    pts.push(pt(margin + (i + 0.5) * (1 - 2 * margin) / (2 * n), if calc.even(i) { h } else { -h }))
  }
  pts + (pt(1 - margin, 0), b)
}

// brick: zigzag | family: primitives
// sig: zigzag(a, b, n: 5, h: 0.22, margin: 0.18, style: "stroke", weight: "normal")
// anchors: -
// uses: trace
// variants: any direction ; margin = straight part at each end (fraction of the length)
// alias: dents, zig-zag, sawtooth
// ex: zigzag((0, 0), (0, 1), n: 1, h: 0.1)
#let zigzag(a, b, n: 5, h: 0.22, margin: 0.18, style: "stroke", weight: "normal") = {
  trace(.._zigzag-points(a, b, n, h, margin), style: style, weight: weight)
}
