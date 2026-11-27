// src/plots/frame.typ — frame of a plot (internal): box with values, or arrow axes with ticks.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../graphs/plot-frame.typ": plot-frame
#import "../graphs/axes.typ": axes
#import "../primitives/tick.typ": tick
#import "../primitives/tag.typ": tag
#import "../primitives/guide.typ": guide
#import "scale.typ": _ticks, _title
#import "coords.typ": _cx, _cy

// Numeric axis: automatic or numeric ticks (→ box frame) ; symbolic or no ticks (→ arrow axes).
#let _numeric(ax) = ax.ticks == auto or type(ax.ticks) in (int, float) or (type(ax.ticks) == array and ax.ticks.any(e => type(e) != array))

#let _inside(r, a) = a >= calc.min(..r) - 1e-9 and a <= calc.max(..r) + 1e-9

// Canvas position of the axis lines (x axis at y = 0 when in range, y axis at the left or at x = 0).
#let _bases(p, kind) = {
  let by = if kind != "box" and p.ya.scale == "lin" and _inside(p.yr, 0) { _cy(p, 0) } else { p.o.at(1) }
  let bx = if kind == "cross" and p.xa.scale == "lin" and _inside(p.xr, 0) { _cx(p, 0) } else { p.o.at(0) }
  (bx, by)
}

#let _draw-frame(p, kind, grid, share) = {
  let (x0, y0) = p.o
  let ((xm, xn), (ym, yn)) = (_ticks(p.xa, p.w), _ticks(p.ya, p.h))
  if share { xm = xm.map(((a, l)) => (a, none)) }
  let (tx, ty) = (if share { none } else { _title(p.xa) }, _title(p.ya))
  let gx(ts) = ts.map(a => _cx(p, a) - x0)
  let gy(ts) = ts.map(a => _cy(p, a) - y0)
  let (grid-x, grid-y) = if grid == none { ((), ()) } else {
    let both = grid == "both"
    let gxs = gx(xm.map(e => e.at(0)) + if both { xn } else { () })
    let gys = gy(ym.map(e => e.at(0)) + if both { yn } else { () })
    (if grid == "y" { () } else { gxs }, if grid == "x" { () } else { gys })
  }
  if kind == "box" {
    plot-frame(p.o, p.w, p.h, xs: xm.map(((a, l)) => (_cx(p, a) - x0, l)), ys: ym.map(((a, l)) => (_cy(p, a) - y0, l)),
      grid-x: grid-x, grid-y: grid-y, marks: 0.1, minor-x: gx(xn), minor-y: gy(yn), gap-x: 0.12, gap-y: 0.12)
    let (cx, cy) = (x0 + p.w / 2, y0 + p.h / 2)
    if tx != none {
      let at = if xm.any(e => e.at(1) != none) { ((cx, 0), "|-", "xs.south") } else { (cx, y0) }
      tag(at, tx, anchor: "north", offset: (0, -0.12))
    }
    if ty != none {
      let at = if ym.any(e => e.at(1) != none) { ("ys.west", "|-", (0, cy)) } else { (x0, cy) }
      tag(at, ty, anchor: "south", angle: 90deg, offset: (-0.12, 0))
    }
  } else {
    let (bx, by) = _bases(p, kind)
    for v in grid-x { guide((x0 + v, y0), (x0 + v, y0 + p.h), dash: "dotted") }
    for v in grid-y { guide((x0, y0 + v), (x0 + p.w, y0 + v), dash: "dotted") }
    axes((bx, by), x0 + p.w - bx + 0.4, y0 + p.h - by + 0.4, down: by - y0, left: bx - x0, x: tx, y: ty, weight: "thin")
    for (a, l) in xm { tick((_cx(p, a), by), dir: "x", label: l, size: 0.85em, gap: 0.12) }
    for (a, l) in ym { let v = _cy(p, a); if calc.abs(v - by) > 1e-6 { tick((bx, v), dir: "y", label: l, size: 0.85em, gap: 0.12) } }
  }
}
