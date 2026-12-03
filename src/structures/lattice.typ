// src/structures/lattice.typ — lattice.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _add, _mul, _unit
#import "../primitives/trace.typ": trace
#import "../primitives/markers.typ": node

// brick: lattice | family: structures
// sig: lattice(o, a1: (1, 0), a2: (0, 1), i: (0, 3), j: (0, 2), skip: (), r: 0.07, planes: false, overhang: 0.5, style: "accent-4", fill: true, outline: none, plane-style: "stroke", plane-weight: "thick")
// anchors: -
// uses: node, trace
// variants: nodes at o + i·a1 + j·a2 for i, j in the inclusive ranges i and j (any basis: square, oblique, hexagonal) ; skip = list of (i, j) left empty (a node drawn apart, an origin) ; planes=true → one line per row j along a1 (lattice planes), extended by overhang beyond the end nodes ; fill, outline as node (fill "tint" + outline "normal": open atoms)
// alias: réseau, réseau cristallin, réseau de Bravais, réseau réciproque, nœuds du réseau, plans réticulaires, rangée d'atomes, atomes, cristal, lattice, crystal lattice, reciprocal lattice, lattice planes, atoms
// ex: lattice((0, 0), a1: (0.8, 0), a2: (0.3, 0.7), i: (0, 3), j: (0, 2), planes: true, overhang: 0.3)
#let lattice(o, a1: (1, 0), a2: (0, 1), i: (0, 3), j: (0, 2), skip: (), r: 0.07, planes: false, overhang: 0.5, style: "accent-4", fill: true, outline: none, plane-style: "stroke", plane-weight: "thick") = {
  let o = _xy(o, "lattice")
  let (a1, a2) = (_xy(a1, "lattice (a1)"), _xy(a2, "lattice (a2)"))
  for (k, v) in (i: i, j: j) {
    if not (type(v) == array and v.len() == 2 and v.all(n => type(n) == int) and v.at(0) <= v.at(1)) { panic("cetz-meca lattice: " + k + " = (first, last) integers, got " + repr(v) + ".") }
  }
  let at(m, n) = _add(o, _add(_mul(a1, m), _mul(a2, n)))
  if planes {
    let u = _unit(a1, "lattice")
    for n in range(j.at(0), j.at(1) + 1) {
      trace(_add(at(i.at(0), n), _mul(u, -overhang)), _add(at(i.at(1), n), _mul(u, overhang)), style: plane-style, weight: plane-weight)
    }
  }
  for m in range(i.at(0), i.at(1) + 1) {
    for n in range(j.at(0), j.at(1) + 1) {
      if (m, n) not in skip { node(at(m, n), r: r, style: style, fill: fill, outline: outline) }
    }
  }
}
