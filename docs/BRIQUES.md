# cetz-meca bricks (generated index — do not edit)

Search: `just briques <word>`. Import: `#import "@preview/cetz-meca:0.1.0": *`. Styles: stroke, guide, dimension, accent-1…11; weights: thin, normal, medium, thick, heavy, band.
Usual convention (local aliases in a document, never in the library): accent-1 known data · accent-2 applied load · accent-3 unknown/solution · accent-4 node · accent-5 element/spring · accent-6 imposed displacement · accent-7 initial condition · accent-8 mode 1 · accent-9…11 series.

## primitives

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `arc-arrow` | `arc-arrow(c, r, start, stop, head: "end", scale: 0.5, style: "stroke", weight: "normal")` | – | arc-label | 1 (catalogue) |
| `arrow` | `arrow(..pts, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto)` | – | distributed-load, labeled-arrow, stress-element, flow-arrow, dimension, discrete-mode, unbalanced-disc, curved-beam | 1 (catalogue) |
| `band` | `band(a, b, e, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)` | – | rectangle, beam | 1 (catalogue) |
| `bend` | `bend(a, b, c1, c2, head: "none", scale: 1, style: "stroke", weight: "medium", dash: auto)` | – | lumped-mast, frame | 1 (catalogue) |
| `callout` | `callout(p, q, body, r: 0.11, fill: true, outline: none, gap: 0.04, anchor: auto, style: "accent-4")` | node, guide, tag | plot-peak | 1 (catalogue) |
| `cross` | `cross(c, r: 0.07, style: "stroke", weight: "normal")` | trace | mark-series | 1 (catalogue) |
| `curve` | `curve(f, t0, t1, origin: (0, 0), sx: 1, sy: 1, n: 160, param: false, style: "accent-3", weight: "medium", dash: auto)` | trace | mode-shape | 1 (catalogue) |
| `ellipse` | `ellipse(c, rx, ry, start: 0deg, stop: 360deg, angle: 0deg, style: "stroke", weight: "normal", fill: none, dash: auto)` | – | normal-axis, unbalanced-disc, curved-beam, cylinder | 1 (catalogue) |
| `ground` | `ground(..pts, side: "right", spacing: 0.35, n: auto, t: 0.2, style: "stroke", weight: "medium")` | – | coupled-pendulums, lumped-mast, mass-chain, sprung-bar, mode-shape, cylinder, frame, fixed-support, simple-support, roller-support, torsion-spring | 2 (cantilever, catalogue) |
| `guide` | `guide(..pts, style: "guide", weight: "thin", dash: "dashed")` | trace | inverted-pendulum, lumped-mast, sprung-bar, displacement, discrete-mode, mode-shape, plot-frame, matrix-grid, unbalanced-disc, plot-point, plot-vline, plot-hline, callout, frame | 1 (catalogue) |
| `hatch` | `hatch(p, q, angle: 45deg, spacing: 0.2, outline: false, outline-weight: "normal", style: "stroke", weight: "thin")` | trace | tube-section | 1 (catalogue) |
| `node` | `node(c, r: 0.1, style: "accent-4", fill: true, outline: none, dash: auto, label: none, anchor: "south", gap: 0.05, label-style: none)` | tag | lumped-mast, sprung-bar, wheel, point-mass, discrete-mode, mode-shape, normal-axis, unbalanced-disc, plot-point, stem-series, mark-series, callout, curved-beam, fe-element, lattice, hinge | 1 (catalogue) |
| `rectangle` | `rectangle(p, q, angle: 0deg, style: "stroke", weight: "normal", fill: none, radius: 0, dash: auto)` | band | stress-element, footbridge, flow-box, mass, plot-frame, matrix-block, plot-band, span-series, frame | 1 (catalogue) |
| `smooth` | `smooth(..pts, close: false, fill: none, style: "stroke", weight: "medium", dash: auto)` | – | – | 1 (catalogue) |
| `spiral` | `spiral(c, r0: 0.08, r1: 0.58, turns: 2, start: -90deg, n: 120, style: "stroke", weight: "medium")` | trace | torsion-spring | 1 (catalogue) |
| `tag` | `tag(p, body, style: none, anchor: "center", offset: (0, 0), size: none, angle: 0deg, padding: 0, on: none)` | – | arc-label, beam-load, labeled-arrow, stress-element, footbridge, flow-box, flow-arrow, linear-element, mass, point-mass, discrete-mode, normal-axis, plot-frame, matrix-grid, unbalanced-disc, plot-label, plot-band, plot-area, plot-vline, plot-hline, plot, callout, node, tick, supported-beam, curved-beam, tube-section, torsion-spring | 4 (cantilever, catalogue, continuum…) |
| `tick` | `tick(p, dir: "x", l: 0.07, label: none, gap: 0.15, size: none, style: "stroke", weight: "thin")` | trace, tag | – | 1 (catalogue) |
| `trace` | `trace(..pts, style: "stroke", weight: "normal", dash: auto, close: false, fill: none)` | – | distributed-load, footbridge, inverted-pendulum, mass-chain, block-element, linear-element, damper, discrete-mode, normal-axis, plot-frame, housing, pedestal, plot-area, plot, stem-series, curve, guide, hatch, cross, spiral, tick, zigzag, beam, curved-beam, cylinder, fe-element, frame, lattice, tube-section, simple-support, torsion-spring | 1 (catalogue) |
| `zigzag` | `zigzag(a, b, n: 5, h: 0.22, margin: 0.18, style: "stroke", weight: "normal")` | trace | spring, beam-cut | 1 (catalogue) |

