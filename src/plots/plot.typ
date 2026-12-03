// src/plots/plot.typ — plot: graph described in data coordinates (general brick of the family).
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/trace.typ": trace
#import "../primitives/tag.typ": tag
#import "scale.typ": _axis, _range, _sizes, _nice, _bad, _title
#import "coords.typ": plot-pt, _runs, _conv, _box
#import "../primitives/common.typ": _one-of
#import "frame.typ": _draw-frame, _numeric, _bases
#import "legend.typ": _legend

// y range of the line series when the y axis gives no min/max (linear axes only).
#let _auto-y(series, p0, ya) = {
  if "min" in ya and "max" in ya or ya.at("scale", default: "lin") != "lin" { return ya }  // _axis reports a missing range
  let vs = series.filter(s => s.kind == "line").map(s => (s.paths)(p0).join()).join(default: ()).filter(d => d != none).map(d => d.at(1)).filter(v => not _bad(v))
  let (lo, hi) = if vs.len() == 0 { (0, 1) } else { (calc.min(..vs), calc.max(..vs)) }
  if lo == hi { (lo, hi) = (lo - 1, hi + 1) }
  let st = _nice(hi - lo, 4)
  (min: calc.floor(lo / st) * st, max: calc.ceil(hi / st) * st) + ya
}

// brick: plot | family: plots
// sig: plot(..series, x: (min: 0, max: 1), y: (:), size: "full", origin: (0, 0), frame: auto, equal: false, grid: auto, legend: auto, title: none, weight: "medium", step: none, from: 1, name: none, annotate: none, share: false)
// anchors: frame-north, frame-south, frame-east, frame-west, frame-center, frame-north-east, frame-north-west, frame-south-east, frame-south-west, axis-origin (crossing of the axis lines) (+ bounding box anchors of the group `name`)
// uses: trace, tag, reveal
// variants: axis = (min:, max:, scale: "lin"|"log"|"db", ticks: auto|none|step|(v, …)|((v, [label]), …), minor:, label:, unit:, format:, labels:) ; y without min/max = automatic range ; size "full" 11×5 | "half" 5×3.6 | "strip" 11×2.4 | "square" 5×5 | "icon" 3.6×1.6 | (w, h) ; frame auto = box when an axis has numbers, arrow axes otherwise, "cross" = axes through 0 ; equal = orthonormal axes ; grid auto|none|"major"|"both"|"x"|"y" (lines of one axis only) ; legend auto (right)|none|"inline" ; series style auto = theme cycle ; curves clipped to the frame ; annotate: p => {…} with plot-pt(p, x, y) ; share (set by plot-stack) hides the x numbers and title
// alias: graphe, graphique, tracé, courbe, diagramme, coordonnées de données, échelle log, plot, chart, graph, data plot
// ex: plot(x: (min: 0, max: 3, label: $beta$), y: (min: 0.1, max: 100, scale: "log"), fn-series(b => 1 / calc.abs(1 - b * b + 0.05)))
#let plot(..args, x: (min: 0, max: 1), y: (:), size: "full", origin: (0, 0), frame: auto, equal: false, grid: auto, legend: auto, title: none, weight: "medium", step: none, from: 1, name: none, annotate: none, share: false) = {
  let series = args.pos()
  let xa = _axis(x)
  let ya = _axis(_auto-y(series, (xa: xa), if type(y) == array { (min: y.at(0), max: y.at(1)) } else { y }))
  let (xr, yr) = (_range(xa), _range(ya))
  let (w, h) = if type(size) == str { _sizes.at(_one-of(size, _sizes.keys(), "plot", "size")) } else { size }
  let _ = _one-of(frame, (auto, "box", "axes", "cross", none), "plot", "frame")
  let _ = _one-of(grid, (auto, none, "major", "both", "x", "y"), "plot", "grid")
  let _ = _one-of(legend, (auto, none, "right", "inline"), "plot", "legend")
  if equal { h = w * (yr.at(1) - yr.at(0)) / (xr.at(1) - xr.at(0)) }
  let kind = if frame == auto { if _numeric(xa) or _numeric(ya) { "box" } else { "axes" } } else { frame }
  let p = (o: origin, w: w, h: h, xa: xa, ya: ya, xr: xr, yr: yr)
  let (bx, by) = _bases(p, kind)
  p += (base-x: bx, base-y: by)
  let grid = if grid == auto { if kind == "box" { "major" } else { none } } else { grid }
  let (x0, y0) = origin
  let b = _box(p)
  let body = cetz.draw.get-ctx(ctx => {
    let cyc = _theme(ctx).at("cycle", default: themes.screen.cycle)
    let k = 0
    let entries = ()
    if kind != none { _draw-frame(p, kind, grid, share) }
    for s in series {
      let (st, da) = if s.style == auto { k += 1; cyc.at(calc.rem(k - 1, cyc.len())) } else { (s.style, auto) }
      let r = (style: st, weight: if s.weight == auto { weight } else { s.weight }, dash: if s.dash != auto { s.dash } else { da })
      let last = none
      if s.kind == "line" {
        let (fx, fy) = (_conv(xa, xr, x0, w), _conv(ya, yr, y0, h))
        let cv(d) = if d == none { none } else { let (u, v) = (fx(d.at(0)), fy(d.at(1))); if u == none or v == none { none } else { (u, v) } }
        let runs = (s.paths)(p).map(path => _runs(path.map(cv), b, jumps: s.jumps)).join(default: ())
        if runs.len() > 0 { last = runs.first().last() }
        reveal(step, s.from, for run in runs { trace(..run, style: r.style, weight: r.weight, dash: r.dash) })
      } else { reveal(step, s.from, (s.draw)(p, r)) }
      if s.label != none { entries.push((s, r, last)) }
    }
    if legend != none and entries.len() > 0 { _legend(p, entries, if legend == auto { "right" } else { legend }, kind, step) }
    for (n, (u, v)) in (north: (0.5, 1), south: (0.5, 0), east: (1, 0.5), west: (0, 0.5), center: (0.5, 0.5), north-east: (1, 1), north-west: (0, 1), south-east: (1, 0), south-west: (0, 0)) {
      cetz.draw.anchor("frame-" + n, (x0 + u * w, y0 + v * h))
    }
    cetz.draw.anchor("axis-origin", (bx, by))
    // annotations in a group whose top (labels of plot-vline, plot-band…) pushes the title up
    let top = y0 + h + if kind == "box" { 0.15 } else { 0.55 }
    if annotate != none {
      cetz.draw.group(name: "annotations", { cetz.draw.hide(cetz.draw.line((x0, y0), (x0, y0 + h)), bounds: true); annotate(p) })
    }
    if title != none {
      // arrow axes: the y label sits at the height of the title, above the y axis tip → shift a wide title right of it
      let ty = if kind == "box" { none } else { _title(ya) }
      let cx = if ty == none { x0 + w / 2 } else {
        let (wt, wy) = (cetz.util.measure(ctx, title).at(0), cetz.util.measure(ctx, ty).at(0))
        calc.max(x0 + w / 2, bx + wy / 2 + 0.35 + wt / 2)
      }
      if annotate == none { tag((cx, top), title, anchor: "south") } else {
        cetz.draw.get-ctx(ctx => {
          let (_, n) = cetz.coordinate.resolve(ctx, "annotations.north")
          tag((cx, calc.max(top, n.at(1) + 0.1)), title, anchor: "south")
        })
      }
    }
  })
  reveal(step, from, cetz.draw.group(name: name, body))
}
