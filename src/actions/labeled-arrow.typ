// src/actions/labeled-arrow.typ — labeled-arrow, force.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/arrow.typ": arrow
#import "../primitives/common.typ": _end, _len, _lerp, _mul, _sub
#import "../primitives/tag.typ": tag

// Anchor of a label put beyond the tip of an arrow pointing along (dx, dy).
#let _anchor-beyond(dx, dy) = {
  let h = if dx > 0.38 { "west" } else if dx < -0.38 { "east" } else { none }
  let v = if dy > 0.38 { "south" } else if dy < -0.38 { "north" } else { none }
  if h == none { v } else if v == none { h } else { v + "-" + h }
}

// brick: labeled-arrow | family: actions
// sig: labeled-arrow(a, b|l, label: none, at: 1, side: 1, anchor: auto, offset: auto, gap: 0.1, label-at: auto, label-style: auto, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto)
// anchors: -
// uses: arrow, tag
// variants: at=1 → label beyond the tip ; at=0..1 → label beside the shaft (side=1 left of a→b, -1 right) ; at=0 → before the tail ; label-at = explicit label point ; b = point or horizontal length (negative = to the left)
// alias: flèche étiquetée, vecteur nommé, labelled arrow, named vector
// ex: labeled-arrow((0, 0), (1, 0), label: $F$)
#let labeled-arrow(a, b, label: none, at: 1, side: 1, anchor: auto, offset: auto, gap: 0.1, label-at: auto, label-style: auto, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto) = {
  let b = _end(a, b)
  arrow(a, b, head: head, scale: scale, style: style, weight: weight, dash: dash)
  if label != none {
    let d = _sub(b, a)
    let (ux, uy) = _mul(d, 1 / _len(d))
    let (an, off) = if at == 1 { (_anchor-beyond(ux, uy), (gap * ux, gap * uy)) }
      else if at == 0 { (_anchor-beyond(-ux, -uy), (-gap * ux, -gap * uy)) }
      else { (_anchor-beyond(-side * uy, side * ux), (-side * gap * uy, side * gap * ux)) }
    tag(if label-at == auto { _lerp(a, b, at) } else { label-at }, label, style: if label-style == auto { style } else { label-style },
      anchor: if anchor == auto { an } else { anchor }, offset: if offset != auto { offset } else if label-at != auto { (0, 0) } else { off })
  }
}

// brick: force | family: actions
// sig: force(a, b|l, label: none, at: 1, side: 1, anchor: auto, offset: auto, gap: 0.1, style: "stroke", weight: "thick", scale: 1)
// anchors: -
// uses: labeled-arrow
// variants: b = tip point or horizontal length (negative = to the left) ; label beyond the tip by default
// alias: force, effort, action, chargement ponctuel, poids, F(t), P(t), load, point load
// ex: force((4, 1), 1.3, label: $F(t)$, style: "accent-2")
#let force(a, b, weight: "thick", ..args) = labeled-arrow(a, b, weight: weight, ..args)
