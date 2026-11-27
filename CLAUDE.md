# cetz-meca — instructions for Claude

Typst package of CeTZ bricks for mechanics diagrams. Public project: code, comments, docs in English
(search aliases are bilingual French/English). Human documentation: `README.md`; index: `docs/BRIQUES.md`.

## ABSOLUTE RULE — every brick lives here, and only here
This repository is the **single source of truth** of the bricks. Any project that uses them (for instance
the course base `/mnt/ntfs/Work/base`, which imports `@local/cetz-meca:0.1.0`) must never define a brick,
a drawing function or a graphic motif of its own, not even provisionally or for a rare case.
1. Before drawing anything, search: `just briques <word>` (or read `docs/BRIQUES.md`) and reuse.
2. A brick, a variant or an option is missing, or a motif appears twice → **add it here**:
   - file in `src/<family>/` (one file per brick or small coherent group, < ~80 lines), exported by
     `src/<family>/mod.typ` (and the family by `lib.typ`);
   - normalised comment right above `#let <name>(`:
     `// brick: <name> | family: <family>` · `// sig:` · `// anchors:` · `// uses:` · `// variants:` ·
     `// alias:` (French and English) · `// ex:`;
   - an entry in `gallery/catalogue.typ`;
   - `just lint` (must pass) then `just gallery` (check the PNG).
   Then use it from the other project. If you cannot write to this repository, stop and say so.
3. Documents using the library contain only brick calls, their assembly and labels.
4. Graphs (time, frequency, Bode, convergence…) are described in data coordinates with the `plots`
   bricks (`plot` and the presets that inherit from it): never a conversion, a tick list, a grid or a
   clipping done by hand in a document, never a call to the engine internals (`_`-prefixed) or to an
   external plotting package. Missing scale, series or annotation → add it to `src/plots/`.

## Contribution rules
- Reuse before creating; create as low as possible (a variant or an option of an existing brick rather
  than a new drawing); a new sub-motif becomes a primitive reused by the bricks that need it.
- A motif that appears twice is factored at once and its uses migrated.
- Same implementation, different drawing → a shared base function and thin named bricks passing the
  body drawing as a function (e.g. `linear-element` → `spring`, `damper`); never one function with a
  `type: "…"` argument for different concepts.
- Neutral styles only (`stroke`, `guide`, `dimension`, `accent-k`) and weights; never a colour, a
  thickness or a dash pattern in a brick (a dash only when meaning requires it). Primitives read the theme
  from the CeTZ context (`get-ctx` + `_theme(ctx)`), so that `set-theme` works.
- Relative imports only (`../primitives/trace.typ`); no circular dependency (Typst forbids it, the lint
  checks the `uses` graph).
- The version in `typst.toml` changes only for a release (then update `CHANGELOG.md`), not per brick.
- No commit or push unless the user asks.

## Commands
`just lint` · `just briques [word]` · `just gallery [theme]` · `just docs` · `just install-local`
