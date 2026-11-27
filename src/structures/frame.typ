// src/structures/frame.typ — frame.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _one-of
#import "@preview/cetz:0.5.2"
#import "../primitives/curves.typ": bend
#import "../primitives/ground.typ": ground
#import "../primitives/guide.typ": guide
#import "../primitives/shapes.typ": rectangle
#import "../primitives/trace.typ": trace

// brick: frame | family: structures
// sig: frame(o, w, h, drifts: (0,), floor: "beam", base: "feet", column-weight: "thick", floor-weight: "thick", rest: false, ground-x: auto, slab-style: "accent-1", style: "stroke")
// anchors: -
// uses: trace, bend, rectangle, ground, guide
// variants: one storey per entry of drifts (lateral displacement of each floor: equal to the one below → straight columns, else bent) ; floor = "beam" (rigid line) | "slab" (slab tinted with slab-style) | none ; base = "feet" (one ground per column) | "ground" (one long ground) | none ; rest = dashed undeformed frame
// alias: portique, cadre, bâtiment, immeuble, étage, plancher, poteaux, shear building, portal frame, storey
// ex: frame((0, 0), 2.4, 2, drifts: (0.55,), floor: "beam", rest: true)
#let frame(o, w, h, drifts: (0,), floor: "beam", base: "feet", column-weight: "thick", floor-weight: "thick", rest: false, ground-x: auto, slab-style: "accent-1", style: "stroke") = {
  let (x, y) = _xy(o, "frame")
  let _ = _one-of(floor, ("beam", "slab", none), "frame", "floor")
  let _ = _one-of(base, ("feet", "ground", none), "frame", "base")
  let n = drifts.len()
  if rest { guide((x, y), (x, y + n * h), (x + w, y + n * h), (x + w, y)) }
  if base == "feet" { for c in (x, x + w) { ground((c - 0.35, y), (c + 0.35, y)) } }
  else if base == "ground" {
    let (g0, g1) = if ground-x == auto { (x - 1, x + w + 0.9) } else { ground-x }
    ground((g0, y), (g1, y))
  }
  let storeys = range(n).map(i => ((y + i * h, y + (i + 1) * h), (if i == 0 { 0 } else { drifts.at(i - 1) }, drifts.at(i))))
  for ((y0, y1), (d0, d1)) in storeys {
    for c in (x, x + w) {
      if d0 == d1 { trace((c + d0, y0), (c + d1, y1), style: style, weight: column-weight) }
      else { bend((c + d0, y0), (c + d1, y1), (c + d0, y0 + 0.5 * h), (c + d1, y1 - 0.5 * h), style: style, weight: column-weight) }
    }
  }
  for ((y0, y1), (d0, d1)) in storeys {
    if floor == "beam" { trace((x + d1, y1), (x + w + d1, y1), style: style, weight: floor-weight) }
    else if floor == "slab" { rectangle((x - 0.15 + d1, y1 - 0.13), (x + w + 0.15 + d1, y1 + 0.13), style: style, fill: slab-style) }
  }
}
