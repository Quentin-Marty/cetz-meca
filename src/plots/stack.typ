// src/plots/stack.typ — plot-stack: plots one under the other (common x) or side by side.
#import "../themes/mod.typ": *
#import "plot.typ": plot
#import "scale.typ": _sizes
#import "../primitives/common.typ": _one-of

// brick: plot-stack | family: plots
// sig: plot-stack(..items, dir: "column", base: plot, size: "full", gap: auto, share-x: true, step: none, origin: (0, 0))
// anchors: those of each item named with `name:` in its arguments
// uses: plot
// variants: items = arguments(…) of each plot (own series, y axis, title, from, name ; `use: time-plot` to change the plot of one item) ; dir "column" (first item on top ; share-x = numbers and title of x only under the last) | "row" (side by side, e.g. signal and its spectrum) ; base = plot of every item (time-plot, freq-plot…)
// alias: graphes empilés, superposés, juxtaposés, abscisse commune, enregistrements, stacked plots, subplots, shared axis
// ex: plot-stack(arguments(fn-series(calc.sin), y: (min: -1, max: 1)), arguments(fn-series(calc.cos), y: (min: -1, max: 1)), size: "strip", x: (min: 0, max: 6))
#let plot-stack(..items, dir: "column", base: plot, size: "full", gap: auto, share-x: true, step: none, origin: (0, 0)) = {
  let _ = _one-of(dir, ("column", "row"), "plot-stack", "dir")
  let common = items.named()
  let its = items.pos()
  let (x, y) = origin
  for (i, it) in its.enumerate() {
    let named = common + it.named()
    let use = named.remove("use", default: base)
    let sz = named.at("size", default: size)
    let (w, h) = if type(sz) == str { _sizes.at(sz) } else { sz }
    let titled = named.at("title", default: none) != none
    let shared = dir == "column" and share-x and i < its.len() - 1
    let g = if gap != auto { gap } else if dir == "row" { 2.0 } else if share-x { 0.35 } else { 1.3 }
    if dir == "column" {
      if i > 0 { y -= h + g + if titled { 0.6 } else { 0 } }
    }
    use(..it.pos(), ..named, size: sz, origin: (x, y), step: step, share: shared)
    if dir == "row" { x += w + g }
  }
}
