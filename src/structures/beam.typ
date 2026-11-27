// src/structures/beam.typ — beam, supported-beam.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/common.typ": _group, _mid, _xy, _one-of
#import "../primitives/shapes.typ": band
#import "../primitives/trace.typ": trace
#import "../supports/fixed-support.typ": fixed-support
#import "../supports/hinge.typ": beam-cut
#import "../supports/simple-support.typ": roller-support, simple-support

// brick: beam | family: structures
// sig: beam(a, b, e: 0.18, cut: false, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none)
// anchors: start, end, center
// uses: band, trace, beam-cut
// variants: e > 0 → band of half-thickness e (any direction) ; e = 0 → single line (use weight "thick"/"heavy") ; cut=true → open at b with a break line (horizontal beam)
// alias: poutre, barre, tige, console, poteau, plancher, colonne, mât, structure, beam, bar, rod, column, slab
// ex: beam((0, 0), (6, 0))
#let beam(a, b, e: 0.18, cut: false, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none) = {
  if cut {
    let ((xa, ya), (xb, yb)) = (a, b)
    trace((xb, yb + e), (xa, ya + e), (xa, ya - e), (xb, yb - e), style: style, weight: weight, fill: fill)
    beam-cut((xb, yb - e - 0.17), (xb, yb + e + 0.17), style: style)
  } else if e == 0 { trace(a, b, style: style, weight: weight, dash: dash) } else { band(a, b, e, style: style, weight: weight, fill: fill, dash: dash) }
  _group(id, (start: a, end: b, center: _mid(a, b)), ())
}

// brick: supported-beam | family: structures
// sig: supported-beam(a, l, left: "fixed", right: "free", e: 0.18, width: 1.7, t: 0.2, spacing: 0.22, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none)
// anchors: start, end, center
// uses: beam, fixed-support, simple-support, roller-support
// variants: left/right = "fixed" | "simple" | "roller" | "free" ; horizontal beam from a, length l ; width, t = size of the fixed support
// alias: console, poutre encastrée, poutre en console, encastrée-libre, bi-appuyée, sur deux appuis, isostatique, cantilever, simply supported beam, clamped beam
// ex: supported-beam((0, 0), 6)
#let supported-beam(a, l, left: "fixed", right: "free", e: 0.18, width: 1.7, t: 0.2, spacing: 0.22, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none) = {
  let (x, y) = _xy(a, "supported-beam")
  for e in (left, right) { let _ = _one-of(e, ("fixed", "simple", "roller", "free"), "supported-beam", "left/right") }
  beam(a, (x + l, y), e: e, style: style, weight: weight, fill: fill, dash: dash, id: id)
  for (end, px, s) in ((left, x, -1), (right, x + l, 1)) {
    if end == "fixed" { fixed-support((px, y), normal: (s, 0), width: width, t: t, spacing: spacing, style: style) }
    else if end == "simple" { simple-support((px, y - e), style: style) }
    else if end == "roller" { roller-support((px, y - e), style: style) }
  }
}
