// src/assemblies/inverted-pendulum.typ — inverted-pendulum.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../elements/mass.typ": point-mass
#import "../primitives/guide.typ": guide
#import "../primitives/trace.typ": trace
#import "../supports/simple-support.typ": simple-support

// brick: inverted-pendulum | family: assemblies
// sig: inverted-pendulum(base, l, angle: 0deg, r: 0.2, label: none, style: "stroke", weight: "thick", support: true, rest: true)
// anchors: -
// uses: simple-support, guide, trace, point-mass
// variants: angle from the vertical (positive = to the right) ; support=false → no hinge triangle ; rest = dashed vertical rest line
// alias: pendule inversé, tour, tige et masse, mât, clocher simplifié, bâtiment 1 ddl, inverted pendulum, tower, mast
// ex: inverted-pendulum((0, 0), 4.6, angle: 14deg, label: $m$)
#let inverted-pendulum(base, l, angle: 0deg, r: 0.2, label: none, style: "stroke", weight: "thick", support: true, rest: true) = {
  let (x, y) = _xy(base, "inverted-pendulum")
  let top = (x + l * calc.sin(angle), y + l * calc.cos(angle))
  if support { simple-support(base) }
  if rest { guide(base, (x, y + l), weight: "normal") }
  trace(base, top, style: style, weight: weight)
  point-mass(top, r: r, label: label, style: style)
}
