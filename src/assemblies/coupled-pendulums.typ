// src/assemblies/coupled-pendulums.typ — coupled-pendulums.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../primitives/ground.typ": ground
#import "../elements/linear.typ": spring
#import "inverted-pendulum.typ": inverted-pendulum

// brick: coupled-pendulums | family: assemblies
// sig: coupled-pendulums(base, d, l, a, angles: (0deg, 0deg), r: 0.2, labels: (none, none), spring-label: none, floor: 1.2, style: "stroke", spring-style: "stroke")
// anchors: -
// uses: inverted-pendulum, spring, ground
// variants: two inverted pendulums of length l, at base and base + (d, 0), coupled by a spring at height a (attached on the tilted rods) ; angles from the vertical (same sign = in phase) ; floor = overhang beyond the hinges (number, or (left, right)), none = no ground
// alias: pendules couplés, tours couplées, deux pendules inversés, oscillateur 2 ddl, modes en phase et en opposition, coupled pendulums, coupled towers, two inverted pendulums
// ex: coupled-pendulums((0, 0), 2.8, 3.6, 2.3, angles: (-15deg, 15deg))
#let coupled-pendulums(base, d, l, a, angles: (0deg, 0deg), r: 0.2, labels: (none, none), spring-label: none, floor: 1.2, style: "stroke", spring-style: "stroke") = {
  let (x, y) = _xy(base, "coupled-pendulums")
  if floor != none {
    let (gl, gr) = if type(floor) == array { floor } else { (floor, floor) }
    ground((x - gl, y - 0.34), (x + d + gr, y - 0.34))
  }
  let ends = ()
  for (i, t) in angles.enumerate() {
    let xi = x + i * d
    inverted-pendulum((xi, y), l, angle: t, r: r, label: labels.at(i), style: style)
    ends.push(xi + a * calc.tan(t))
  }
  spring((ends.at(0), y + a), ends.at(1) - ends.at(0), label: spring-label, style: spring-style)
}
