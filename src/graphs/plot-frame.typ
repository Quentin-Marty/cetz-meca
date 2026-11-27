// src/graphs/plot-frame.typ — plot-frame.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../primitives/guide.typ": guide
#import "../primitives/shapes.typ": rectangle
#import "../primitives/tag.typ": tag
#import "../primitives/trace.typ": trace

// brick: plot-frame | family: graphs
// sig: plot-frame(o, w, h, xs: (), ys: (), grid-x: (), grid-y: (), grid-dash: "dotted", size: 0.85em, gap-x: 0.22, gap-y: 0.1, marks: 0, minor-x: (), minor-y: (), style: "stroke", weight: "thin")
// anchors: xs, ys (groups of the written values, to place the axis titles)
// uses: rectangle, guide, tag, trace
// variants: xs, ys = ((position, label), …) values written outside the frame (positions relative to o ; label none = mark only) ; grid-x, grid-y = positions of grid lines (or (position, dash) pairs) ; marks = length of the inward tick marks at xs, ys (minor-x, minor-y: half-length marks) ; low level: data graphs use `plot`
// alias: cadre de graphe, cadre, graphique, diagramme, oscillogramme, plot frame, chart, box plot area
// ex: plot-frame((0, 0), 5, 3, xs: ((0, [0]), (5, [10])), grid-y: (1, 2), marks: 0.1)
#let plot-frame(o, w, h, xs: (), ys: (), grid-x: (), grid-y: (), grid-dash: "dotted", size: 0.85em, gap-x: 0.22, gap-y: 0.1, marks: 0, minor-x: (), minor-y: (), style: "stroke", weight: "thin") = {
  let (x0, y0) = _xy(o, "plot-frame")
  for g in grid-x { let (v, d) = if type(g) == array { g } else { (g, grid-dash) }; guide((x0 + v, y0), (x0 + v, y0 + h), dash: d) }
  for g in grid-y { let (v, d) = if type(g) == array { g } else { (g, grid-dash) }; guide((x0, y0 + v), (x0 + w, y0 + v), dash: d) }
  rectangle(o, (x0 + w, y0 + h), style: style, weight: weight)
  if marks > 0 {
    for (v, l) in xs.map(e => (e.at(0), marks)) + minor-x.map(v => (v, marks / 2)) { trace((x0 + v, y0), (x0 + v, y0 + l), style: style, weight: weight) }
    for (v, l) in ys.map(e => (e.at(0), marks)) + minor-y.map(v => (v, marks / 2)) { trace((x0, y0 + v), (x0 + l, y0 + v), style: style, weight: weight) }
  }
  let xs = xs.filter(e => e.at(1) != none)
  let ys = ys.filter(e => e.at(1) != none)
  if xs.len() > 0 { cetz.draw.group(name: "xs", for (v, t) in xs { tag((x0 + v, y0 - gap-x), t, anchor: "north", size: size) }) }
  if ys.len() > 0 { cetz.draw.group(name: "ys", for (v, t) in ys { tag((x0 - gap-y, y0 + v), t, anchor: "east", size: size) }) }
}
