// src/primitives/shapes.typ — ellipse, band, rectangle.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add, _fill, _len, _mul, _sub

// Points of the ellipse of centre c, semi-axes rx (along `angle`) and ry, from angle start to stop.
#let _ellipse-pts(c, rx, ry, start: 0deg, stop: 360deg, angle: 0deg, n: auto) = {
  let n = if n == auto { calc.max(8, int(calc.ceil(72 * calc.abs((stop - start) / 360deg)))) } else { n }
  let (ca, sa) = (calc.cos(angle), calc.sin(angle))
  range(n + 1).map(k => {
    let a = start + (stop - start) * k / n
    let (u, v) = (rx * calc.cos(a), ry * calc.sin(a))
    (c.at(0) + u * ca - v * sa, c.at(1) + u * sa + v * ca)
  })
}

// brick: ellipse | family: primitives
// sig: ellipse(c, rx, ry, start: 0deg, stop: 360deg, angle: 0deg, style: "stroke", weight: "normal", fill: none, dash: auto)
// anchors: -
// uses: -
// variants: rx = ry → circle ; fill as band ; dash="dashed" → hidden or virtual outline (cut section) ; start/stop → arc of ellipse (half of a face seen obliquely) ; angle = direction of the rx axis (section of an inclined part)
// alias: cercle, ovale, ensemble, domaine, arc d'ellipse, section vue en biais, region, set, elliptic arc, oblique section
// ex: ellipse((0, 0), 2, 1, style: "accent-1", weight: "medium"); ellipse((5, 0), 1, 0.3, start: 0deg, stop: 180deg, dash: "dashed")
#let ellipse(c, rx, ry, start: 0deg, stop: 360deg, angle: 0deg, style: "stroke", weight: "normal", fill: none, dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: circle, line
  let st = pen(theme: th, style, weight, dash: dash)
  let full = calc.abs(stop - start) >= 360deg
  if full and angle == 0deg { circle(c, radius: if rx == ry { rx } else { (rx, ry) }, fill: _fill(fill, th), stroke: st) }
  else { line(.._ellipse-pts(c, rx, ry, start: start, stop: stop, angle: angle), close: full, fill: _fill(fill, th), stroke: st) }
})

// brick: band | family: primitives
// sig: band(a, b, e, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)
// anchors: -
// uses: -
// variants: any direction a→b (half-thickness e) ; fill=none|style|("zone", style)|("solid", style)|"paper" ; radius>0 (axis-aligned)
// alias: bande, rectangle épais, plaque, barre, strip, slab
// ex: band((0, 0), (5, 0), 0.18, fill: "guide")
#let band(a, b, e, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: line, rect
  let s = if weight == none { none } else { pen(theme: th, style, weight, dash: dash) }
  let f = _fill(fill, th)
  if a.at(1) == b.at(1) or a.at(0) == b.at(0) {
    let (p, q) = if a.at(1) == b.at(1) { ((a.at(0), a.at(1) - e), (b.at(0), b.at(1) + e)) } else { ((a.at(0) - e, a.at(1)), (b.at(0) + e, b.at(1))) }
    if radius == 0 { rect(p, q, fill: f, stroke: s) } else { rect(p, q, radius: radius, fill: f, stroke: s) }
  } else {
    let d = _sub(b, a)
    let n = _mul((-d.at(1), d.at(0)), e / _len(d))
    line(_sub(a, n), _sub(b, n), _add(b, n), _add(a, n), close: true, fill: f, stroke: s)
  }
})

// brick: rectangle | family: primitives
// sig: rectangle(p, q, angle: 0deg, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)
// anchors: -
// uses: band
// variants: as band, given by two opposite corners ; angle → turned about its centre (element seen in other axes)
// alias: rectangle, cadre, boîte, carré tourné, rect, box, frame, rotated square
// ex: rectangle((0, 0), (2, 1), weight: "medium", fill: "accent-1"); rectangle((3, 0), (4, 1), angle: 45deg)
#let rectangle(p, q, angle: 0deg, ..args) = {
  let (cx, y) = ((p.at(0) + q.at(0)) / 2, (p.at(1) + q.at(1)) / 2)
  let h = (q.at(0) - p.at(0)) / 2
  let (dx, dy) = (h * calc.cos(angle), h * calc.sin(angle))
  band((cx - dx, y - dy), (cx + dx, y + dy), calc.abs(q.at(1) - p.at(1)) / 2, ..args)
}
