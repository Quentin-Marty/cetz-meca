// Test fixture of meca fixture-*: two steps, the force appears at step 2.
#import "/lib/meca.typ": *
#import "@preview/cetz:0.5.2"

#let etapes = 2

#let dessin(etape: none) = cetz.canvas({
  ground((0, 0), (3, 0))
  mass((1, 0), l: 1, h: 1, label: $m$)
  reveal(etape, 2, force((2, 0.5), 1, label: $F$))
})
