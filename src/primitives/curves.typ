// src/primitives/curves.typ — curve, bend, smooth.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace
#import "common.typ": _fill, _mark

// brick: curve | family: primitives
// sig: curve(f, t0, t1, origin: (0, 0), sx: 1, sy: 1, n: 160, param: false, style: "accent-3", weight: "medium", dash: auto)
// anchors: -
// uses: trace
// variants: param=false → y = f(t) ; param=true → f(t) = (x, y)
// alias: courbe, fonction, graphe de fonction, tracé, plot, function
// ex: curve(t => calc.sin(t * 1rad), 0, 6.28, sy: 0.5)
#let curve(f, t0, t1, origin: (0, 0), sx: 1, sy: 1, n: 160, param: false, style: "accent-3", weight: "medium", dash: auto) = {
  trace(..range(n + 1).map(k => {
    let t = t0 + (t1 - t0) * k / n
    let (x, y) = if param { f(t) } else { (t, f(t)) }
    (origin.at(0) + sx * x, origin.at(1) + sy * y)
  }), style: style, weight: weight, dash: dash)
}

// brick: bend | family: primitives
// sig: bend(a, b, c1, c2, head: "none", scale: 1, style: "stroke", weight: "medium", dash: auto)
// anchors: -
// uses: -
// variants: cubic Bézier from a to b, control points c1 (near a) and c2 (near b) ; head=end|start|both → curved arrow
// alias: bézier, courbe de Bézier, poteau fléchi, colonne déformée, flèche courbe, transformation, bezier, bent line, curved arrow
// ex: bend((0, 0), (0.5, 2), (0, 0.9), (0.5, 1.1))
#let bend(a, b, c1, c2, head: "none", scale: 1, style: "stroke", weight: "medium", dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: bezier
  bezier(a, b, c1, c2, mark: _mark(head, scale), stroke: pen(theme: th, style, weight, dash: dash))
})

// brick: smooth | family: primitives
// sig: smooth(..pts, close: false, fill: none, style: "stroke", weight: "medium", dash: auto)
// anchors: -
// uses: -
// variants: smooth curve through every point (Hobby spline) ; close=true → closed outline of a domain, fill=none|style|("zone", style)
// alias: spline, courbe lisse, interpolation, domaine quelconque, solide, milieu continu, patate, hobby, smooth curve, blob, body outline
// ex: smooth((0, 0), (0.3, 1), (0.6, 2))
#let smooth(..pts, close: false, fill: none, style: "stroke", weight: "medium", dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: hobby
  hobby(..pts.pos(), close: close, fill: _fill(fill, th), stroke: pen(theme: th, style, weight, dash: dash))
})
