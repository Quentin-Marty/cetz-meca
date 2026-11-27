#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 4mm)
// Two inverted pendulums coupled by a spring, with dimensions and angles.
#cetz.canvas({
  let (H, a) = (4.6, 2.9)
  let t = (14deg, 18deg)
  coupled-pendulums((0, 0), 4.2, H, a, angles: t, labels: ($m$, $m$), spring-label: $k$, floor: (0.9, 1.4), spring-style: "accent-5")
  for (i, x) in (0, 4.2).enumerate() {
    angle-mark((x, 0), 1.9, 90deg, 90deg - t.at(i), label: $theta_#(i + 1)$, style: "accent-3", weight: "normal")
  }
  dimension((-1.1, 0), (-1.1, a), $a$, ends: "bars", scale: 1, anchor: "east", offset: (-0.15, 0))
  dimension((6.6, 0), (6.6, H), $L$, ends: "bars", scale: 1, anchor: "west", offset: (0.15, 0))
})
