// src/elements/linear.typ — linear-element, spring, damper (two-point elements on the linear-element base).
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/common.typ": _add, _end, _group, _len, _mul, _num, _resolve, _sub, _unit, _anchor-beyond, _two, _mid
#import "../primitives/tag.typ": tag
#import "../primitives/trace.typ": trace
#import "../primitives/zigzag.typ": _zigzag-points

// brick: linear-element | family: elements
// sig: linear-element(a, b|l, body, h: 0.22, label: none, side: 1, gap: 0.08, label-style: auto, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: tag, trace
// variants: body(at, L, h, style, weight) returns (path: points) — one polyline with its leads — or (span: (s0, s1), draw: …) — leads drawn up to s0 and from s1 ; at(s, e) = point at distance s along a→b, offset e on the left
// alias: élément entre deux points, liaison, dipôle, two-point element, link
// ex: linear-element((0, 0), 2, (at, L, h, s, w) => (path: (at(0.5, 0), at(1.5, 0))))
#let linear-element(a, b, body, h: 0.22, label: none, side: 1, gap: 0.08, label-style: auto, style: "stroke", weight: "normal", id: none) = {
  _resolve((a, if _num(b) { (rel: (b, 0), to: a) } else { b }), ((a, b)) => {
    let d = _sub(b, a)
    let L = _len(d)
    let (ux, uy) = _unit(d, "linear-element (spring, damper…)")
    let at(s, e) = (a.at(0) + s * ux - e * uy, a.at(1) + s * uy + e * ux)
    let r = body(at, L, h, style, weight)
    if "path" in r { trace(a, ..r.path, b, style: style, weight: weight) } else {
      trace(a, at(r.span.at(0), 0), style: style, weight: weight)
      r.draw
      trace(at(r.span.at(1), 0), b, style: style, weight: weight)
    }
    if label != none {
      let (nx, ny) = (-uy * side, ux * side)
      let an = _anchor-beyond(nx, ny)
      tag(at(L / 2, side * (h + gap)), label, anchor: an, style: if label-style == auto { style } else { label-style })
    }
    _group(id, (start: a, end: b, center: at(L / 2, 0)), ())
  })
}

// brick: spring | family: elements
// sig: spring(a, b|l, n: auto, h: 0.22, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: linear-element, zigzag
// variants: any direction ; b = point or horizontal length ; side=1|-1 (label left/right of a→b) ; n auto = 5 teeth, fewer below 0.8 (never a black blob)
// alias: ressort, raideur, rigidité, k, spring, stiffness, suspente
// ex: spring((0, 0), 3, label: $k$, style: "accent-5")
#let spring(a, b, n: auto, h: 0.22, ..args) = linear-element(a, b, h: h, ..args, (at, L, h, s, w) => {
  let n = if n == auto { calc.max(1, calc.min(5, int(6.4 * L))) } else { n }  // half-tooth pitch ≥ 0.05
  (path: _zigzag-points(at(0, 0), at(L, 0), n, h, 0.18).slice(1, -1))
})

// brick: damper | family: elements
// sig: damper(a, b|l, h: 0.22, cyl: 0.5, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: linear-element, trace
// variants: any direction ; cyl = cylinder length (shortened to keep a lead of 0.15 at each end)
// alias: amortisseur, amortissement, frein visqueux, vérin, c, damper, dashpot, viscous
// ex: damper((0, 0), 3, label: $c$, style: "accent-1")
#let damper(a, b, h: 0.22, cyl: 0.5, ..args) = linear-element(a, b, h: h, ..args, (at, L, h, s, w) => {
  let c = L / 2
  let k = calc.min(cyl, calc.max(L - 0.3, 0.5 * L)) / 2  // leads of 0.15 at least
  (span: (c - k, c + 0.2 * k), draw: {
    trace(at(c + k, h), at(c - k, h), at(c - k, -h), at(c + k, -h), style: s, weight: w)
    trace(at(c + 0.2 * k, 0.7 * h), at(c + 0.2 * k, -0.7 * h), style: s, weight: "heavy")
  })
})
