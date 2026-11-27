// src/assemblies/lumped-mast.typ — lumped-mast.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "@preview/cetz:0.5.2"
#import "../primitives/ground.typ": ground
#import "../primitives/guide.typ": guide
#import "../primitives/curves.typ": bend
#import "../primitives/markers.typ": node

// brick: lumped-mast | family: assemblies
// sig: lumped-mast(base, h, disp, r: 0.2, mirror: false, floor: 0.8, style: "stroke", weight: "medium")
// anchors: -
// uses: ground, guide, bend, node
// variants: vertical cantilever clamped at base, masses at equal levels up to h, deflected by the lateral displacements disp (one per level, signed) with a smooth shape (vertical tangent at the base) ; mirror = also the opposite shape in the guide style ; floor = half-width of the ground (none = no ground)
// alias: mât à masses concentrées, bâtiment à étages, console à masses, déformée d'un bâtiment, lâcher modal, lumped-mass mast, shear building, lumped cantilever
// ex: lumped-mast((0, 0), 3.6, (1.0, -0.9), mirror: true, style: "accent-2")
#let lumped-mast(base, h, disp, r: 0.2, mirror: false, floor: 0.8, style: "stroke", weight: "medium") = {
  let (o, y0) = _xy(base, "lumped-mast")
  let step = h / disp.len()
  if floor != none { ground((o - floor, y0), (o + floor, y0)) }
  guide((o, y0), (o, y0 + h), weight: "normal")
  for s in if mirror { (-1, 1) } else { (1,) } {
    let st = if s == 1 { style } else { "guide" }
    let xs = (o,) + disp.map(u => o + s * u)
    let pts = xs.enumerate().map(((k, x)) => (x, y0 + k * step))
    for k in range(1, pts.len()) {
      let (p, q) = (pts.at(k - 1), pts.at(k))
      let c1 = if k == 1 { (o, y0 + step * 4 / 9) } else { (p.at(0) + 0.2 * (p.at(0) - pts.at(k - 2).at(0)), p.at(1) + step / 3) }
      let c2 = (q.at(0) - 0.2 * (q.at(0) - p.at(0)), q.at(1) - step / 3)
      bend(p, q, c1, c2, style: st, weight: weight)
    }
    for p in pts.slice(1) { node(p, r: r, style: st) }
  }
}
