// src/supports/simple-support.typ — simple-support, roller-support.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../elements/mass.typ": wheel
#import "../primitives/ground.typ": ground
#import "../primitives/trace.typ": trace
#import "../primitives/ground.typ" as P

// brick: simple-support | family: supports
// sig: simple-support(p, w: 0.22, h: 0.34, base: 0.35, t: 0.14, ground: true, style: "stroke", weight: "normal")
// anchors: -
// uses: trace, ground
// variants: ground=true (hatched base) | false (triangle only) ; size w (half-width), h (height)
// alias: appui simple, appui ponctuel, rotule, articulation sur bâti, pin support, simply supported, hinge support
// ex: simple-support((0, 0))
#let simple-support(p, w: 0.22, h: 0.34, base: 0.35, t: 0.14, ground: true, style: "stroke", weight: "normal") = {
  let (x, y) = _xy(p, "simple-support")
  trace((x, y), (x - w, y - h), (x + w, y - h), close: true, style: style, weight: weight)
  if ground { P.ground((x - base, y - h), (x + base, y - h), t: t, style: style) }
}

// brick: roller-support | family: supports
// sig: roller-support(p, w: 0.23, h: 0.38, r: 0.11, ground: false, style: "stroke")
// anchors: -
// uses: simple-support, wheel, ground
// variants: ground=true (hatched line under the rollers)
// alias: appui à rouleaux, appui glissant, chariot d'appui, roller, sliding support
// ex: roller-support((0, 0))
#let roller-support(p, w: 0.23, h: 0.38, r: 0.11, ground: false, style: "stroke") = {
  let (x, y) = _xy(p, "roller-support")
  simple-support(p, w: w, h: h, ground: false, style: style)
  for dx in (-w / 2 - 0.015, w / 2 + 0.015) { wheel((x + dx, y - h - r - 0.01), r: r, style: style) }
  if ground { P.ground((x - w - 0.15, y - h - 2 * r - 0.02), (x + w + 0.15, y - h - 2 * r - 0.02), t: 0.14, style: style) }
}
