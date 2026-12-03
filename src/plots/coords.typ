// src/plots/coords.typ — data → canvas conversion of a plot (the object `p` given to `annotate`).
#import "../themes/mod.typ": *
#import "scale.typ": _disp, _bad
#import "../primitives/common.typ": _lerp

// p = (o, w, h, xa, ya, xr, yr, base-x, base-y): frame origin and size, axes, display ranges,
// canvas position of the y axis line (base-x) and of the x axis line (base-y).
#let _cx(p, a) = p.o.at(0) + (a - p.xr.at(0)) / (p.xr.at(1) - p.xr.at(0)) * p.w
#let _cy(p, a) = p.o.at(1) + (a - p.yr.at(0)) / (p.yr.at(1) - p.yr.at(0)) * p.h

// brick: plot-x | family: plots
// sig: plot-x(p, v)
// anchors: -
// uses: -
// variants: canvas abscissa of the data value v (none if undefined, e.g. v ≤ 0 on a log axis)
// alias: abscisse, conversion de coordonnées, coordonnée de donnée, data coordinate, x position
// ex: plot(x: (min: 0, max: 3), annotate: p => guide((plot-x(p, 1), 0), (plot-x(p, 1), 1)))
#let plot-x(p, v) = { let a = _disp(p.xa, v); if a == none { none } else { _cx(p, a) } }

// brick: plot-y | family: plots
// sig: plot-y(p, v)
// anchors: -
// uses: -
// variants: canvas ordinate of the data value v (a dB axis takes the magnitude)
// alias: ordonnée, conversion de coordonnées, coordonnée de donnée, data coordinate, y position
// ex: plot(y: (min: 0, max: 2), annotate: p => tag((0, plot-y(p, 1)), [1]))
#let plot-y(p, v) = { let a = _disp(p.ya, v); if a == none { none } else { _cy(p, a) } }

// brick: plot-pt | family: plots
// sig: plot-pt(p, x, y)
// anchors: -
// uses: plot-x, plot-y
// variants: canvas point of the data point (x, y), for any brick inside `annotate` ; none if undefined
// alias: point de donnée, conversion de coordonnées, coordonnées de données, data point, data to canvas
// ex: plot(x: (min: 0, max: 3), y: (min: 0, max: 2), annotate: p => node(plot-pt(p, 1, 1)))
#let plot-pt(p, x, y) = {
  let (u, v) = (plot-x(p, x), plot-y(p, y))
  if u == none or v == none { none } else { (u, v) }
}

// Data → canvas converter of one axis, computed once (hot path of the series): v => coordinate | none.
#let _conv(ax, r, o, len) = {
  let k = len / (r.at(1) - r.at(0))
  let a0 = r.at(0)
  if ax.scale == "log" { v => if _bad(v) or v <= 0 { none } else { o + (calc.log(v) - a0) * k } }
  else if ax.scale == "db" { v => if _bad(v) or v == 0 { none } else { o + (20 * calc.log(calc.abs(v)) - a0) * k } }
  else { v => if _bad(v) { none } else { o + (v - a0) * k } }
}

// Canvas box (x0, y0, x1, y1) of the frame of a plot: the clipping box of series and annotations.
#let _box(p) = (p.o.at(0), p.o.at(1), p.o.at(0) + p.w, p.o.at(1) + p.h)

// Sutherland–Hodgman: closed polygon pts clipped to the box b (fewer than 3 points = nothing inside).
#let _clip-poly(pts, b) = {
  // edges as (axis, bound, keep below): left, right, bottom, top
  for (k, v, below) in ((0, b.at(0), false), (0, b.at(2), true), (1, b.at(1), false), (1, b.at(3), true)) {
    let inside(c) = if below { c.at(k) <= v } else { c.at(k) >= v }
    let out = ()
    for i in range(pts.len()) {
      let (p, q) = (pts.at(i), pts.at(calc.rem(i + 1, pts.len())))
      if inside(p) != inside(q) { out.push(_lerp(p, q, (v - p.at(k)) / (q.at(k) - p.at(k)))) }
      if inside(q) { out.push(q) }
    }
    pts = out
    if pts.len() == 0 { break }
  }
  pts
}

// Liang–Barsky: part of segment pq inside the box b = (x0, y0, x1, y1), or none.
#let _seg(p, q, b) = {
  let (dx, dy) = (q.at(0) - p.at(0), q.at(1) - p.at(1))
  let (t0, t1) = (0.0, 1.0)
  for (pp, qq) in ((-dx, p.at(0) - b.at(0)), (dx, b.at(2) - p.at(0)), (-dy, p.at(1) - b.at(1)), (dy, b.at(3) - p.at(1))) {
    if pp == 0 { if qq < 0 { return none } } else {
      let r = qq / pp
      if pp < 0 { if r > t1 { return none }; t0 = calc.max(t0, r) } else { if r < t0 { return none }; t1 = calc.min(t1, r) }
    }
  }
  ((p.at(0) + t0 * dx, p.at(1) + t0 * dy), (p.at(0) + t1 * dx, p.at(1) + t1 * dy))
}

// Canvas polyline (none = break) → pieces inside box b. jumps: a step from above the box to below
// it (or back) between two samples is a pole, not a line: it breaks the curve.
#let _runs(pts, b, jumps: true) = {
  let (runs, cur) = ((), ())
  for i in range(pts.len() - 1) {
    let (p, q) = (pts.at(i), pts.at(i + 1))
    let inside(c) = c.at(0) >= b.at(0) and c.at(0) <= b.at(2) and c.at(1) >= b.at(1) and c.at(1) <= b.at(3)
    let s = if p == none or q == none { none } else if inside(p) and inside(q) { (p, q) } else if jumps and ((p.at(1) > b.at(3) and q.at(1) < b.at(1)) or (p.at(1) < b.at(1) and q.at(1) > b.at(3))) { none } else { _seg(p, q, b) }
    if s == none { if cur.len() > 1 { runs.push(cur) }; cur = (); continue }
    let (a, c) = s
    if cur.len() > 0 and calc.abs(cur.last().at(0) - a.at(0)) < 1e-9 and calc.abs(cur.last().at(1) - a.at(1)) < 1e-9 { cur.push(c) } else {
      if cur.len() > 1 { runs.push(cur) }
      cur = (a, c)
    }
  }
  if cur.len() > 1 { runs.push(cur) }
  runs
}
