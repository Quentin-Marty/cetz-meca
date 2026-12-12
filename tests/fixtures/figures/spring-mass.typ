// Test fixture of meca fixture-*: one step.
#import "/lib/meca.typ": *
#import "@preview/cetz:0.5.2"

#let etapes = 1

#let dessin(etape: none) = cetz.canvas({
  ground((0, 1.2), (0, 0), (3, 0))
  spring((0, 0.5), 1.6, label: $k$)
  mass((1.6, 0), l: 1, h: 1, label: $m$)
})