## elements

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `block-element` | `block-element(a, b\|l, len: 1.7, h: 0.2, block-style: auto, fill: none, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)` | linear-element, trace | – | 1 (catalogue) |
| `damper` | `damper(a, b\|l, h: 0.22, cyl: 0.5, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)` | linear-element, trace | mass-chain, spring-damper | 1 (catalogue) |
| `linear-element` | `linear-element(a, b\|l, body, h: 0.22, label: none, side: 1, gap: 0.08, label-style: auto, style: "stroke", weight: "normal", id: none)` | tag, trace | block-element, spring, damper | 1 (catalogue) |
| `mass` | `mass(a, l: 1, h: 1, label: none, wheels: 0, r: 0.15, fill: none, style: "stroke", weight: "medium", dash: auto, id: none)` | rectangle, wheel, tag | mass-chain | 4 (cantilever, catalogue, custom-theme…) |
| `point-mass` | `point-mass(c, r: 0.2, label: none, anchor: "west", offset: auto, style: "stroke", label-style: auto)` | node, tag | inverted-pendulum | 1 (catalogue) |
| `spring` | `spring(a, b\|l, n: auto, h: 0.22, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)` | linear-element, zigzag | coupled-pendulums, footbridge, mass-chain, sprung-bar, spring-damper | 3 (cantilever, catalogue, custom-theme) |
| `spring-damper` | `spring-damper(a, b\|l, gap: 1.0, k: none, c: none, spring-args: (:), damper-args: (:), style: "stroke", weight: "normal", id: none)` | spring, damper | – | 1 (catalogue) |
| `wheel` | `wheel(c, r: 0.15, style: "stroke", weight: "normal")` | node | mass, roller-support | 1 (catalogue) |

## supports

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `beam-cut` | `beam-cut(a, b, h: 0.1, style: "stroke", weight: "thin")` | zigzag | beam | 1 (catalogue) |
| `fixed-support` | `fixed-support(p, normal: (-1, 0), width: 1.7, t: 0.2, spacing: 0.22, style: "stroke")` | ground | discrete-mode, supported-beam | 2 (catalogue, modes) |
| `hinge` | `hinge(p, r: 0.07, style: "stroke", outline: "thin")` | node | – | 1 (catalogue) |
| `roller-support` | `roller-support(p, w: 0.23, h: 0.38, r: 0.11, ground: false, style: "stroke")` | simple-support, wheel, ground | footbridge, supported-beam | 1 (catalogue) |
| `simple-support` | `simple-support(p, w: 0.22, h: 0.34, base: 0.35, t: 0.14, ground: true, style: "stroke", weight: "normal")` | trace, ground | footbridge, inverted-pendulum, supported-beam, roller-support | 2 (catalogue, modes) |
| `torsion-spring` | `torsion-spring(c, r: 0.58, turns: 2, drop: 0.32, base: 0.45, label: none, style: "stroke", weight: "medium")` | spiral, trace, ground, tag | – | 1 (catalogue) |

