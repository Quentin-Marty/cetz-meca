// src/assemblies/mass-chain.typ — mass-chain.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../elements/linear.typ": damper, spring
#import "../elements/mass.typ": mass
#import "../primitives/ground.typ": ground
#import "../primitives/trace.typ": trace

// Link spec of a gap: none | content (label) | dictionary (label, len, + arguments of the brick).
#let _spec(s) = if s == none { none } else if type(s) == dictionary { s } else { (label: s) }

// brick: mass-chain | family: assemblies
// sig: mass-chain(xs, l: 1, h: 1, y: 0, labels: (), wheels: 0, r: 0.15, fill: none, mass-args: (:), springs: (), dampers: (), spring-dy: auto, damper-dy: auto, spring-args: (:), damper-args: (:), wall-left: none, wall-right: none, wall: auto, floor: none, rail: false, floor-x: auto)
// anchors: -
// uses: mass, spring, damper, ground, trace
// variants: horizontal chain of masses (left corners at xs) ; springs/dampers: one entry per gap (0 = left wall → mass 1, i = mass i → mass i+1, n = last mass → right wall), each none | label | (label: …, len: …, n: …, style: …) — len = length ending on the right-hand body ; springs and dampers together: spring above, damper below, never overlapping ; damper label under it when the gap between them is too small for it ; floor = y of the ground (rail=true: plain rail line) ; wall = (bottom, top)
// alias: chaîne de masses, oscillateur, oscillateur 1 ddl, 2 ddl, 3 ddl, système masse-ressort, train, wagons, masses-ressorts, mass-spring chain, oscillator, train of masses
// ex: mass-chain((3,), h: 2, wheels: 2, wall-left: 0, floor: -0.3, springs: ($k$,))
#let mass-chain(xs, l: 1, h: 1, y: 0, labels: (), wheels: 0, r: 0.15, fill: none, mass-args: (:),
  springs: (), dampers: (), spring-dy: auto, damper-dy: auto, spring-args: (:), damper-args: (:),
  wall-left: none, wall-right: none, wall: auto, floor: none, rail: false, floor-x: auto) = {
  let n = xs.len()
  let ls = if type(l) == array { l } else { xs.map(_ => l) }
  // bodies: left wall, masses, right wall — right edge / left edge of each
  let right-of(i) = if i == 0 { wall-left } else { xs.at(i - 1) + ls.at(i - 1) }
  let left-of(i) = if i == n { wall-right } else { xs.at(i) }
  let links(specs, dy, kind, args) = for (i, s) in specs.enumerate() {
    let s = _spec(s)
    if s != none {
      let b = left-of(i)
      let a = if "len" in s { b - s.len } else { right-of(i) }
      let yy = y + s.at("dy", default: dy)
      let extra = s.pairs().filter(((k, v)) => k not in ("len", "dy")).to-dict()
      kind((a, yy), (b, yy), ..args, ..extra)
    }
  }
  let both = springs.len() > 0 and dampers.len() > 0
  // both: spring above, damper below, at least 0.27 from the middle each (their half-heights 0.22 + a gap)
  let sdy = if spring-dy != auto { spring-dy } else if both { calc.max(0.8 * h, h / 2 + 0.27) } else { h / 2 }
  let ddy = if damper-dy != auto { damper-dy } else if both { calc.min(0.25 * h, h / 2 - 0.27) } else { h / 2 }
  links(springs, sdy, spring, spring-args)
  // damper label above it if it fits between damper and spring (half-heights 0.22, label ≈ 0.45), else under it
  let below = both and (sdy - 0.22) - (ddy + 0.22) < 0.45
  links(dampers, ddy, damper, if below { (side: -1) + damper-args } else { damper-args })
  for (i, x) in xs.enumerate() {
    mass((x, y), l: ls.at(i), h: h, label: labels.at(i, default: none), wheels: wheels, r: r, fill: fill, ..mass-args)
  }
  // walls and floor
  let (bot, top) = if wall != auto { wall } else if floor != none { (floor, y + h + 0.2) } else { (y - 0.3, y + h + 0.3) }
  let fx = if floor-x != auto { floor-x } else {
    (if wall-left != none { wall-left } else { xs.at(0) - 0.3 }, if wall-right != none { wall-right } else { xs.at(-1) + ls.at(-1) + 0.3 })
  }
  if floor != none and not rail {
    let pts = ((fx.at(0), floor), (fx.at(1), floor))
    if wall-left != none { pts.insert(0, (wall-left, top)) }
    if wall-right != none { pts.push((wall-right, top)) }
    ground(..pts)
  } else {
    if floor != none { trace((fx.at(0), floor), (fx.at(1), floor), weight: "medium") }
    if wall-left != none { ground((wall-left, top), (wall-left, bot)) }
    if wall-right != none { ground((wall-right, bot), (wall-right, top)) }
  }
}
