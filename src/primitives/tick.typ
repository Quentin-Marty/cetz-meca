// src/primitives/tick.typ — tick.
#import "../themes/mod.typ": *
#import "common.typ": _xy, _one-of
#import "@preview/cetz:0.5.2"
#import "tag.typ": tag
#import "trace.typ": trace

// brick: tick | family: primitives
// sig: tick(p, dir: "x", l: 0.07, label: none, gap: 0.15, size: none, style: "stroke", weight: "thin")
// anchors: -
// uses: trace, tag
// variants: dir="x" (tick across a horizontal axis, label below) | "y" (label on the left) ; l = half-length or (below/left, above/right)
// alias: graduation, repère de graduation, valeur d'axe, tick mark, axis value
// ex: tick((2, 0), label: [5 s])
#let tick(p, dir: "x", l: 0.07, label: none, gap: 0.15, size: none, style: "stroke", weight: "thin") = {
  let (x, y) = _xy(p, "tick")
  let _ = _one-of(dir, ("x", "y"), "tick", "dir")
  let (l0, l1) = if type(l) == array { l } else { (l, l) }
  if dir == "x" {
    trace((x, y - l0), (x, y + l1), style: style, weight: weight)
    if label != none { tag((x, y - gap), label, anchor: "north", size: size) }
  } else {
    trace((x - l0, y), (x + l1, y), style: style, weight: weight)
    if label != none { tag((x - gap, y), label, anchor: "east", size: size) }
  }
}
