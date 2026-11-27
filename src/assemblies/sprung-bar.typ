// src/assemblies/sprung-bar.typ — sprung-bar.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/ground.typ": ground
#import "../primitives/guide.typ": guide
#import "../primitives/markers.typ": node
#import "../elements/linear.typ": spring
#import "../structures/beam.typ": beam

// brick: sprung-bar | family: assemblies
// sig: sprung-bar(c, ys, support, a: 1.7, l: 2.1, rest: none, label: none, style: "stroke", weight: "heavy", node-style: "accent-4", spring-h: 0.2)
// anchors: -
// uses: beam, spring, ground, guide, node
// variants: rigid bar of half-length l centred on x = c, carried by two springs at c ± a ; ys = (left, right) heights of the bar at the springs (equal = translation, opposite = rotation) ; support = y of the fixed line the springs hang from (above) or stand on (below), hatched on its outer side ; rest = y of a rest line (none) ; label at the centre node (e.g. $G$)
// alias: barre sur ressorts, barre rigide suspendue, solide sur deux ressorts, pompage et tangage, modèle de demi-véhicule, sprung bar, rigid bar on springs, bounce and pitch
// ex: sprung-bar(0, (-0.55, 0.55), 2.5, rest: 0, label: $G$)
#let sprung-bar(c, ys, support, a: 1.7, l: 2.1, rest: none, label: none, style: "stroke", weight: "heavy", node-style: "accent-4", spring-h: 0.2) = {
  let (yl, yr) = ys
  let ym = (yl + yr) / 2
  let p = (yr - yl) / (2 * a)
  ground((c - l - 0.1, support), (c + l + 0.1, support), side: (0, if support > ym { 1 } else { -1 }))
  if rest != none { guide((c - l, rest), (c + l, rest), weight: "normal") }
  spring((c - a, yl), (c - a, support), h: spring-h)
  spring((c + a, yr), (c + a, support), h: spring-h)
  beam((c - l, ym - l * p), (c + l, ym + l * p), e: 0, style: style, weight: weight)
  // label above the centre, on the side the tilted bar leaves free
  node((c, ym), style: node-style, label: label, anchor: if p > 0 { "south-east" } else if p < 0 { "south-west" } else { "south" }, gap: 0.08)
}
