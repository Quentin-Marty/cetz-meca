// src/structures/fe-element.typ — fe-element.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _sub, _mul, _add, _len, _mid, _anchor-beyond
#import "../primitives/trace.typ": trace
#import "../primitives/markers.typ": node

// brick: fe-element | family: structures
// sig: fe-element(..pts, mid: false, labels: (), r: 0.07, gap: 0.06, node-style: "accent-4", label-style: none, style: "stroke", weight: "normal", fill: none)
// anchors: -
// uses: trace, node
// variants: polygon through the corner nodes pts (triangle, quadrangle, any element, reference or real) ; mid=true → one node at the middle of each side (side k between corners k and k+1: T6, Q8) ; labels = node numbers in the same order (corners, then middles ; none = no label), each beyond its node, away from the centre of the element ; node-style none → outline only (neighbouring elements of a mesh) ; fill = style of the tint, ("zone", style) for an element singled out in a mesh
// alias: élément fini, élément de référence, élément réel, triangle T3, triangle T6, quadrangle Q4, quadrangle Q8, nœuds de l'élément, numérotation des nœuds, maille, finite element, reference element, element nodes, mesh cell
// ex: fe-element((0, 0), (1.2, 0), (0, 1.2), mid: true, labels: ([3], [1], [2], [6], [4], [5]), fill: "accent-5")
#let fe-element(..pts, mid: false, labels: (), r: 0.07, gap: 0.06, node-style: "accent-4", label-style: none, style: "stroke", weight: "normal", fill: none) = {
  let c = pts.pos().map(p => _xy(p, "fe-element"))
  if c.len() < 3 { panic("cetz-meca fe-element: at least 3 corner nodes, got " + str(c.len()) + ".") }
  let n = c.len()
  let g = _mul(c.fold((0, 0), _add), 1 / n)
  let nodes = c + if mid { range(n).map(k => _mid(c.at(k), c.at(calc.rem(k + 1, n)))) } else { () }
  trace(..c, close: true, style: style, weight: weight, fill: fill)
  for (k, p) in nodes.enumerate() {
    let d = _sub(p, g)
    let l = calc.max(_len(d), 1e-9)
    let lab = labels.at(k, default: none)
    if node-style != none {
      node(p, r: r, style: node-style, label: lab, anchor: _anchor-beyond(d.at(0) / l, d.at(1) / l), gap: gap, label-style: label-style)
    } else if lab != none {
      node(p, r: 0, fill: none, label: lab, anchor: _anchor-beyond(d.at(0) / l, d.at(1) / l), gap: gap + r, label-style: label-style)
    }
  }
}
