# Changelog

## 0.1.0 — unreleased

First version, extracted from a set of mechanical-engineering course notes.

- 54 bricks in 10 families: primitives, elements, supports, structures, actions, dimensions,
  graphs, blocks, misc, assemblies.
- Neutral styles (`stroke`, `guide`, `dimension`, `accent-1` … `accent-11`) and weights; built-in
  themes `screen`, `print`, `bw` selected with `--input theme=…`; custom themes with `set-theme`.
- Optional line decoration per style (`deco: "zigzag" | "wave" | "coil"`).
- Step helpers for progressive figures: `reveal`, `shown`, `only`.
- Family `plots`: graphs in data coordinates (`plot`, `time-plot`, `freq-plot`, `transfer-plot`,
  `stem-plot`, `plot-stack`), lin / log / dB axes, automatic ticks with a decimal comma, clipping,
  legend, series (`fn-`, `param-`, `envelope-`, `data-`, `stem-`, `span-`, `mark-series`) and
  annotations in data coordinates; theme key `cycle` for the default series styles.
- `plot-frame`: inward tick marks and minor marks; `ground` accepts CeTZ coordinates.
