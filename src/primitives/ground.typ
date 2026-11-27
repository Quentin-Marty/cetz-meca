// src/primitives/ground.typ — ground.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add, _len, _lerp, _sub, _resolve, _one-of

// brick: ground | family: primitives
// sig: ground(..pts, side: "right", spacing: 0.35, n: auto, t: 0.2, style: "stroke", weight: "medium")
// anchors: -
// uses: -
// variants: one segment or a polyline ; side="right"|"left" (of the travel direction) or a vector (dx, dy) ; points may be CeTZ coordinates (anchors, rel:)
// alias: bâti, bati, sol, mur, plafond, hachures, paroi, fixe, hatching, wall, ceiling, frame
// ex: ground((0, 2), (0, 0), (4, 0))
#let ground(..pts, side: "right", spacing: 0.35, n: auto, t: 0.2, style: "stroke", weight: "medium") = _resolve(pts.pos(), p => cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: line
  line(..p, stroke: pen(theme: th, style, weight))
  for i in range(p.len() - 1) {
    let (a, b) = (p.at(i), p.at(i + 1))
    let d = _sub(b, a)
    let l = _len(d)
    if l == 0 { panic("cetz-meca ground: zero-length segment (two consecutive points coincide).") }
    let (dx, dy) = if type(side) == array { side } else {
      let _ = _one-of(side, ("right", "left"), "ground", "side")
      let k = if side == "right" { 1 } else { -1 }
      (k * d.at(1) / l, -k * d.at(0) / l)
    }
    let m = if n == auto { calc.max(4, int(calc.round(l / spacing))) } else { n }
    for j in range(m) {
      let q = _lerp(a, b, (j + 0.7) / m)
      line(q, _add(q, (t * (dx - calc.abs(dy)), t * (dy - calc.abs(dx)))), stroke: pen(theme: th, style, "thin"))
    }
  }
}))
