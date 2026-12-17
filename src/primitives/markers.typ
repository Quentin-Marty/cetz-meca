// src/primitives/markers.typ — node, cross.
#import "../themes/mod.typ": *
#import "common.typ": _away, _resolve, _fill
#import "tag.typ": tag
#import "@preview/cetz:0.5.2"
#import "trace.typ": trace

// brick: node | family: primitives
// sig: node(c, r: 0.1, style: "accent-4", fill: true, outline: none, dash: auto, label: none, anchor: "south", gap: 0.05, label-style: none)
// anchors: -
// uses: tag
// variants: fill=true (solid, own style)|false|none|"tint" (light, own style)|another style (its tint)|("zone", style)|("solid", style) ; outline=none|weight (contour in the same style) ; label beside the point: anchor = anchor of the label ("south" = above, "west" = right, "north-east" = below left…), at r + gap from the centre, no offset by hand
// alias: point, nœud, noeud, disque, rond, marqueur, point nommé, point étiqueté, dot, marker, circle, labelled point
// ex: node((1, 0), r: 0.1, label: $x_1$)
#let node(c, r: 0.1, style: "accent-4", fill: true, outline: none, dash: auto, label: none, anchor: "south", gap: 0.05, label-style: none) = {
  cetz.draw.get-ctx(ctx => {
    let th = _theme(ctx)
    import cetz.draw: circle
    let f = if fill == true { ink(theme: th, style) } else if fill == false or fill == none { none } else if fill == "tint" { tint(theme: th, style) } else { _fill(fill, th) }
    circle(c, radius: r, fill: f, stroke: if outline == none { none } else { pen(theme: th, style, outline, dash: dash) })
  })
  if label != none { tag(c, label, anchor: anchor, offset: _away(anchor, r + gap), style: label-style) }
}

// brick: cross | family: primitives
// sig: cross(c, r: 0.07, style: "stroke", weight: "normal")
// anchors: -
// uses: trace
// variants: + shaped marker of half-size r
// alias: croix, marqueur, point de mesure, cross, plus marker
// ex: cross((1, 1), style: "accent-4")
#let cross(c, r: 0.07, style: "stroke", weight: "normal") = _resolve((c,), (((x, y),)) => {
  trace((x - r, y), (x + r, y), style: style, weight: weight)
  trace((x, y - r), (x, y + r), style: style, weight: weight)
})
