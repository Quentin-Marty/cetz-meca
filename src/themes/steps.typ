// src/themes/steps.typ — helpers for progressive figures.
#import "@preview/cetz:0.5.2"

// -------- Steps (evolving / animated figures) --------
//   if shown(step, 2) { … }   // appears from step 2 on (step: none = complete figure)
//   if only(step, 1) { … }    // exists only at step 1
// Prefer reveal(step, n, { … }): before step n the elements are drawn hidden but count in the
// bounding box → every step has the same frame (stable animation).
// brick: shown | family: themes
// sig: shown(step, from)
// anchors: -
// uses: -
// variants: true if step is none (complete figure) or ≥ from
// alias: étape, visible, animation, step
// ex: if shown(2, 2) { force((0, 0), 1) }
#let shown(step, from) = step == none or step >= from
// brick: only | family: themes
// sig: only(step, k)
// anchors: -
// uses: -
// variants: true only at step k
// alias: seulement, étape, step
// ex: if only(1, 1) { force((0, 0), 1) }
#let only(step, k) = step == k
// brick: reveal | family: themes
// sig: reveal(step, from, body)
// anchors: -
// uses: shown
// variants: body drawn from step `from` on, hidden but counted in the frame before
// alias: apparition, étape, animation, apparait, reveal, step
// ex: reveal(1, 2, { force((0, 0), 1) })
#let reveal(step, from, body) = if shown(step, from) { body } else { cetz.draw.hide(body, bounds: true) }