## structures

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `beam` | `beam(a, b, e: 0.18, cut: false, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none)` | band, trace, beam-cut | sprung-bar, supported-beam | 1 (catalogue) |
| `curved-beam` | `curved-beam(c, r, start, stop, e: 0.7, tilt: 0.3, at: 0.5, s-label: none, section-label: none, point-label: none, point-anchor: "north-west", style: "stroke", weight: "normal", id: none)` | trace, ellipse, arrow, node, tag | – | 1 (catalogue) |
| `cylinder` | `cylinder(c, r, h, r2: auto, angle: 90deg, tilt: 0.3, top: "solid", sections: (), clamped: false, style: "stroke", weight: "normal", id: none)` | trace, ellipse, ground | – | 2 (catalogue, continuum) |
| `fe-element` | `fe-element(..pts, mid: false, labels: (), r: 0.07, gap: 0.06, node-style: "accent-4", label-style: none, style: "stroke", weight: "normal", fill: none)` | trace, node | – | 1 (catalogue) |
| `frame` | `frame(o, w, h, drifts: (0,), floor: "beam", base: "feet", column-weight: "thick", floor-weight: "thick", rest: false, ground-x: auto, slab-style: "accent-1", style: "stroke")` | trace, bend, rectangle, ground, guide | – | 1 (catalogue) |
| `lattice` | `lattice(o, a1: (1, 0), a2: (0, 1), i: (0, 3), j: (0, 2), skip: (), r: 0.07, planes: false, overhang: 0.5, style: "accent-4", fill: true, outline: none, plane-style: "stroke", plane-weight: "thick")` | node, trace | – | 2 (catalogue, continuum) |
| `supported-beam` | `supported-beam(a, l, left: "fixed", right: "free", e: 0.18, width: 1.7, t: 0.2, spacing: 0.22, labels: (none, none), label-anchors: ("south-east", "south-west"), gap: 0.08, style: "stroke", weight: "normal", fill: "guide", dash: auto, id: none)` | beam, fixed-support, simple-support, roller-support, tag | – | 2 (cantilever, catalogue) |
| `tube-section` | `tube-section(a, l, ri, re, angle: 45deg, spacing: 0.2, bore-ends: (true, true), label: none, gap: 0.08, style: "stroke", weight: "normal", id: none)` | hatch, trace, tag | – | 1 (catalogue) |

## actions

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `arc-label` | `arc-label(c, r, start, stop, label: none, head: "end", scale: 0.5, label-at: auto, anchor: auto, style: "stroke", weight: "normal")` | arc-arrow, tag | moment, angle-mark, unbalanced-disc | 1 (catalogue) |
| `beam-load` | `beam-load(a, l, e: 0.18, n: auto, h: 0.7, label: none, gap: 0.1, scale: 0.45, style: "stroke", weight: "normal")` | distributed-load, tag | – | 1 (catalogue) |
| `distributed-load` | `distributed-load(pts, vec, toward: false, envelope: false, scale: 0.45, style: "stroke", weight: "normal")` | arrow, trace | beam-load, radial-load | 2 (cantilever, catalogue) |
| `force` | `force(a, b\|l, label: none, at: 1, side: 1, anchor: auto, offset: auto, gap: 0.1, style: "stroke", weight: "thick", scale: 1)` | labeled-arrow | – | 3 (catalogue, custom-theme, oscillator) |
| `labeled-arrow` | `labeled-arrow(a, b\|l, label: none, at: 1, side: 1, anchor: auto, offset: auto, gap: 0.1, label-at: auto, label-style: auto, head: "end", scale: 1, style: "stroke", weight: "normal", dash: auto)` | arrow, tag | force, dimension, displacement, axis | 1 (catalogue) |
| `moment` | `moment(c, r, start, stop, label: none, head: "end", label-at: auto, anchor: auto, style: "stroke", weight: "medium")` | arc-label | – | 1 (catalogue) |
| `radial-load` | `radial-load(c, r, n: 8, l: 0.5, from: "outside", start: 0deg, scale: 0.45, style: "stroke", weight: "normal")` | distributed-load | – | 1 (catalogue) |
| `stress-element` | `stress-element(c, w, h: auto, angle: 0deg, normal: (0, 0), shear: 0, n: 1, l: 0.7, offset: 0.3, labels: (:), gap: 0.1, scale: auto, style: "stroke", load-style: "stroke", weight: "normal", load-weight: "thick")` | rectangle, arrow, tag | – | 2 (catalogue, continuum) |

