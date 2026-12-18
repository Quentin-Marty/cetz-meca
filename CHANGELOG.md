# Changelog

## 0.1.0 — unreleased

First version, extracted from a set of mechanical-engineering course notes.

- 104 bricks in 12 families: primitives, elements, supports, structures, actions, dimensions,
  graphs, plots, blocks, matrices, misc, assemblies (index: `docs/BRICKS.md`, search: `just bricks`).
- Continuum mechanics: `curved-beam`, `cylinder` (any axis direction, cross-sections, anchors),
  `tube-section`, `hatch`, `beam-load`, `radial-load` (circle or any polar contour), `stress-element`,
  `triad` (optional out-of-plane vector), `normal-axis`.
- Options: `ellipse(start:, stop:, angle:)`, `rectangle(angle:)`, `bend(head:)`, `smooth(close:, fill:)`,
  `supported-beam(labels:)`, `distributed-load(envelope:)`, `fn-series(breaks:)`; short dimensions
  switch to outside arrows; `ground` spreads its hatches along the whole polyline.
- Clear error messages for wrong inputs.
- English throughout: a figure of a document is `#let steps = N` and `#let drawing(step: none)`;
  `tools/migrate_figures.py` converts figures written with the former French names (labels untouched).
  Tools: `just bricks`, `just brick-new`, `meca fixture-check --threshold`.
- Neutral styles (`stroke`, `guide`, `dimension`, `accent-1` … `accent-11`) and weights; built-in
  themes `screen`, `print`, `bw` selected with `--input theme=…`; custom themes with `set-theme`; any other theme name is an error
  (no French aliases).
- Fills: `fill: style` is decorative (white in `bw`, no grey to halftone), `fill: ("zone", style)` marks an area that
  carries information (same tint on `screen` and `print`, hatching or dots in `bw`; `tint(style, zone: true)` outside
  a canvas, theme key `zone`); an unknown kind of fill is an error. `plot-area(fill:)`; `tag(on:)` clears the
  pattern behind a label.
- `bw`: no label lighter than `luma(110)` (accents 5 and 9 darker, accent 10 black; theme key `text` for the labels
  in `guide`, whose lines stay light). `series(k)` is all black (theme key `series`), with
  solid and dashed `matrix-block` frames in turn (style key `frame`).
- Optional line decoration per style (`deco: "zigzag" | "wave" | "coil"`).
- Step helpers for progressive figures: `reveal`, `shown`, `only`.
- Family `plots`: graphs in data coordinates (`plot`, `time-plot`, `freq-plot`, `transfer-plot`,
  `stem-plot`, `plot-stack`), lin / log / dB axes, automatic ticks with a decimal comma, clipping,
  legend, series (`fn-`, `param-`, `envelope-`, `data-`, `stem-`, `span-`, `mark-series`) and
  annotations in data coordinates; theme key `cycle` for the default series styles.
- `plot-frame`: inward tick marks and minor marks; `ground` accepts CeTZ coordinates.
