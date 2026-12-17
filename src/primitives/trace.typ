// src/primitives/trace.typ — trace.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "common.typ": _fill

// brick: trace | family: primitives
// sig: trace(..pts, style: "stroke", weight: "normal", dash: auto, close: false, fill: none)
// anchors: -
// uses: -
// variants: fill=none|style|("zone", style)|("solid", style)|"paper" ; weight=none → no outline ; theme style field `deco` (zigzag, wave, coil) decorates it
// alias: polyline, polyligne, ligne brisée, tracé, segment, line
// ex: trace((0, 0), (1, 1), (2, 0), style: "accent-3", weight: "thick")
#let trace(..pts, style: "stroke", weight: "normal", dash: auto, close: false, fill: none) = cetz.draw.get-ctx(ctx => {
  let th = _theme(ctx)
  import cetz.draw: line
  let deco = th.at(style, default: th.stroke).at("deco", default: none)
  let l = line(..pts.pos(), close: close, fill: _fill(fill, th), stroke: if weight == none { none } else { pen(theme: th, style, weight, dash: dash) })
  let decos = (zigzag: cetz.decorations.zigzag, wave: cetz.decorations.wave, coil: cetz.decorations.coil)
  if deco == none { l } else { (decos.at(deco))(l, amplitude: 0.08, stroke: if weight == none { none } else { pen(theme: th, style, weight, dash: dash) }) }
})