## dimensions

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `angle-mark` | `angle-mark(c, r, start, stop, label: none, head: "none", label-at: auto, anchor: auto, style: "dimension", weight: "thin")` | arc-label | – | 2 (catalogue, towers) |
| `dimension` | `dimension(a, b, label, ends: "both", side: -1, gap: 0.08, scale: 1, anchor: auto, offset: auto, label-at: auto, style: "dimension", weight: "thin", label-style: none)` | labeled-arrow, arrow | plot-dim | 3 (cantilever, catalogue, towers) |
| `displacement` | `displacement(a, b\|l, label: none, tick: none, at: 1, anchor: auto, offset: auto, style: "stroke", weight: "normal", scale: 1)` | labeled-arrow, guide | – | 2 (catalogue, oscillator) |

## graphs

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `axes` | `axes(o, lx, up, down: 0, left: 0, x: none, y: none, gap: 0.08, style: "stroke", weight: "normal")` | axis | – | 1 (catalogue) |
| `axis` | `axis(a, b\|l, label: none, gap: 0.08, style: "stroke", weight: "normal", scale: 1)` | labeled-arrow | axes, triad | 1 (catalogue) |
| `discrete-mode` | `discrete-mode(o, l, v, h: 1.2, values: (), names: (), walls: true, style: "accent-3", weight: "thick")` | guide, fixed-support, trace, arrow, node, tag | – | 1 (catalogue) |
| `mode-shape` | `mode-shape(o, l, f, vertical: false, rest: "dashed", mirror: false, nodes: (), node-r: 0.1, clamp: none, n: 160, style: "accent-3", weight: "thick")` | curve, guide, node, ground | – | 2 (catalogue, modes) |
| `normal-axis` | `normal-axis(p, dir: "out", r: 0.1, label: none, anchor: "east", gap: 0.06, style: "stroke", weight: "normal")` | ellipse, node, trace, tag | triad | 1 (catalogue) |
| `plot-frame` | `plot-frame(o, w, h, xs: (), ys: (), grid-x: (), grid-y: (), grid-dash: "dotted", size: 0.85em, gap-x: 0.22, gap-y: 0.1, marks: 0, minor-x: (), minor-y: (), style: "stroke", weight: "thin")` | rectangle, guide, tag, trace | – | 1 (catalogue) |
| `triad` | `triad(o, angles: (0deg, 90deg), l: 1, labels: (), anchors: (), normal: none, gap: 0.08, style: "stroke", weight: "normal")` | axis, normal-axis | – | 2 (catalogue, continuum) |

