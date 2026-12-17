# Using cetz-meca — short guide

Brick contents (signatures, anchors, variants, examples) are **not** repeated here: search them with
`just briques <word>` (French or English), or read `docs/BRIQUES.md`. Visual catalogue: `just gallery`
→ `gallery/catalogue.png`.

## 1. Making a figure

1. Look at the source (crop, sketch) and decide what the figure *shows*: that fixes the roles.
2. Break it into concepts (mass, spring, support, load, dimension, mode shape, graph…). The object drawn
   may differ (car, cart, block): same concept → same brick.
3. Search each concept: `just briques <word>`; look at a document that already uses the brick
   ("documents" column of the index).
4. Write the document with **only** brick calls, their assembly (coordinates, loops, computations) and
   labels. No raw CeTZ (`line`, `rect`, `circle`, `content`…, nor `cetz.draw.rect(…)`; only `cetz.canvas` and the
   assembly transforms `scale`, `translate`, `set-origin`, `group`, `on-layer`; a brick that must be turned needs an option such as `angle:`), no local drawing function, no drawing
   imported from another document.
5. Render and compare with the source; fix.

## 2. A brick is missing

Missing brick, variant or option, or a motif drawn twice: add it to cetz-meca first, following
`docs/BRICK.md` (the single procedure), then use it. Never a drawing function in a document.

## 3. Styles and themes

- A brick takes a neutral `style:` (`stroke`, `guide`, `dimension`, `accent-1` … `accent-11`), a
  `weight:` (`thin`, `normal`, `medium`, `thick`, `heavy`, `band`) and possibly `fill: <style>`.
  **Never** a colour, a thickness or a dash pattern in a brick (a dash only when it carries meaning,
  e.g. `guide`).
- Physical meaning is a local alias in the document: `#let load = "accent-2"`. Usual convention: head of
  `docs/BRIQUES.md`. `series(k)` cycles four styles for elements or families of curves (in `bw`: all black;
  overlapping `matrix-block` frames are solid and dashed in turn).
- Primitives read the theme from the CeTZ context (`get-ctx` + `_theme(ctx)`), so `set-theme(t)` works.
  Built-in themes `screen`, `print`, `bw` (`--input theme=…`; French aliases `ecran`, `impression`, `nb`).
- Outside a canvas: `ink(style)`, `pen(style, weight)`, `tint(style)`, `tint(style, zone: true)`.
- **Fills: the figure says what a fill means, the theme decides how to show it.**

  | in the figure | meaning | `screen`, `print` | `bw` |
  |---|---|---|---|
  | `fill: "accent-5"` | decorative | light tint | white (still hides what is behind) |
  | `fill: ("zone", "accent-5")` | the area carries information | the same tint | pattern of the style: `/`, `\` or dots |
  | `fill: ("solid", "accent-5")` | solid shape | full colour | full colour |

  Use as few fills as possible, and `"zone"` only when the figure loses its meaning without the fill (area under a
  curve, the highlighted element of a mesh, two compared areas, a cut wall): not for a mass, a beam or a box, whose
  outline is enough. Patterns in `bw`: `/` for stroke and accents 1, 5, 6; `\` for guide, dimension and accents 2, 3,
  7, 9, 10, 11; dots for accents 4 and 8; give neighbouring zones styles with different patterns. In small cells (a
  sparse matrix), a thicker outline may read better than a pattern. A label placed on a zone with `tag` takes
  `on: <the same fill>`, which clears the pattern behind it (`mass`, `flow-box` and `plot-area` do it themselves).
- In `bw` accents differ by grey level only, except accents 2 (dashed) and 7 (dotted): two curves of a graph that
  must be told apart need a `dash:` or the theme cycle (no `style:`).
- Progressive figures: `reveal(step, n, {…})` (same frame at every step), `shown`, `only`.

## 4. Shared base functions

Reuse these instead of re-implementing a motif (`just briques <name>` for the signature):

| need | function |
|---|---|
| polyline, closed outline, filled shape | `trace`, `rectangle`, `band`, `ellipse` |
| construction line, grid line | `guide` |
| arrow, curved arrow | `arrow`, `arc-arrow`, `labeled-arrow` |
| label anchored to a point | `tag` (never a label centred at a fixed distance) |
| point (with its label), cross | `node` (`label:`, `anchor:`), `cross`, `tick` |
| function or parametric curve in canvas units | `curve`, `smooth`, `bend` |
| two-point element (spring, damper…) | `linear-element` |
| hatched ground | `ground` |
| graph in data coordinates | `plot` |

Internal helpers (`_`-prefixed) are for bricks only, never for documents (list: `docs/BRICK.md`).

## 5. Graphs: `plot` and its presets

A graph is described in **data coordinates**; never a conversion, a tick list, a grid or a clipping by
hand, never a call to the engine (`scale`, `coords`, `frame`, `legend`).

```typ
plot(x: (min: 0, max: 3, label: $beta$), y: (min: 0.1, max: 100, scale: "log"),
  fn-series(b => 1 / calc.abs(1 - b * b + 0.05)),
  annotate: p => plot-vline(p, 1, label: [resonance]))
```

- Axis: `(min:, max:, scale: "lin" | "log" | "db", ticks:, minor:, label:, unit:)`.
- `size: "full" | "half" | "strip" | "square" | "icon" | (w, h)`; `frame:` chosen automatically.
- Presets (defaults only, no drawing of their own): `time-plot` ($t$, s), `freq-plot` ($f$, Hz,
  `log:`), `transfer-plot` (y in dB), `stem-plot` (integer ticks), `plot-stack` (shared axis).
- Series: `fn-series`, `param-series`, `envelope-series`, `data-series`, `stem-series`, `span-series`,
  `mark-series`. Without `style:` they follow the theme cycle.
- Annotations: `plot-point`, `plot-peak`, `plot-vline`, `plot-hline`, `plot-label`, `plot-dim`,
  `plot-band`, `plot-area`; any brick at `plot-pt(p, x, y)`. Decimal comma: `num(v)`.
- Which brick for which graph: table in `README.md` ("Graphs in data coordinates").

## 6. Measured data (CSV)

Digitised or measured points go in a CSV file next to the document (`data/<id>.csv`, optional header
line, decimal point or comma, an empty cell breaks the curve), read by Typst and passed as data:

```typ
time-plot(x: (min: 0, max: 10), y: (min: -2, max: 2),
  data-series(csv("data/<id>.csv"), x: 0, y: 1, label: [measured]))
```

`header: auto` skips a non-numeric first row; `x:` and `y:` pick the column indices. Missing scale, series or
annotation → add it to `src/plots/`, never in the document.
