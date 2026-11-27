// src/primitives/common.typ —  (internal helpers).
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"

#let _num(x) = type(x) in (int, float)

#let _add(p, d) = (p.at(0) + d.at(0), p.at(1) + d.at(1))

#let _sub(p, q) = (p.at(0) - q.at(0), p.at(1) - q.at(1))

#let _mul(p, k) = (p.at(0) * k, p.at(1) * k)

#let _len(d) = calc.sqrt(d.at(0) * d.at(0) + d.at(1) * d.at(1))

#let _lerp(p, q, s) = (p.at(0) + s * (q.at(0) - p.at(0)), p.at(1) + s * (q.at(1) - p.at(1)))

#let _mid(p, q) = _lerp(p, q, 0.5)

// End point: `b` is a point, or a length (horizontal, to the right of `a`).
#let _end(a, b) = if _num(b) { (a.at(0) + b, a.at(1)) } else { b }

// Calls fn(points) with every point resolved to (x, y): accepts CeTZ anchors ("m1.right").
#let _resolve(pts, fn) = {
  if pts.all(p => type(p) == array and p.len() == 2 and p.all(_num)) { fn(pts) } else {
    cetz.draw.get-ctx(ctx => {
      let (ctx, ..r) = cetz.coordinate.resolve(ctx, ..pts)
      fn(r.map(p => (p.at(0), p.at(1))))
    })
  }
}

// Wraps a brick in a named CeTZ group exposing its anchors (only when id != none).
#let _group(id, anchors, body) = {
  import cetz.draw: group, anchor
  if id == none { body } else {
    group(name: id, { body; for (k, v) in anchors { anchor(k, v) } })
  }
}

// Fill of a style: none, a style name (light tint), or ("solid", style).
#let _fill(f, th) = if f == none { none } else if type(f) == array { ink(f.at(1), theme: th) } else if f == "paper" { paper-of(th) } else { tint(f, theme: th) }

// Mark of an arrow head kind.
#let _heads = (
  end: (end: ">"), start: (start: ">"), both: (start: ">", end: ">"),
  bars: (start: "|", end: "|"), origin: (start: "|", end: ">"), "none": none,
)

#let _mark(head, scale) = {
  let m = _heads.at(head)
  if m == none { none } else if scale == 1 { m } else { m + (scale: scale) }
}