## plots

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `data-series` | `data-series(rows, x: 0, y: 1, header: auto, style: auto, weight: "normal", dash: auto, label: none, from: 1)` | – | – | 1 (plots) |
| `db` | `db(v)` | – | – | 0 |
| `envelope-series` | `envelope-series(env, domain: auto, n: 200, style: auto, weight: "normal", dash: "dashed", label: none, from: 1)` | – | – | 1 (plots) |
| `fn-series` | `fn-series(f, domain: auto, breaks: (), n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1)` | – | – | 1 (plots) |
| `freq-plot` | `freq-plot(..series, log: false, x: (min:, max:), y: …, …plot options)` | plot | transfer-plot | 1 (plots) |
| `mark-series` | `mark-series(pts, mark: "dot", r: 0.09, style: auto, weight: "normal", label: none, from: 1)` | node, cross, plot-pt | – | 1 (plots) |
| `num` | `num(v, digits: 4)` | – | – | 1 (plots) |
| `param-series` | `param-series(f, t0, t1, n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1)` | – | – | 1 (plots) |
| `plot` | `plot(..series, x: (min: 0, max: 1), y: (:), size: "full", origin: (0, 0), frame: auto, equal: false, grid: auto, legend: auto, title: none, weight: "medium", step: none, from: 1, name: none, annotate: none, share: false)` | trace, tag, reveal | time-plot, freq-plot, stem-plot, plot-stack | 1 (plots) |
| `plot-area` | `plot-area(p, pts, style: "accent-5", weight: none, fill: auto, label: none, at: auto, anchor: "center")` | trace, tag, plot-pt | – | 1 (plots) |
| `plot-band` | `plot-band(p, x1, x2, label: none, style: "accent-5", weight: "normal", dash: auto, fill: none)` | rectangle, tag, plot-x | – | 1 (plots) |
| `plot-dim` | `plot-dim(p, x1, x2, y, label, scale: 0.6, ..dimension options)` | dimension, plot-pt | – | 1 (plots) |
| `plot-hline` | `plot-hline(p, y, label: none, x0: none, x1: none, side: "east", style: "guide", weight: "thin", dash: "dashed")` | guide, tag, plot-x, plot-y | – | 1 (plots) |
| `plot-label` | `plot-label(p, x, y, body, anchor: "center", offset: (0, 0), style: none, size: none)` | tag, plot-pt | – | 1 (plots) |
| `plot-peak` | `plot-peak(p, x, y, label, at: (0.6, 0.5), r: 0.14, style: "accent-4")` | callout, plot-pt | – | 1 (plots) |
| `plot-point` | `plot-point(p, x, y, label: none, anchor: "south-west", drop: none, r: 0.09, style: "accent-4", fill: true)` | node, guide, plot-pt | – | 1 (plots) |
| `plot-pt` | `plot-pt(p, x, y)` | plot-x, plot-y | plot-label, plot-dim, plot-area, plot-point, plot-peak, stem-series, mark-series | 0 |
| `plot-stack` | `plot-stack(..items, dir: "column", base: plot, size: "full", gap: auto, share-x: true, step: none, origin: (0, 0))` | plot | – | 1 (plots) |
| `plot-vline` | `plot-vline(p, x, label: none, y0: none, y1: none, style: "guide", weight: "thin", dash: "dashed")` | guide, tag, plot-x, plot-y | – | 1 (plots) |
| `plot-x` | `plot-x(p, v)` | – | plot-band, plot-vline, plot-hline, plot-pt, span-series | 0 |
| `plot-y` | `plot-y(p, v)` | – | plot-vline, plot-hline, plot-pt, span-series | 0 |
| `span-series` | `span-series(spans, thickness: 0.34, style: auto, weight: "thin", dash: auto, label: none, from: 1)` | rectangle, plot-x, plot-y | – | 1 (plots) |
| `stem-plot` | `stem-plot(..series, x: (min:, max:), y: …, …plot options)` | plot | – | 1 (plots) |
| `stem-series` | `stem-series(pts, base: 0, mark: true, r: 0.07, style: auto, weight: "medium", dash: auto, label: none, from: 1)` | trace, node, plot-pt | – | 1 (plots) |
| `time-plot` | `time-plot(..series, x: (min:, max:), y: …, …plot options)` | plot | – | 1 (plots) |
| `transfer-plot` | `transfer-plot(..series, log: false, x: (min:, max:), y: (min: dB, max: dB), …plot options)` | freq-plot | – | 1 (plots) |

