#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// Damped single-degree-of-freedom oscillator, with its free-body diagram.
#let spring-style = "accent-5"
#let damper-style = "accent-1"
#let load = "accent-2"
#cetz.canvas({
  mass-chain((3,), h: 2, labels: ($m$,), wheels: 2, wall-left: 0, floor: -0.3, floor-x: (0, 4.8),
    springs: ($k$,), dampers: ($c$,), spring-args: (style: spring-style), damper-args: (style: damper-style))
  force((4, 1), 1.3, label: $F(t)$, style: load)
  displacement((3.5, 2.35), 1, label: $u(t)$, at: 0.6, tick: (0.25, 0.2), style: "accent-3")
  let x = 8.2
  mass((x, 0), h: 2, label: $m$)
  force((x + 1, 1), 1.2, label: $F$, style: load)
  force((x, 1.55), -1.3, label: $-k u$, at: 0.5, side: -1, style: spring-style)
  force((x, 0.55), -1.3, label: $-c dot(u)$, at: 0.5, style: damper-style)
})
