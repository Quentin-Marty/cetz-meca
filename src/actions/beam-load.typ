// src/actions/beam-load.typ — beam-load.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "../primitives/tag.typ": tag
#import "distributed-load.typ": distributed-load

// brick: beam-load | family: actions
// sig: beam-load(a, l, e: 0.18, n: auto, h: 0.7, label: none, gap: 0.1, scale: 0.45, style: "stroke", weight: "normal")
// anchors: -
// uses: distributed-load, tag
// variants: uniform load on the top face of a horizontal beam from a (axis) over length l ; e = half-thickness of the beam (0 = line beam) ; n auto = one arrow every ~0.8 ; h = arrow length ; h < 0 → upward load ending under the beam ; label centred beyond the arrow tails
// alias: charge répartie uniforme, charge linéique, poutre chargée, poids propre, densité linéique p, uniform load, beam load, uniformly distributed load
// ex: beam-load((0, 0), 4, label: $p$, style: "accent-2")
#let beam-load(a, l, e: 0.18, n: auto, h: 0.7, label: none, gap: 0.1, scale: 0.45, style: "stroke", weight: "normal") = {
  let (x, y) = _xy(a, "beam-load")
  let n = if n == auto { calc.max(3, int(calc.round(l / 0.8))) } else { n }
  let s = if h >= 0 { 1 } else { -1 }
  let y0 = y + s * e
  distributed-load(range(n).map(k => (x + (k + 0.5) * l / n, y0)), (0, -h), toward: true, scale: scale, style: style, weight: weight)
  if label != none {
    tag((x + l / 2, y0 + h + s * gap), label, anchor: if s > 0 { "south" } else { "north" }, style: style)
  }
}
