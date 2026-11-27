// src/supports/torsion-spring.typ — torsion-spring.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../primitives/spiral.typ": spiral
#import "../primitives/tag.typ": tag
#import "../primitives/trace.typ": trace
#import "../primitives/ground.typ" as P

// brick: torsion-spring | family: supports
// sig: torsion-spring(c, r: 0.58, turns: 2, drop: 0.32, base: 0.45, label: none, style: "stroke", weight: "medium")
// anchors: -
// uses: spiral, trace, ground, tag
// variants: spiral centred on c, tied to a ground below
// alias: ressort de torsion, ressort spiral, raideur en rotation, k_r, torsion spring, rotational spring
// ex: torsion-spring((0, 0), label: $k_r$)
#let torsion-spring(c, r: 0.58, turns: 2, drop: 0.32, base: 0.45, label: none, style: "stroke", weight: "medium") = {
  let (x, y) = _xy(c, "torsion-spring")
  spiral(c, r0: 0.08, r1: r, turns: turns, style: style, weight: weight)
  trace((x, y - r), (x, y - r - drop), style: style, weight: weight)
  P.ground((x - base, y - r - drop), (x + base, y - r - drop), style: style)
  if label != none { tag((x + r + 0.12, y - r + 0.03), label, anchor: "west", style: style) }
}
