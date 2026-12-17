// gallery/catalogue.typ — every brick and its main variants (visual check).
// Render: just gallery (or typst compile --root . gallery/catalogue.typ gallery/catalogue.png --input theme=bw)
#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 5mm)

#let cases = (
  // primitives
  ("trace", { trace((0, 0), (0.8, 0.6), (1.6, 0), (2.4, 0.6), style: "accent-3", weight: "thick") }),
  ("arrow: end, both, bars, origin", { for (i, h) in ("end", "both", "bars", "origin").enumerate() { arrow((0, -i * 0.3), (2.4, -i * 0.3), head: h) } }),
  ("tag", { tag((0, 0), [text]); tag((1.4, 0), $k$, style: "accent-5", anchor: "west") }),
  ("node, cross", { node((0, 0)); node((0.6, 0), r: 0.15, style: "accent-1", fill: "tint", outline: "medium"); node((1.2, 0), r: 0.12, style: "stroke", fill: false, outline: "normal"); cross((1.8, 0), style: "accent-4") }),
  ("ellipse", { ellipse((1.2, 0), 1.2, 0.5, style: "accent-1", weight: "medium"); ellipse((1.2, 0), 0.4, 0.4, fill: "accent-3"); ellipse((3, 0), 0.3, 0.5, dash: "dashed") }),
  ("ellipse: arc, angle ; rectangle: angle", { ellipse((0.6, 0), 0.6, 0.2, start: 180deg, stop: 360deg); ellipse((0.6, 0), 0.6, 0.2, start: 0deg, stop: 180deg, dash: "dashed"); ellipse((1.8, 0), 0.5, 0.15, angle: 60deg); rectangle((2.6, -0.4), (3.4, 0.4), angle: 30deg) }),
  ("band, rectangle", { band((0, 0), (2.4, 0.8), 0.15, fill: "guide"); rectangle((0, -0.6), (1, -0.1), fill: "accent-1", radius: 0.1) }),
  ("fill: zone (three neighbouring areas)", { for (i, s) in ("accent-1", "accent-3", "accent-5").enumerate() { rectangle((1.2 * i, 0), (1.2 * i + 1.2, 1.2), fill: ("zone", s)); tag((1.2 * i + 0.6, 0.6), $A_#(i + 1)$, on: ("zone", s)) } }),
  ("ground (polyline)", { ground((0, 1), (0, 0), (2.4, 0)) }),
  ("zigzag, spiral", { zigzag((0, 0), (1.4, 0)); spiral((2, 0), r1: 0.4) }),
  ("arc-arrow", { arc-arrow((0.6, 0), 0.5, 0deg, 120deg); arc-arrow((1.8, 0), (0.25, 0.5), -140deg, 140deg, style: "accent-3") }),
  ("guide", { guide((0, 0), (2.4, 0)); guide((0, -0.3), (2.4, -0.3), dash: "dotted"); guide((0, -0.6), (2.4, -0.6), dash: none) }),
  ("callout", { node((0.3, 0), r: 0.05, style: "guide"); callout((0.6, 0), (1.2, 0.6), [node]); callout((2.2, 0.5), (2.2, -0.2), [point], fill: false, outline: "normal") }),
  ("tick", { trace((0, 0), (2.4, 0)); for x in (0.4, 1.2, 2.0) { tick((x, 0), label: [#x]) } }),
  ("curve, bend, smooth", { curve(t => 0.4 * calc.sin(t * 2rad), 0, 2.4); bend((0, -0.8), (2.4, -0.4), (1, -1.2), (1.4, 0)); smooth((0, -1.2), (1, -0.9), (2.4, -1.3), style: "accent-1") }),
  ("bend: head, smooth: close", { bend((0, 0), (1, 0.2), (0.3, 0.5), (0.7, 0.6), head: "end", dash: "dashed"); smooth((1.4, 0), (2, 0.6), (2.5, 0.2), (2.1, -0.5), close: true, fill: "accent-1") }),
  // éléments
  ("spring", { spring((0, 0), 2.4, label: $k$, style: "accent-5"); spring((0, -1.2), (2.4, -0.6), n: 4) }),
  ("damper", { damper((0, 0), 2.4, label: $c$, style: "accent-1"); damper((1.2, -1.4), (1.2, -0.4)) }),
  ("block-element", { block-element((0, 0), 2.4, label: $k_L, k_T$, side: -1, gap: 0.1, block-style: "accent-5", fill: "accent-5"); block-element((0.3, -1.6), (2.1, -0.9), len: 1, h: 0.15) }),
  ("linear-element (base of spring, damper…)", { linear-element((0, 0), 2.4, (at, L, h, s, w) => (path: (at(0.8, 0), at(1.2, h), at(1.6, 0))), label: [body]) }),
  ("spring-damper", { spring-damper((0, 0), 2.4, k: $k$, c: $c$) }),
  ("wheel", { wheel((0.5, 0)); wheel((1.2, 0), r: 0.25) }),
  ("mass: block, cart", { mass((0, 0), label: $m$, fill: "accent-1"); mass((1.4, 0), label: $m$, wheels: 2) }),
  ("point-mass", { point-mass((0.4, 0), label: $m$); point-mass((1.6, 0), r: 0.3, style: "accent-4", label: $M$) }),
  // appuis
  ("fixed-support", { fixed-support((0.3, 0)); fixed-support((2.0, 0), normal: (1, 0)) }),
  ("simple-support, roller-support", { simple-support((0.5, 0)); roller-support((1.8, 0)) }),
  ("hinge, beam-cut", { hinge((0.4, 0)); beam((1, 0), (2.4, 0), cut: true, fill: none); beam-cut((0.4, -0.6), (0.4, -0.2)) }),
  ("torsion-spring", { torsion-spring((1.2, 0.3), label: $k_r$) }),
  // structures
  ("beam", { beam((0, 0), (2.4, 0)); beam((0, -0.6), (2.4, -0.6), e: 0, weight: "thick") }),
  ("supported-beam", { supported-beam((0.2, 0), 2.2); supported-beam((0.2, -1), 2.2, left: "simple", right: "roller", e: 0, weight: "thick") }),
  ("frame", { frame((0.3, 0), 1.6, 1.2, drifts: (0.3,), rest: true) }),
  // actions, cotes
  ("labeled-arrow, force", { force((0, 0), 1.6, label: $F$, style: "accent-2"); labeled-arrow((0, -0.6), 1.6, label: $v$, at: 0.5) }),
  ("distributed-load", { beam((0, 0), (2.4, 0), e: 0, weight: "thick"); distributed-load(range(6).map(k => (0.2 + k * 0.4, 0.05)), (0, 0.6), toward: true, style: "accent-2") }),
  ("radial-load: contour r(a) ; distributed-load: envelope", { let r(a) = 0.55 * (1 + 0.12 * calc.cos(3 * a)); smooth(..range(18).map(k => (0.8 + r(k * 20deg) * calc.cos(k * 20deg), r(k * 20deg) * calc.sin(k * 20deg))), close: true); radial-load((0.8, 0), r, l: 0.3, style: "accent-2"); trace((2.4, -0.6), (2.4, 0.6)); distributed-load(range(-2, 3).map(k => (2.4, k * 0.28)), (p, i) => (-p.at(1), 0), envelope: true, style: "accent-2") }),
  ("stress-element: tension, shear, principal", { stress-element((0.5, 0), 0.8, normal: (1, 0), n: 3, l: 0.35, labels: (x: ($sigma$, $-sigma$)), load-weight: "normal", style: "stroke", load-style: "accent-2"); stress-element((2.4, 0), 0.8, shear: 1, offset: 0.15, load-weight: "normal", load-style: "accent-2", labels: (s: ($tau$, none, none, none))); stress-element((4.2, 0), 0.8, angle: 45deg, normal: (1, -1), l: 0.35, load-weight: "normal", load-style: "accent-2") }),
  ("radial-load: outside, inside", { ellipse((0.6, 0), 0.4, 0.4); radial-load((0.6, 0), 0.4, l: 0.3, style: "accent-2"); ellipse((2.2, 0), 0.6, 0.6); radial-load((2.2, 0), 0.6, l: 0.3, from: "inside", style: "accent-2") }),
  ("moment, arc-label", { moment((0.6, 0), 0.5, -60deg, 60deg, label: $M$, style: "accent-3"); arc-label((1.8, -0.3), 0.6, 20deg, 110deg, label: $phi$, head: "both") }),
  ("dimension: short → outside", { dimension((0, 0), (0.3, 0), $d$); dimension((1, -0.3), (1, 0), $r$, ends: "origin", side: 1); dimension((2, 0), (2.8, 0), $L$, ends: "outside") }),
  ("dimension: both, bars, origin", { for (i, e) in ("both", "bars", "origin").enumerate() { dimension((0, -i * 0.6), (2.4, -i * 0.6), $L$, ends: e) } }),
  ("displacement", { displacement((0.3, 0), 1.4, label: $u(t)$, tick: (0.25, 0.2), style: "accent-3") }),
  ("angle-mark", { trace((0, 0), (2, 0)); trace((0, 0), (1.6, 1)); angle-mark((0, 0), 1, 0deg, 32deg, label: $theta$) }),
  // graphes
  ("axis, axes", { axes((0, 0), 2.4, 1, x: $t$, y: $u$); axis((0, -0.6), 1, label: $underline(x)$) }),
  ("triad: normal, anchors", { triad((0.3, 0), labels: ($e_1$, $e_2$), l: 0.8, normal: (label: $e_3$)); triad((2.2, 0), angles: (30deg, 120deg), l: 0.8, labels: ($e_r$, $e_theta$), anchors: (auto, "east")) }),
  ("triad", { triad((0.6, 0), angles: (210deg, 0deg, 90deg), l: (0.6, 0.9, 0.8), labels: ($e_1$, $e_2$, $e_3$)) }),
  ("plot-frame", { plot-frame((0, 0), 2.4, 1.2, xs: ((0, [0]), (2.4, [10])), ys: ((0.6, [1]),), grid-x: (0.8, 1.6), grid-y: (0.6,)) }),
  ("mode-shape: clamp", { mode-shape((0.6, -0.4), 1.4, s => 0.25 * calc.pow(s / 1.4, 2), vertical: true, clamp: 0.35); mode-shape((1.2, 0.3), 1.2, s => 0.3 * calc.pow(s / 1.2, 2), clamp: 0.35, style: "accent-2") }),
  ("discrete-mode", { cetz.draw.scale(0.27); discrete-mode((0, 0), 9, (1, -0.5), style: "accent-2") }),
  ("mode-shape", { mode-shape((0, 0), 2.4, s => 0.5 * calc.sin(s / 2.4 * 360deg), mirror: true, nodes: (1.2,), style: "accent-10") }),
  // schémas-blocs
  ("flow-box, flow-arrow", { flow-box((0.5, 0), 1, 0.6, [A], style: "accent-1"); flow-arrow((1, 0), (2, 0), label: [op.]); flow-box((2.5, 0), 1, 0.6, [B], style: "accent-3") }),
  // divers
  ("pedestal, housing", { pedestal(0.7, 0, 0.6, base: 0.6, top: 0.4); housing((1.6, 0), (1.6, 0.8), (2.4, 0.8), (2.4, 0)) }),
  ("unbalanced-disc", { unbalanced-disc((1.2, 0), 1.1, 0.7, 50deg) }),
  // assemblages
  ("mass-chain", { mass-chain((2.0,), h: 1.6, wheels: 2, wall-left: 0, floor: -0.3, springs: ($k$,), dampers: ($c$,)) }),
  ("inverted-pendulum", { inverted-pendulum((1.2, 0), 1.6, angle: 15deg, label: $m$) }),
  ("footbridge", { cetz.draw.scale(0.3); footbridge(tuned-mass: true) }),
  ("coupled-pendulums", { cetz.draw.scale(0.45); coupled-pendulums((0.6, 0), 2.8, 3.6, 2.3, angles: (-15deg, 15deg), r: 0.17) }),
  ("sprung-bar", { cetz.draw.scale(0.45); sprung-bar(2.6, (-0.55, 0.55), 2.5, rest: 0, label: $G$) }),
  ("lumped-mast", { cetz.draw.scale(0.45); lumped-mast((2.6, 0), 3.6, (1.0, -0.9), mirror: true, style: "accent-2") }),
  // matrices
  ("matrix-grid, matrix-block", { matrix-grid((0.6, 0.6), 3, cell: 0.9, terms: ((1, -1, 0), (-1, 2, -1), (0, -1, 1)), name: $A$, id: "A"); for e in range(2) { matrix-block((0.6, 0.6), e + 1, e + 1, cell: 0.9, inset: 0.04 + 0.06 * e, radius: 0.08, style: series(e)) } }),
  ("normal-axis", { normal-axis((0, 0), label: $e_3$); normal-axis((1.2, 0), dir: "in", label: $e_z$, anchor: "west") }),
  ("curved-beam", { curved-beam((1.3, 3.1), 2.9, 225deg, 315deg, s-label: $s$, section-label: $Sigma(s)$, point-label: $P(s)$) }),
  ("cylinder: angle, sections, anchors", { cylinder((0, 0), 0.4, 3, r2: 0.6, angle: 0deg, clamped: true, sections: (1.6,), id: "cy"); tag("cy.section-1-plus", $S(z)$, anchor: "north-west", offset: (0.25, -0.2)) }),
  ("supported-beam: labels", { supported-beam((0.3, 0), 2.4, left: "fixed", right: "simple", labels: ($A$, $B$)) }),
  ("cylinder: clamped, r2", { cylinder((0, 0), 0.9, 2.4, clamped: true); cylinder((2.4, 0), 0.5, 2.4, r2: 0.9) }),
  ("beam-load: downward, upward", { beam((0, 0), (2.4, 0)); beam-load((0, 0), 2.4, label: $p$, style: "accent-2"); beam((3.0, 0), (5.4, 0)); beam-load((3.0, 0), 2.4, h: -0.6, label: $q$, style: "accent-2") }),
  ("hatch: 45deg, 135deg, outline", { hatch((0, 0), (1.1, 0.6)); hatch((1.3, 0), (2.4, 0.6), angle: 135deg, outline: true) }),
  ("tube-section, guide: dash-dotted", { guide((-0.2, 0), (2.6, 0), dash: "dash-dotted"); tube-section((0, 0), 2.4, 0.25, 0.5, angle: 135deg, bore-ends: (false, true)); tube-section((0, 0), 2.4, 0.12, 0.25) }),
  ("lattice: oblique, planes", { lattice((0, 0), a1: (0.8, 0), a2: (0.3, 0.7), i: (0, 3), j: (0, 2), planes: true, overhang: 0.3) }),
  ("lattice: square, skip", { lattice((0, 0), a1: (0.6, 0), a2: (0, 0.6), i: (0, 4), j: (0, 2), skip: ((2, 1),), fill: "tint", outline: "normal") }),
  ("fe-element: T6, labels", { fe-element((0, 0), (1.2, 0), (0, 1.2), mid: true, labels: ([3], [1], [2], [6], [4], [5]), fill: "accent-5") }),
  ("fe-element: Q4, no nodes", { fe-element((0, 0), (1.3, 0.1), (1.1, 1), (0.1, 0.9), node-style: none, labels: ([1], [2], [3], [4])) }),
)

#grid(
  columns: 4, column-gutter: 0.8cm, row-gutter: 0.6cm,
  ..cases.map(((name, body)) => box(width: 4cm, {
    align(center, cetz.canvas(length: 1cm, body))
    align(center, text(size: 0.8em, raw(name)))
  })),
)