## blocks

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `flow-arrow` | `flow-arrow(..pts, label: none, below: none, gap: 0.08, style: "stroke", weight: "normal")` | arrow, tag | – | 2 (catalogue, workflow) |
| `flow-box` | `flow-box(c, w, h, body, style: "stroke", weight: "medium", radius: 0.1, fill: auto)` | rectangle, tag | – | 2 (catalogue, workflow) |

## matrices

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `matrix-block` | `matrix-block(o, i, j, size: 2, cell: 1, base: 1, inset: 0.07, radius: 0.12, style: "stroke", weight: "medium", fill: none)` | rectangle | – | 1 (catalogue) |
| `matrix-grid` | `matrix-grid(o, n, m: auto, cell: 1, terms: none, name: none, indices: false, base: 1, zero-style: "guide", style: "guide", weight: "thin", id: none)` | guide, tag | – | 1 (catalogue) |

## assemblies

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `coupled-pendulums` | `coupled-pendulums(base, d, l, a, angles: (0deg, 0deg), r: 0.2, labels: (none, none), spring-label: none, floor: 1.2, style: "stroke", spring-style: "stroke")` | inverted-pendulum, spring, ground | – | 2 (catalogue, towers) |
| `footbridge` | `footbridge(l: 8, depth: (0.9, 0.9), tuned-mass: false, label: [tuned mass], tuned-style: "accent-5", shade-style: "dimension")` | trace, rectangle, roller-support, simple-support, spring, tag | – | 1 (catalogue) |
| `inverted-pendulum` | `inverted-pendulum(base, l, angle: 0deg, r: 0.2, label: none, style: "stroke", weight: "thick", support: true, rest: true)` | simple-support, guide, trace, point-mass | coupled-pendulums | 1 (catalogue) |
| `lumped-mast` | `lumped-mast(base, h, disp, r: 0.2, mirror: false, floor: 0.8, style: "stroke", weight: "medium")` | ground, guide, bend, node | – | 1 (catalogue) |
| `mass-chain` | `mass-chain(xs, l: 1, h: 1, y: 0, labels: (), wheels: 0, r: 0.15, fill: none, mass-args: (:), springs: (), dampers: (), spring-dy: auto, damper-dy: auto, spring-args: (:), damper-args: (:), wall-left: none, wall-right: none, wall: auto, floor: none, rail: false, floor-x: auto)` | mass, spring, damper, ground, trace | – | 2 (catalogue, oscillator) |
| `sprung-bar` | `sprung-bar(c, ys, support, a: 1.7, l: 2.1, rest: none, label: none, style: "stroke", weight: "heavy", node-style: "accent-4", spring-h: 0.2)` | beam, spring, ground, guide, node | – | 1 (catalogue) |

## misc

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `housing` | `housing(..pts, style: "stroke", weight: "thick")` | trace | – | 1 (catalogue) |
| `pedestal` | `pedestal(x, y0, y1, base: 1.1, top: 0.8, style: "stroke", weight: "thin", fill: "guide")` | trace | – | 1 (catalogue) |
| `unbalanced-disc` | `unbalanced-disc(c, R, r, angle, hole: 0.24, fill: "accent-1", hole-style: "accent-4", label: $r$, angle-label: $theta$)` | ellipse, node, guide, arrow, arc-label, tag | – | 1 (catalogue) |

## themes

| brick | signature | uses | used by | documents |
|---|---|---|---|---|
| `ink` | `ink(style, theme: theme)` | – | tint | 0 |
| `only` | `only(step, k)` | – | – | 0 |
| `paper-of` | `paper-of(theme)` | – | – | 0 |
| `pen` | `pen(style, weight, dash: auto, theme: theme)` | – | – | 0 |
| `reveal` | `reveal(step, from, body)` | shown | plot | 0 |
| `series` | `series(k)` | – | – | 2 (catalogue, modes) |
| `set-theme` | `set-theme(t)` | – | – | 1 (custom-theme) |
| `shown` | `shown(step, from)` | – | reveal | 0 |
| `tint` | `tint(style, zone: false, theme: theme)` | ink | – | 0 |
