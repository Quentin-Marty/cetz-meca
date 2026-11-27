// src/primitives/common.typ — internal helpers of the bricks (points, checks, anchors, fills, arrow heads).
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"

#let _num(x) = type(x) in (int, float)

#let _add(p, d) = (p.at(0) + d.at(0), p.at(1) + d.at(1))

#let _sub(p, q) = (p.at(0) - q.at(0), p.at(1) - q.at(1))

#let _mul(p, k) = (p.at(0) * k, p.at(1) * k)

#let _len(d) = calc.sqrt(d.at(0) * d.at(0) + d.at(1) * d.at(1))

// ---- checks: a clear message instead of an internal error or a silent wrong drawing ----
// `who` = name of the brick, `arg` = name of the argument.
#let _one-of(v, options, who, arg) = {
  if v not in options { panic("cetz-meca " + who + ": " + arg + " = " + repr(v) + " is not one of " + options.map(repr).join(", ") + ".") }
  v
}

// A point (x, y) of numbers (bricks that compute with their point).
#let _xy(p, who) = {
  if not (type(p) == array and p.len() == 2 and p.all(_num)) {
    panic("cetz-meca " + who + ": expects a point (x, y) of numbers, got " + repr(p) + ".")
  }
  p
}

// Unit vector of d; error if the two points coincide.
#let _unit(d, who) = {
  let l = _len(d)
  if l == 0 { panic("cetz-meca " + who + ": zero length (the two points coincide).") }
  (d.at(0) / l, d.at(1) / l)
}

#let _lerp(p, q, s) = (p.at(0) + s * (q.at(0) - p.at(0)), p.at(1) + s * (q.at(1) - p.at(1)))

#let _mid(p, q) = _lerp(p, q, 0.5)

// End point: `b` is a point, or a length (horizontal, to the right of `a`).
#let _end(a, b) = if _num(b) { let (x, y) = _xy(a, "(start point followed by a length)"); (x + b, y) } else { b }

// Calls fn(points) with every point resolved to (x, y): accepts CeTZ anchors ("m1.right").
#let _resolve(pts, fn) = {
  if pts.all(p => type(p) == array and p.len() == 2 and p.all(_num)) { fn(pts) } else {
    cetz.draw.get-ctx(ctx => {
      let (ctx, ..r) = cetz.coordinate.resolve(ctx, ..pts)
      fn(r.map(p => (p.at(0), p.at(1))))
    })
  }
}

// ---- labels: anchor and offset of a label put on one side of a point ----
// Anchor of a label placed beyond a point in the direction (dx, dy): "west" for (1, 0), "south-west"
// for (1, 1)… (8 directions, threshold 0.38 on the unit components).
#let _anchor-beyond(dx, dy) = {
  let h = if dx > 0.38 { "west" } else if dx < -0.38 { "east" } else { none }
  let v = if dy > 0.38 { "south" } else if dy < -0.38 { "north" } else { none }
  if h == none and v == none { "center" } else if h == none { v } else if v == none { h } else { v + "-" + h }
}

// Offset that moves a label with this anchor away from its point by d ("south-west" → up and right).
#let _away(anchor, d) = ((if "west" in anchor { d } else if "east" in anchor { -d } else { 0 }), (if "south" in anchor { d } else if "north" in anchor { -d } else { 0 }))

// The two ends of a two-point brick: b = point, or horizontal length from a (a may be a CeTZ anchor).
#let _two(a, b) = if not _num(b) { (a, b) } else if type(a) == array and a.len() == 2 and a.all(_num) { (a, (a.at(0) + b, a.at(1))) } else { (a, (rel: (b, 0), to: a)) }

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
  let m = _heads.at(_one-of(head, _heads.keys(), "arrow", "head"))
  if m == none { none } else if scale == 1 { m } else { m + (scale: scale) }
}
