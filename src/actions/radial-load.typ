// src/actions/radial-load.typ — radial-load.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _one-of, _unit
#import "distributed-load.typ": distributed-load

// Point of the contour r(a) (number or function) and its outward unit normal.
#let _rl-pt(c, r, a) = { let q = if type(r) == function { r(a) } else { r }; (c.at(0) + q * calc.cos(a), c.at(1) + q * calc.sin(a)) }
#let _rl-normal(c, r, a) = {
  let (p, q) = (_rl-pt(c, r, a - 0.5deg), _rl-pt(c, r, a + 0.5deg))
  _unit((q.at(1) - p.at(1), p.at(0) - q.at(0)), "radial-load")
}

// brick: radial-load | family: actions
// sig: radial-load(c, r, n: 8, l: 0.5, from: "outside", start: 0deg, scale: 0.45, style: "stroke", weight: "normal")
// anchors: -
// uses: distributed-load
// variants: n arrows evenly spaced in angle, normal to the contour and ending on it ; r = radius (circle) or function a => r(a) (any star-shaped contour, e.g. the one drawn with smooth) ; from=outside (external pressure) | inside (internal pressure) ; start = angle of the first arrow
// alias: pression radiale, pression uniforme, pression interne, pression externe, cylindre sous pression, pression sur un contour, solide sous pression, radial load, hydrostatic pressure, normal pressure on a contour
// ex: radial-load((0, 0), 1, l: 0.4, style: "accent-2"); radial-load((3, 0), a => 1 + 0.1 * calc.cos(3 * a), l: 0.4)
#let radial-load(c, r, n: 8, l: 0.5, from: "outside", start: 0deg, scale: 0.45, style: "stroke", weight: "normal") = {
  let c = _xy(c, "radial-load")
  if type(n) != int or n < 1 { panic("cetz-meca radial-load: n must be an integer >= 1, got " + repr(n) + ".") }
  let k = if _one-of(from, ("outside", "inside"), "radial-load", "from") == "outside" { -l } else { l }
  let angles = range(n).map(i => start + i * 360deg / n)
  distributed-load(angles.map(a => _rl-pt(c, r, a)),
    (p, i) => { let (nx, ny) = _rl-normal(c, r, angles.at(i)); (k * nx, k * ny) }, toward: true, scale: scale, style: style, weight: weight)
}
