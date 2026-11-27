#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// Block diagram of a model-updating loop.
#cetz.canvas({
  flow-box((0, 0), 4.4, 1.5, [*model* \ $E, nu, rho$], style: "accent-1", radius: 0.12)
  flow-arrow((2.2, 0), (5.4, 0), label: [modal], below: [analysis])
  flow-box((7.6, 0), 4.4, 1.5, [*numerical modes* \ $f_"num"$], style: "accent-1", radius: 0.12)
  flow-arrow((7.6, -0.75), (7.6, -2.25))
  flow-box((7.6, -3), 4.4, 1.5, [*comparison* \ objective $F$], style: "accent-3", radius: 0.12)
  flow-box((13.2, -3), 4.4, 1.5, [*measurements* \ $f_"exp"$], style: "accent-5", radius: 0.12)
  flow-arrow((11, -3), (9.8, -3))
  flow-arrow((5.4, -3), (0, -3), (0, -0.75), label: [optimisation], gap: 0.1)
})
