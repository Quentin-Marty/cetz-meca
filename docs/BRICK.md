# Adding to cetz-meca — the procedure (single reference)

Every brick, variant or option lives in this repository, never in a document that uses it.

## 1. Search, then choose the lowest level

`just bricks <word>` (French or English). Then:

| situation | do | example in the code |
|---|---|---|
| the brick exists but an aspect is missing | **option**: a named argument whose default keeps the old drawing | `node(label:, anchor:)` — `src/primitives/markers.typ` |
| same implementation as a brick, different drawing | **thin brick on a base**, the body passed as a function | `damper` on `linear-element` — `src/elements/linear.typ` |
| a graph with its own defaults | **plot preset**, no drawing of its own | `time-plot` — `src/plots/presets.typ` |
| a small sub-motif needed by several bricks | **primitive** in `src/primitives/` | `ground`, `tag` |
| a concept of its own | **brick** in the family of the concept, drawn with primitives | `mass` — `src/elements/mass.typ` |

A motif present twice (two bricks, two documents) is factored now and its uses migrated. Never one
function with a `type: "…"` argument for different concepts.

**Family** = the concept, not the object drawn: primitives (basic shapes) · elements (two-point
elements, masses) · supports · structures (beams, frames) · actions (forces, loads, moments) ·
dimensions (dimensions, displacements, angles) · graphs (axes, mode shapes) · plots (graphs in data
coordinates) · blocks (block diagrams) · matrices (matrices as grids of cells) · misc (specific devices) · assemblies (ready-made systems).
A new family only if none fits; `just brick-new` then creates it.

## 2. Skeleton

`just brick-new <family> <name> [primitives|linear-element|plot]` creates `src/<family>/<name>.typ`
from the matching example, exports it from `mod.typ`, adds a gallery entry (`gallery/catalogue.typ`,
`gallery/plots.typ` for plots). `just lint` fails until the `TODO` fields are written.

## 3. Contracts of the bases

- **`linear-element(a, b|l, body, …)`**: `body(at, L, h, style, weight)` returns
  `(path: points)` — one polyline, the leads are added — or `(span: (s0, s1), draw: content)` —
  leads drawn from a to s0 and from s1 to b. `at(s, e)` = point at distance s along a→b, offset e to
  the left; `L` = length. The base handles the label (`label`, `side`, `gap`, `label-style`), the
  anchors (`id`: start, end, center), CeTZ anchors as ends. Keep the body inside [0.15, L − 0.15]:
  shorten it on a short element (`calc.min(len, calc.max(L - 0.3, 0.5 * L))`).
- **plot presets**: `#let my-plot(..args) = plot(.._preset(args, (x: (label: $t$),)))`; the user's
  arguments win, axis dictionaries are merged key by key. Series are data (`fn-series`…); annotations
  receive `p` and place things with `plot-pt(p, x, y)`, `plot-x`, `plot-y`.

## 4. Helpers (`src/primitives/common.typ`, which re-exports `anchors.typ`; for bricks only)

`_add(p, d)` `_sub(p, q)` `_mul(p, k)` `_len(d)` `_lerp(p, q, s)` `_mid(p, q)` · `_end(a, b)` (b = point
or horizontal length) · `_resolve(pts, fn)` (accepts CeTZ anchors) · `_group(id, anchors, body)`
(anchors exposed when `id` is given) · `_fill(f, theme)` · `_mark(head, scale)` ·
`_ellipse-pts(c, rx, ry, start:, stop:, angle:)` (points of an ellipse or of an arc of it, in `shapes.typ`) · `_anchor-beyond(dx, dy)` (anchor of a label beyond a point in a direction) · `_away(anchor, d)` (offset
of a label away from its point) · checks `_xy(p, who)`, `_unit(d, who)`, `_one-of(v, options, who, arg)`.
Theme in a primitive: `cetz.draw.get-ctx(ctx => { let th = _theme(ctx); … pen(theme: th, style, weight) })`;
a brick calls primitives and never reads the theme itself.

## 5. Rules a lint cannot see

- Styles only (`stroke`, `guide`, `dimension`, `accent-k`) and weight names (`thin` … `band`); never a
  colour or a thickness. A fixed weight name or dash is allowed only when it carries meaning (the
  piston of `damper` is `"heavy"`); otherwise expose it as an option.
