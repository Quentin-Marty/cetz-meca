#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// First three modes of a taut string and of a simply supported beam.
#cetz.canvas({
  let l = 3.6
  for i in range(1, 4) {
    let o = (i - 1) * 4.7
    let f(t) = 0.65 * calc.sin(i * t / l * 180deg)
    fixed-support((o, 0), width: 1.6)
    fixed-support((o + l, 0), normal: (1, 0), width: 1.6)
    mode-shape((o, 0), l, f, mirror: true, nodes: range(1, i).map(k => k * l / i), style: series(i))
    simple-support((o, -2.4))
    simple-support((o + l, -2.4))
    mode-shape((o, -2.4), l, f, nodes: range(1, i).map(k => k * l / i), style: series(i))
    tag((o + l / 2, -3.3), [mode #i], anchor: "north")
  }
})
