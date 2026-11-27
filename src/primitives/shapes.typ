// src/primitives/shapes.typ — ellipse, band, rectangle.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _add, _fill, _len, _mul, _sub

// brick: ellipse | family: primitives
// sig: ellipse(c, rx, ry, style: "stroke", weight: "normal", fill: none)
// anchors: -
// uses: -
// variants: rx = ry → circle ; fill=none|style
// alias: cercle, ovale, ensemble, domaine, region, set
// ex: ellipse((0, 0), 2, 1, style: "accent-1", weight: "medium")
#let ellipse(c, rx, ry, style: "stroke", weight: "normal", fill: none) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: circle
  circle(c, radius: if rx == ry { rx } else { (rx, ry) }, fill: _fill(fill, th), stroke: pen(theme: th, style, weight))
})

// brick: band | family: primitives
// sig: band(a, b, e, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)
// anchors: -
// uses: -
// variants: any direction a→b (half-thickness e) ; fill=none|style|("solid", style)|"paper" ; radius>0 (axis-aligned)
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
// sig: rectangle(p, q, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)
// anchors: -
// uses: band
// variants: as band, given by two opposite corners
// alias: rectangle, cadre, boîte, rect, box, frame
// ex: rectangle((0, 0), (2, 1), weight: "medium", fill: "accent-1")
#let rectangle(p, q, ..args) = {
  let y = (p.at(1) + q.at(1)) / 2
  band((p.at(0), y), (q.at(0), y), calc.abs(q.at(1) - p.at(1)) / 2, ..args)
}
