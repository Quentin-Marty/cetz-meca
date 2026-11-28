// src/primitives/ground.typ — ground.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add, _len, _lerp, _sub, _resolve, _one-of

// brick: ground | family: primitives
// sig: ground(..pts, side: "right", spacing: 0.35, n: auto, t: 0.2, style: "stroke", weight: "medium")
// anchors: -
// uses: -
// variants: one segment or a polyline (hatches spread along its whole length, n = total count) ; side="right"|"left" (of the travel direction) or a vector (dx, dy) ; points may be CeTZ coordinates (anchors, rel:)
// alias: bâti, bati, sol, mur, plafond, hachures, paroi, fixe, hatching, wall, ceiling, frame
// ex: ground((0, 2), (0, 0), (4, 0))
#let ground(..pts, side: "right", spacing: 0.35, n: auto, t: 0.2, style: "stroke", weight: "medium") = _resolve(pts.pos(), p => cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: line
  line(..p, stroke: pen(theme: th, style, weight))
  // hatches spread along the whole polyline (not per segment: short segments of a sampled arc stay clean)
  let segs = range(p.len() - 1).map(i => {
    let (a, b) = (p.at(i), p.at(i + 1))
    let l = _len(_sub(b, a))
    if l == 0 { panic("cetz-meca ground: zero-length segment (two consecutive points coincide).") }
    (a, b, l)
  })
  let total = segs.map(s => s.at(2)).sum()
  let m = if n == auto { calc.max(4, int(calc.round(total / spacing))) } else { n }
  let (i, s0) = (0, 0)
  for j in range(m) {
    let s = (j + 0.7) / m * total
    while i < segs.len() - 1 and s > s0 + segs.at(i).at(2) { s0 += segs.at(i).at(2); i += 1 }
    let (a, b, l) = segs.at(i)
    let d = _sub(b, a)
    let (dx, dy) = if type(side) == array { side } else {
      let _ = _one-of(side, ("right", "left"), "ground", "side")
      let k = if side == "right" { 1 } else { -1 }
      (k * d.at(1) / l, -k * d.at(0) / l)
    }
    let q = _lerp(a, b, calc.min(1, (s - s0) / l))
    line(q, _add(q, (t * (dx - calc.abs(dy)), t * (dy - calc.abs(dx)))), stroke: pen(theme: th, style, "thin"))
  }
}))