- Labels: through `tag` (or the `label:` of a brick) with an anchor from `_anchor-beyond`/`_away`,
  beside the drawing, never centred at a fixed distance, never on a line.
- Sizes: think of the usual scale — a mass 1 × 1, a spring 0.22 high, text ≈ 0.35 high, label gap
  0.05–0.1. Short or small inputs must still draw something clean (clamp, fewer teeth).
- Wrong input → `_one-of`, `_xy`, `_unit` (clear message), never a silent fallback. Inside a drawing
  block, write a check as `let _ = _one-of(…)`: a bare value is joined to the drawing ("cannot join").
- Relative imports only; no dependency cycle; one brick or a small group per file, < ~80 lines.

## 6. Normalised comment (right above `#let <name>(`)

```typ
// brick: spring | family: elements
// sig: spring(a, b|l, n: auto, h: 0.22, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center          (or -)
// uses: linear-element, zigzag          (bricks called, or -)
// variants: any direction ; n auto = 5 teeth, fewer below 0.8
// alias: ressort, raideur, spring, stiffness   (French and English)
// ex: spring((0, 0), 3, label: $k$, style: "accent-5")   (compiles inside a canvas)
```

## 7. Check

Quick tests: a file in `build/` (ignored), `typst compile --root . build/t.typ`. Then `just check`:
lint (comments ⇄ code, `ex` compile, gallery coverage), gallery, bw theme, labels on lines, fixtures
(§ 8); look at the gallery images it lists as changed — an unintended change is a regression. Leave `typst.toml` and `CHANGELOG.md` alone: they change at a release.

## 8. Non-regression corpus (`tests/corpus/`)

Every figure accepted in a document using the library is frozen in a corpus: `figures/<id>.typ` (source
with its labels already expanded: no `tex(` left; it defines `#let steps = N` and `#let drawing(step: none)`),
`ref/<id>-<step>.png` (one reference per step, 110 ppi, `theme=screen`) and `lib/` (the one-line imports those sources need). The fixtures are rendered against this
working tree.

The corpus holds figures of private course material: it is a **separate private repository**
(`cetz-meca-corpus`), optional, cloned into `tests/corpus/`, which this repository ignores:

```sh
git clone git@github.com:Quentin-Marty/cetz-meca-corpus.git tests/corpus   # with access to it
```

Without it, everything else works: `just check` and `uv run pytest` pass, `meca fixture-check` says the
corpus is absent and skips, the whole-corpus test is skipped, and the tests of the tool run on the two
small figures of `tests/fixtures/`. `fixture-add` and `fixture-approve` need the corpus.

- `just fixtures` replays them: everything when the version in `typst.toml`, typst or `lib/` changed,
  otherwise only the fixtures whose source or references changed and those calling a brick of a changed
  file (directly or through `uses`); a changed file without a brick, a theme or a private helper used by
  another file replays everything. `just fixtures --all` forces everything — always before a release.
- A difference: open `build/fixtures/index.html` (reference | new | difference). Unintended → fix the
  brick. Intended (the drawing of a brick was improved on purpose) → `just fixture-approve <id>` for each
  fixture shown, after looking at it.
- New accepted figure: `meca fixture-add <resolved figure> <image>…` (one image per step, in order;
  the resolved file, never a source still holding `tex(`). The images must match the rendering of this
  working tree.
- **Figure changed on purpose in its document** (new labels, other layout): the copy of its source and its
  references are both out of date. `meca fixture-add <resolved figure> <image>… --replace` replaces
  both, and removes the references of steps that no longer exist. Never `fixture-approve` for this: it
  would keep the old source.
- A figure still written with the former French names (`#let etapes`, `dessin(etape:)`) is refused:
  `python3 tools/migrate_figures.py <file or dir>` converts it (labels untouched).
- Statuses of `fixture-check`: `diff` (over `--threshold`, % of pixels, default 0.1), `size`, `no-reference`,
  `error` (compilation), `orphan-reference`; `--json` gives them with the key `diff`.
- `uv run pytest` tests the tool and, when the corpus is there, replays all of it (~30 s).
