#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// Clamped bar with a cross-section, stress state at a point, crystal lattice.
#cetz.canvas({
  cylinder((0, 0), 0.6, 3.2, clamped: true, sections: (1.8,), id: "bar")
  tag("bar.section-1-plus", $S(z)$, anchor: "north-west", offset: (0.25, -0.2))
  triad((-2.2, 0), angles: (210deg, 0deg, 90deg), l: (0.5, 0.7, 0.7), labels: ($e_x$, $e_y$, $e_z$))
  stress-element((4.2, 1.6), 1.2, normal: (1, 0), n: 3, l: 0.5, labels: (x: ($sigma$, $-sigma$)), load-style: "accent-2")
  lattice((6.6, 0.6), a1: (0.6, 0), a2: (0.25, 0.55), i: (0, 3), j: (0, 3), planes: true, overhang: 0.3)
})
