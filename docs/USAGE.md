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
   assembly transforms `scale`, `translate`, `rotate`, `set-origin`, `group`, `on-layer`), no local drawing function, no drawing
   imported from another document.
5. Render and compare with the source; fix.

## 2. Decision tree

```
concept found by `just briques`?
├─ yes, draws it as is ................................. reuse it
├─ yes, but an aspect is missing ...................... add an OPTION (named argument, default = old drawing)
├─ same implementation, different drawing ............. shared BASE FUNCTION + thin named bricks
│                                                        (linear-element → spring, damper)
├─ no; it is a small sub-motif used by bricks ......... new PRIMITIVE (src/primitives/)
└─ no; it is a concept of its own ..................... new BRICK in src/<family>/
motif already present twice (two documents, two bricks) → factor it now, migrate every use
```

Never one function with a `type: "…"` argument for different concepts; never a brick in a document.

## 3. Adding a brick

- File `src/<family>/<brick>.typ` (one brick or a small coherent group, < ~80 lines), relative imports
  only, exported by `src/<family>/mod.typ`.
- Normalised comment right above `#let <name>(` (checked by `just lint`):

  ```typ
  // brick: <name> | family: <family>
  // sig: <name>(a, b, label: none, style: "stroke", weight: "normal", id: none)
  // anchors: <named anchors exposed with id:, or "-">
  // uses: <bricks called, comma separated, or "-">
  // variants: <options and what they change>
  // alias: <French words>, <English words>
  // ex: <one call that compiles>
  ```
- An entry in `gallery/catalogue.typ`; then `just lint` (0 error, 0 warning) and `just gallery` (look at
  the PNG). The local package is a symbolic link: nothing to install.
- The version in `typst.toml` changes only for a release.

## 4. Styles and themes

- A brick takes a neutral `style:` (`stroke`, `guide`, `dimension`, `accent-1` … `accent-11`), a
  `weight:` (`thin`, `normal`, `medium`, `thick`, `heavy`, `band`) and possibly `fill: <style>`.
  **Never** a colour, a thickness or a dash pattern in a brick (a dash only when it carries meaning,
  e.g. `guide`).
- Physical meaning is a local alias in the document: `#let load = "accent-2"`. Usual convention: head of
  `docs/BRIQUES.md`. `series(k)` cycles four accents for families of curves.
- Primitives read the theme from the CeTZ context (`get-ctx` + `_theme(ctx)`), so `set-theme(t)` works.
  Built-in themes `screen`, `print`, `bw` (`--input theme=…`; French aliases `ecran`, `impression`, `nb`).
- Outside a canvas: `ink(style)`, `pen(style, weight)`, `tint(style)`.
- Progressive figures: `reveal(step, n, {…})` (same frame at every step), `shown`, `only`.

## 5. Shared base functions

Reuse these instead of re-implementing a motif (`just briques <name>` for the signature):

| need | function |
|---|---|
| polyline, closed outline, filled shape | `trace`, `rectangle`, `band`, `ellipse` |
| construction line, grid line | `guide` |
| arrow, curved arrow | `arrow`, `arc-arrow`, `labeled-arrow` |
| label anchored to a point | `tag` (never a label centred at a fixed distance) |
| point, node, cross | `node`, `cross`, `tick` |
| function or parametric curve in canvas units | `curve`, `smooth`, `bend` |
| two-point element (spring, damper…) | `linear-element` |
| hatched ground | `ground` |
| graph in data coordinates | `plot` |

Internal helpers (`_`-prefixed, `src/primitives/common.typ`: `_add`, `_lerp`, `_end`, `_resolve`,
`_group`, `_fill`…) are for bricks only, never for documents.

## 6. Graphs: `plot` and its presets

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
  `plot-band`; any brick at `plot-pt(p, x, y)`. Decimal comma: `num(v)`.
- Which brick for which graph: table in `README.md` ("Graphs in data coordinates").

## 7. Measured data (CSV)

Digitised or measured points go in a CSV file next to the document (`data/<id>.csv`, optional header
line, decimal point or comma, an empty cell breaks the curve), read by Typst and passed as data:

```typ
time-plot(x: (min: 0, max: 10), y: (min: -2, max: 2),
  data-series(csv("data/<id>.csv"), x: 0, y: 1, label: [measured]))
```

`header: auto` skips a non-numeric first row; `x:` and `y:` pick the column indices. Missing scale, series or
annotation → add it to `src/plots/`, never in the document.
