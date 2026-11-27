#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// The same drawing with the built-in theme and with a custom theme (set-theme in the canvas).
#let my-theme = themes.screen + (
  accent-2: (c: rgb("#c2185b"), dash: none),
  accent-5: (c: rgb("#00838f"), dash: none, deco: none),
  weights: default-weights + (thick: 3pt),
)
#let drawing = {
  spring((0, 0), 2.4, label: $k$, style: "accent-5")
  mass((2.4, -0.5), label: $m$, wheels: 2)
  force((3.4, 0), 1.2, label: $F$, style: "accent-2")
}
#cetz.canvas(drawing)
#h(1cm)
#cetz.canvas({ set-theme(my-theme); drawing })
