// src/primitives/curves.typ — curve, bend, smooth.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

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
// sig: bend(a, b, c1, c2, style: "stroke", weight: "medium", dash: auto)
// anchors: -
// uses: -
// variants: cubic Bézier from a to b, control points c1 (near a) and c2 (near b)
// alias: bézier, courbe de Bézier, poteau fléchi, colonne déformée, bezier, bent line
// ex: bend((0, 0), (0.5, 2), (0, 0.9), (0.5, 1.1))
#let bend(a, b, c1, c2, style: "stroke", weight: "medium", dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: bezier
  bezier(a, b, c1, c2, stroke: pen(theme: th, style, weight, dash: dash))
})

// brick: smooth | family: primitives
// sig: smooth(..pts, style: "stroke", weight: "medium", dash: auto)
// anchors: -
// uses: -
// variants: smooth curve through every point (Hobby spline)
// alias: spline, courbe lisse, interpolation, hobby, smooth curve
// ex: smooth((0, 0), (0.3, 1), (0.6, 2))
#let smooth(..pts, style: "stroke", weight: "medium", dash: auto) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: hobby
  hobby(..pts.pos(), stroke: pen(theme: th, style, weight, dash: dash))
})
