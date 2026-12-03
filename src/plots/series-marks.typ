// src/plots/series-marks.typ — non-line series of a plot: stem-series, span-series, mark-series.
// They carry `draw: (p, s) => …` (s = resolved style, weight, dash) instead of paths.
#import "../themes/mod.typ": *
#import "../primitives/trace.typ": trace
#import "../primitives/markers.typ": node, cross
#import "../primitives/shapes.typ": rectangle
#import "../primitives/common.typ": _one-of
#import "coords.typ": plot-pt, plot-x, plot-y, _seg, _box

#let _in(p, c) = c != none and c.at(0) >= p.o.at(0) - 1e-6 and c.at(0) <= p.o.at(0) + p.w + 1e-6 and c.at(1) >= p.o.at(1) - 1e-6 and c.at(1) <= p.o.at(1) + p.h + 1e-6

// brick: stem-series | family: plots
// sig: stem-series(pts, base: 0, mark: true, r: 0.07, style: auto, weight: "medium", dash: auto, label: none, from: 1)
// anchors: -
// uses: trace, node, plot-pt
// variants: line spectrum (bars from `base` to each value, dot on top if mark) ; amplitude or phase of Fourier coefficients ; clipped to the frame ; dash = a second family of lines (e.g. peaks of another phase)
// alias: raies, spectre de raies, diagramme en bâtons, spectre discret, coefficients de Fourier, harmoniques, stem plot, line spectrum, discrete spectrum
// ex: plot(x: (min: 0, max: 6), y: (min: 0, max: 1), stem-series(range(1, 6).map(n => (n, 1 / n))))
#let stem-series(pts, base: 0, mark: true, r: 0.07, style: auto, weight: "medium", dash: auto, label: none, from: 1) = (
  kind: "stem", style: style, weight: weight, dash: dash, label: label, from: from,
  draw: (p, s) => for (x, y) in pts {
    let (a, b) = (plot-pt(p, x, base), plot-pt(p, x, y))
    let c = if a == none or b == none { none } else { _seg(a, b, _box(p)) }
    if c != none { trace(..c, style: s.style, weight: s.weight, dash: s.dash) }
    if mark and _in(p, b) { node(b, r: r, style: s.style) }
  },
)

// brick: span-series | family: plots
// sig: span-series(spans, thickness: 0.34, style: auto, weight: "thin", dash: auto, label: none, from: 1)
// anchors: -
// uses: rectangle, plot-x, plot-y
// variants: horizontal bars ((x0, x1, y), …) in data coordinates (frequency bands on a log axis, ranges) ; filled with the tint of the style
// alias: bandes, intervalles, bande passante, plages, barres horizontales, bands, ranges, gantt
// ex: plot(x: (min: 1, max: 1000, scale: "log"), y: (min: 0, max: 2), span-series(((2, 200, 1),)))
#let span-series(spans, thickness: 0.34, style: auto, weight: "thin", dash: auto, label: none, from: 1) = (
  kind: "span", style: style, weight: weight, dash: dash, label: label, from: from,
  draw: (p, s) => for (a, b, y) in spans {
    let (u0, u1, v) = (plot-x(p, a), plot-x(p, b), plot-y(p, y))
    let (u0, u1) = (calc.max(u0, p.o.at(0)), calc.min(u1, p.o.at(0) + p.w))
    rectangle((u0, v - thickness / 2), (u1, v + thickness / 2), style: s.style, weight: s.weight, fill: s.style, dash: s.dash)
  },
)

// brick: mark-series | family: plots
// sig: mark-series(pts, mark: "dot", r: 0.09, style: auto, weight: "normal", label: none, from: 1)
// anchors: -
// uses: node, cross, plot-pt
// variants: mark = "dot" (solid) | "ring" (open circle) | "cross" (+) ; points outside the frame are skipped
// alias: points, marqueurs, nuage de points, points de mesure, scatter, markers, points
// ex: plot(x: (min: 0, max: 1), y: (min: 0, max: 1), mark-series(((0.2, 0.3), (0.6, 0.8)), mark: "ring"))
#let mark-series(pts, mark: "dot", r: 0.09, style: auto, weight: "normal", label: none, from: 1) = (
  _check: _one-of(mark, ("dot", "ring", "cross"), "mark-series", "mark"),
  kind: "mark", mark: mark, style: style, weight: weight, dash: auto, label: label, from: from,
  draw: (p, s) => for (x, y) in pts {
    let c = plot-pt(p, x, y)
    if _in(p, c) {
      if mark == "cross" { cross(c, r: r, style: s.style, weight: s.weight) } else if mark == "ring" { node(c, r: r, style: s.style, fill: false, outline: s.weight) } else { node(c, r: r, style: s.style) }
    }
  },
)
