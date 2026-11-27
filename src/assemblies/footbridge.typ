// src/assemblies/footbridge.typ — footbridge.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../elements/linear.typ": spring
#import "../primitives/shapes.typ": rectangle
#import "../primitives/tag.typ": tag
#import "../primitives/trace.typ": trace
#import "../supports/simple-support.typ": roller-support, simple-support

// brick: footbridge | family: assemblies
// sig: footbridge(l: 8, depth: (0.9, 0.9), tuned-mass: false, label: [tuned mass])
// anchors: -
// uses: trace, rectangle, roller-support, simple-support, spring, tag
// variants: oblique (cavalier) view of a beam on a roller (left) and a hinge (right) ; tuned-mass=true adds a plate hung by three springs under mid-span
// alias: passerelle, pont, tablier, poutre en perspective, amortisseur à masse accordée, footbridge, bridge, deck, tuned mass damper
// ex: footbridge(tuned-mass: true)
#let footbridge(l: 8, depth: (0.9, 0.9), tuned-mass: false, label: [tuned mass]) = {
  let L = l
  let (dx, dy) = depth
  let face(..p) = trace(..p, close: true, fill: "paper")
  // footing in perspective under abscissa x
  let footing(x) = {
    face((x - 0.75, -0.62), (x + 0.15, -0.62), (x + 0.15 + dx + 0.3, -0.62 + dy + 0.3), (x - 0.75 + dx + 0.3, -0.62 + dy + 0.3))
    trace((x - 0.75, -0.7), (x + 0.15, -0.7), (x + 0.15 + dx + 0.3, -0.7 + dy + 0.3), style: "dimension", weight: "medium")
  }
  footing(0.25)
  footing(L - 0.05)
  if tuned-mass {
    face((3.65, -1.35), (4.25, -1.35), (4.25 + dx, -1.35 + dy), (3.65 + dx, -1.35 + dy))
    rectangle((3.65, -1.5), (4.25, -1.35), style: "accent-5", fill: "accent-5")
    trace((4.25, -1.5), (4.25 + dx, -1.5 + dy), (4.25 + dx, -1.35 + dy), style: "accent-5")
    for s in (0.15, 0.5, 0.85) {
      spring((3.95 + s * dx, -1.35 + s * dy), (3.95 + s * dx, 0.05 + s * dy * 0.3), n: 4, h: 0.1, style: "accent-5")
    }
  }
  // roller support on the left, hinge on the right
  roller-support((0.25, 0))
  simple-support((L - 0.25, 0), w: 0.27, h: 0.6, ground: false)
  trace((L + 0.02, -0.6), (L + 0.02 + dx, -0.6 + dy), (L - 0.25 + dx, dy))
  // deck
  face((0, 0.4), (L, 0.4), (L + dx, 0.4 + dy), (dx, 0.4 + dy))
  face((L, 0), (L + dx, dy), (L + dx, 0.4 + dy), (L, 0.4))
  rectangle((0, 0), (L, 0.4), weight: "medium", fill: "guide")
  if tuned-mass { tag((4.5, -1.5), label, anchor: "north-west", style: "accent-5") }
}
