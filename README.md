# cetz-meca

Composable [CeTZ](https://typst.app/universe/package/cetz) bricks for mechanics diagrams: springs,
dampers, masses, supports, beams, loads, stress states, crystal lattices, dimensions, mode shapes, plots and
block diagrams.

Every drawing is built from a small set of primitives, so that a motif exists only once: the wheel of a
cart, the hatching of a fixed support or the head of an arrow are each drawn by a single function. Bricks
carry **no colour and no thickness**: they ask for a neutral *style* (`"stroke"`, `"accent-2"`…) and a
*weight* (`"thin"`, `"thick"`…), and a theme decides what they look like. The same figure therefore prints
correctly on screen, on paper and in strict black and white.

![Catalogue of the bricks](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/catalogue.png)

## Installation

Once published on Typst Universe:

```typ
#import "@preview/cetz:0.5.2"
#import "@preview/cetz-meca:0.1.0": *
```

Before that, from a clone of the repository, install it as a local package (once per machine):

```sh
just install-local   # links ~/.local/share/typst/packages/local/cetz-meca/0.1.0 to the clone
```

and import `@local/cetz-meca:0.1.0` instead.

## Examples

Each example is a complete file in [`gallery/`](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/) (preamble: the two imports above).

### Damped oscillator and free-body diagram

![Damped oscillator and free-body diagram](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/oscillator.png)

```typ
// Damped single-degree-of-freedom oscillator, with its free-body diagram.
#let spring-style = "accent-5"
#let damper-style = "accent-1"
#let load = "accent-2"
#cetz.canvas({
  mass-chain((3,), h: 2, labels: ($m$,), wheels: 2, wall-left: 0, floor: -0.3, floor-x: (0, 4.8),
    springs: ($k$,), dampers: ($c$,), spring-args: (style: spring-style), damper-args: (style: damper-style))
  force((4, 1), 1.3, label: $F(t)$, style: load)
  displacement((3.5, 2.35), 1, label: $u(t)$, at: 0.6, tick: (0.25, 0.2), style: "accent-3")
  let x = 8.2
  mass((x, 0), h: 2, label: $m$)
  force((x + 1, 1), 1.2, label: $F$, style: load)
  force((x, 1.55), -1.3, label: $-k u$, at: 0.5, side: -1, style: spring-style)
  force((x, 0.55), -1.3, label: $-c dot(u)$, at: 0.5, style: damper-style)
})
```

### Cantilever with tip mass, spring support and distributed load

![Cantilever with tip mass, spring support and distributed load](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/cantilever.png)

```typ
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
```

### Mode shapes of a string and of a simply supported beam

![Mode shapes of a string and of a simply supported beam](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/modes.png)

```typ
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
```

### Coupled inverted pendulums

![Coupled inverted pendulums](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/towers.png)

```typ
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
```

### Block diagram

![Block diagram](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/workflow.png)

```typ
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
```

### Continuum mechanics: clamped bar, stress state, crystal lattice

![Continuum mechanics: clamped bar, stress state, crystal lattice](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/continuum.png)

```typ
// Clamped bar with a cross-section, stress state at a point, crystal lattice.
#cetz.canvas({
  cylinder((0, 0), 0.6, 3.2, clamped: true, sections: (1.8,), id: "bar")
  tag("bar.section-1-plus", $S(z)$, anchor: "north-west", offset: (0.25, -0.2))
  triad((-2.2, 0), angles: (210deg, 0deg, 90deg), l: (0.5, 0.7, 0.7), labels: ($e_x$, $e_y$, $e_z$))
  stress-element((4.2, 1.6), 1.2, normal: (1, 0), n: 3, l: 0.5, labels: (x: ($sigma$, $-sigma$)), load-style: "accent-2")
  lattice((6.6, 0.6), a1: (0.6, 0), a2: (0.25, 0.55), i: (0, 3), j: (0, 3), planes: true, overhang: 0.3)
})
```

## Styles and themes

- **Styles**: `stroke` (outlines, axes), `guide` (construction lines, grids), `dimension` (dimensions),
  and eleven neutral accents `accent-1` … `accent-11`; `series(k)` cycles through four of them.
  Styles have no physical meaning: give them one locally, e.g. `#let load = "accent-2"`.
- **Weights**: `thin`, `normal`, `medium`, `thick`, `heavy`, `band`.
- **Built-in themes**: `screen` (default), `print` (darker shades), `bw` (grey levels and dash patterns, white
  fills; `fill: ("zone", style)` marks an area that carries information, shown there as hatching or dots),
  chosen at compile time: `typst compile --input theme=bw doc.typ`.
- **Custom theme**: a dictionary with one entry `(c: colour, dash: pattern)` per style, optionally
  `weights`, `paper` and `flat-tint`. Call `set-theme(my-theme)` first in a canvas; it is stored in the
  CeTZ context, which every primitive reads when it draws (Typst has no mutable global state):

  ```typ
  #let my-theme = themes.screen + (accent-2: (c: rgb("#c2185b"), dash: none))
  #cetz.canvas({ set-theme(my-theme); force((0, 0), 1.5, label: $F$, style: "accent-2") })
  ```

  ![Built-in and custom theme](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/custom-theme.png)
- **Decoration**: a style may add `deco: "zigzag" | "wave" | "coil"` to decorate its lines.
- Outside a canvas, `ink(style)`, `pen(style, weight)` and `tint(style)` give the colour, stroke and
  light fill of a style in the built-in theme (for text colours, for instance).

## Progressive figures

`reveal(step, n, { … })` draws its body from step `n` on; before that the body is hidden but still
counts in the bounding box, so that every step has the same frame. `shown(step, n)` and `only(step, n)`
are the corresponding tests (`step: none` = complete figure).

## Graphs in data coordinates

A graph is described in data coordinates; the `plots` bricks convert to the canvas, choose linear,
logarithmic or dB scales, write the ticks (decimal comma, true minus sign), draw the grid, clip the
curves to the frame (poles break the curve), place the axis titles and the legend. A figure never
converts, ticks or clips by hand (the lint warns on `sx`/`sy` and `calc.log`).

```typ
#cetz.canvas(transfer-plot(
  x: (min: 0, max: 2, ticks: 0.2, label: $beta$, unit: none),
  y: (min: -50, max: 50, ticks: 10, label: $H$),
  fn-series(b => (1 - b * b) / (b * b * (b * b - 3)), domain: (0.001, 2), n: 800),
  annotate: p => plot-vline(p, 1, label: [antirésonance]),
))
```

Axis = `(min:, max:, scale: "lin" | "log" | "db", ticks: auto | none | step | values | ((v, [label]), …), minor:, label:, unit:)`.
Frame chosen automatically: a box when an axis has numbers, arrow axes for a qualitative graph
(`ticks: none` or symbolic ticks). Series without `style:` follow the theme `cycle` (colours; dash
patterns in black and white). `annotate: p => {…}` places any brick with `plot-pt(p, x, y)`.
Measured data: `data-series(csv("data/<id>.csv"))` (the file sits next to the figure).

| type of graph | brick |
|---|---|
| any y = f(x), lin / log / dB | `plot` + `fn-series` |
| time record, time response | `time-plot` (+ `envelope-series`) |
| spectrum, PSD, singular values, FRF | `freq-plot` (`log: true` for a log frequency axis) |
| transfer function in dB | `transfer-plot` |
| line spectrum, Fourier coefficients | `stem-plot` + `stem-series` |
| several records with a common time axis, signal and spectrum side by side | `plot-stack` (`dir: "column"` or `"row"`) |
| measured points (csv) | `data-series`, `mark-series` |
| frequency bands, ranges | `span-series`, `plot-band` |
| tinted area (under a curve, balance of areas) | `plot-area` |
| parametric curve, complex plane | `plot` + `param-series`, `equal: true`, `frame: "cross"` |

![Graphs in data coordinates](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/plots.png)

Gallery: [`gallery/plots.typ`](https://raw.githubusercontent.com/Quentin-Marty/cetz-meca/master/gallery/plots.typ). The engine (`scale`, `coords`, `frame`, `legend`) is
internal: documents only call the bricks above, so it can be replaced without touching them.

## Bricks

Full index with signatures and dependencies: [`docs/BRIQUES.md`](docs/BRIQUES.md). Each brick is preceded
by a normalised comment (signature, anchors, used bricks, variants, French and English aliases, example).

| family | bricks |
|---|---|
| primitives | `arc-arrow`, `arrow`, `callout`, `curve`, `bend`, `smooth`, `ground`, `guide`, `node`, `cross`, `ellipse`, `band`, `rectangle`, `hatch`, `spiral`, `tag`, `tick`, `trace`, `zigzag` |
| elements | `linear-element`, `spring`, `damper`, `spring-damper`, `block-element`, `wheel`, `mass`, `point-mass` |
| supports | `fixed-support`, `hinge`, `beam-cut`, `simple-support`, `roller-support`, `torsion-spring` |
| structures | `beam`, `supported-beam`, `frame`, `curved-beam`, `cylinder`, `tube-section`, `lattice`, `fe-element` |
| actions | `arc-label`, `moment`, `distributed-load`, `beam-load`, `radial-load`, `stress-element`, `labeled-arrow`, `force` |
| dimensions | `angle-mark`, `dimension`, `displacement` |
| graphs | `axis`, `axes`, `triad`, `normal-axis`, `discrete-mode`, `mode-shape`, `plot-frame` |
| plots | `plot`, `time-plot`, `freq-plot`, `transfer-plot`, `stem-plot`, `plot-stack` ; series `fn-series`, `param-series`, `envelope-series`, `data-series`, `stem-series`, `span-series`, `mark-series` ; annotations `plot-point`, `plot-peak`, `plot-vline`, `plot-hline`, `plot-label`, `plot-dim`, `plot-band`, `plot-area` ; `plot-pt`, `plot-x`, `plot-y`, `num`, `db` |
| blocks | `flow-box`, `flow-arrow` |
| matrices | `matrix-grid`, `matrix-block` |
| assemblies | `coupled-pendulums`, `footbridge`, `inverted-pendulum`, `lumped-mast`, `mass-chain`, `sprung-bar` |
| misc | `housing`, `pedestal`, `unbalanced-disc` |

Two-point elements take `(a, b)` where `b` is a point or a horizontal length; many bricks accept
`label:`, `style:`, `weight:` and an `id:` that exposes named anchors (`"m1.right"`).

## Contributing

Making a figure: [`docs/USAGE.md`](docs/USAGE.md). Adding a brick, a variant or an option:
[`docs/BRICK.md`](docs/BRICK.md) (the single procedure). `just check` runs every check, and `uv run pytest`
tests the tools. The non-regression corpus of figures (`just fixtures`) is an optional private repository
cloned into `tests/corpus/`; everything else works without it ([`docs/BRICK.md`](docs/BRICK.md) § 8).

## License

MIT © Quentin Marty
