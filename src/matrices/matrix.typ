// src/matrices/matrix.typ — matrix-grid, matrix-block: a matrix drawn as a grid of cells (assembly, sparsity).
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/common.typ": _xy, _group
#import "../primitives/guide.typ": guide
#import "../primitives/shapes.typ": rectangle
#import "../primitives/tag.typ": tag

// A zero term (number 0, "0", [0] or $0$): drawn in zero-style.
#let _is-zero(t) = t == 0 or t == "0" or repr(t) == repr([0]) or repr(t) == repr($0$)

// brick: matrix-grid | family: matrices
// sig: matrix-grid(o, n, m: auto, cell: 1, terms: none, name: none, indices: false, base: 1, zero-style: "guide", style: "guide", weight: "thin", id: none)
// anchors: c-i-j (centre of the cell of row i, column j, counted from base), north, south, east, west, center
// uses: guide, tag
// variants: o = top-left corner, n rows × m columns (m auto = n) of side cell, rows downwards ; terms = rows of terms (number, content, none = empty), zeros in zero-style ; name at the left (e.g. $A = 1/h$) ; indices = row and column numbers outside, from base (0 or 1) ; terms drawn step by step: tag("<id>.c-i-j", …)
// alias: matrice, grille, matrice de rigidité, matrice de masse, assemblage, profil, creuse, termes, matrix, grid, stiffness matrix, assembly, sparsity
// ex: matrix-grid((0, 0), 3, terms: ((1, -1, 0), (-1, 2, -1), (0, -1, 1)), name: $A = 1/h$)
#let matrix-grid(o, n, m: auto, cell: 1, terms: none, name: none, indices: false, base: 1, zero-style: "guide", style: "guide", weight: "thin", id: none) = {
  let (x, y) = _xy(o, "matrix-grid")
  let m = if m == auto { n } else { m }
  let (w, h) = (m * cell, n * cell)
  let centre(i, j) = (x + (j + 0.5) * cell, y - (i + 0.5) * cell)  // i, j from 0
  for k in range(n + 1) { guide((x, y - k * cell), (x + w, y - k * cell), style: style, weight: weight, dash: none) }
  for k in range(m + 1) { guide((x + k * cell, y), (x + k * cell, y - h), style: style, weight: weight, dash: none) }
  if terms != none {
    for (i, row) in terms.enumerate() {
      for (j, t) in row.enumerate() {
        if t != none { tag(centre(i, j), if type(t) in (int, float) { $#t$ } else { t }, style: if _is-zero(t) { zero-style } else { none }) }
      }
    }
  }
  if indices {
    for j in range(m) { tag((x + (j + 0.5) * cell, y + 0.15), str(j + base), style: "guide", anchor: "south") }
    for i in range(n) { tag((x - 0.15, y - (i + 0.5) * cell), str(i + base), style: "guide", anchor: "east") }
  }
  if name != none { tag((x - if indices { 0.7 } else { 0.3 }, y - h / 2), name, anchor: "east") }
  let anchors = (north: (x + w / 2, y), south: (x + w / 2, y - h), west: (x, y - h / 2), east: (x + w, y - h / 2), center: (x + w / 2, y - h / 2))
  for i in range(n) { for j in range(m) { anchors.insert("c-" + str(i + base) + "-" + str(j + base), centre(i, j)) } }
  _group(id, anchors, ())
}

// brick: matrix-block | family: matrices
// sig: matrix-block(o, i, j, size: 2, cell: 1, base: 1, inset: 0.07, radius: 0.12, style: "stroke", weight: "medium", fill: none)
// anchors: -
// uses: rectangle
// variants: frame of the size × size block of cells from row i, column j (counted from base) of the matrix-grid at o ; size = (rows, columns) for a rectangular block ; inset = margin inside the cells (vary it so that overlapping frames stay apart) ; fill = style of a light fill, or ("zone", style) when the cells differ only by their fill ; weight: none = fill only (highlighted cell)
// alias: bloc élémentaire, bloc, contribution, case surlignée, cadre de bloc, assemblage, element block, block, highlighted cell
// ex: matrix-block((0, 0), 1, 1, style: "accent-9")
#let matrix-block(o, i, j, size: 2, cell: 1, base: 1, inset: 0.07, radius: 0.12, style: "stroke", weight: "medium", fill: none) = {
  let (x, y) = _xy(o, "matrix-block")
  let (r, c) = if type(size) == array { size } else { (size, size) }
  let (i, j) = (i - base, j - base)
  cetz.draw.get-ctx(ctx => rectangle((x + j * cell + inset, y - i * cell - inset), (x + (j + c) * cell - inset, y - (i + r) * cell + inset),
    radius: radius, style: style, weight: weight, fill: fill, dash: _style(style, _theme(ctx)).at("frame", default: auto)))
}
