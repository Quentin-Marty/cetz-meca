#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// Cantilever beam with a tip mass, an intermediate spring support and a distributed load.
#cetz.canvas({
  supported-beam((0, 0), 6)
  distributed-load(range(9).map(k => (0.3 + k * 0.6, 0.2)), (0, -0.7), toward: true, style: "accent-2")
  tag((3, 1.0), $q$, anchor: "south", style: "accent-2")
  mass((6, -0.5), label: $M$, fill: "accent-1")
  spring((3, -2.2), (3, -0.18), n: 4, label: $k$, style: "accent-5")
  ground((2.2, -2.2), (3.8, -2.2))
  dimension((0, -0.7), (2.7, -0.7), $L slash 2$)
  dimension((3.3, -0.7), (6, -0.7), $L slash 2$)
})
