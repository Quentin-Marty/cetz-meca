# cetz-meca — instructions for Claude

Typst package of CeTZ bricks for mechanics diagrams. Public project: code, comments, docs in English
(search aliases are bilingual French/English). Human documentation: `README.md`; index: `docs/BRIQUES.md`.

## ABSOLUTE RULE — every brick lives here, and only here
This repository is the **single source of truth** of the bricks. Any project that uses them (for instance
a course repository that imports `@local/cetz-meca:0.1.0`) must never define a brick,
a drawing function or a graphic motif of its own, not even provisionally or for a rare case.
1. Before drawing anything, search: `just briques <word>` (French or English) and reuse.
2. A brick, a variant or an option is missing, or a motif appears twice → **add it here**, following
   **`docs/BRICK.md`** (the single procedure: which level, which family, `just brique-new`, contracts of
   the bases, helpers, `just check`). Then use it from the other project. If you cannot write to this
   repository, stop and say so.
3. Documents using the library contain only brick calls, their assembly and labels (`docs/USAGE.md`).
4. Graphs (time, frequency, Bode, convergence…) are described in data coordinates with the `plots`
   bricks (`plot` and the presets that inherit from it): never a conversion, a tick list, a grid or a
   clipping done by hand in a document, never a call to the engine internals (`_`-prefixed) or to an
   external plotting package. Missing scale, series or annotation → add it to `src/plots/`.

No commit or push unless the user asks.

## Commands
`just briques [word]` · `just brique-new <family> <name> [base]` · `just check` (lint, gallery, bw, labels
on lines, fixtures) · `just lint` · `just gallery [theme]` · `just overlap` · `just docs` · `just install-local`
· `just fixtures [id|--all]` · `just fixture-approve <id>` · `just fixture-add <figure> <images>` (optional private corpus
cloned into `tests/corpus/`, skipped when absent: `docs/BRICK.md` § 8) · `uv run pytest`
