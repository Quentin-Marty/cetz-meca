// src/supports/fixed-support.typ — fixed-support.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/common.typ": _add, _mul, _sub
#import "../primitives/ground.typ": ground

// brick: fixed-support | family: supports
// sig: fixed-support(p, normal: (-1, 0), width: 1.7, t: 0.2, spacing: 0.22, style: "stroke")
// anchors: -
// uses: ground
// variants: normal = side of the hatching (wall behind the beam end) ; any axis-aligned normal
// alias: encastrement, encastré, mur, liaison complète, clamped, built-in, fixed end, cantilever root
// ex: fixed-support((0, 0))
#let fixed-support(p, normal: (-1, 0), width: 1.7, t: 0.2, spacing: 0.22, style: "stroke") = {
  let (nx, ny) = normal
  if nx * ny != 0 or nx == ny { panic("cetz-meca fixed-support: normal must be axis-aligned, (±1, 0) or (0, ±1); got " + repr(normal) + ". Oblique wall: ground(a, b, side: …).") }
  let half = _mul((-ny, nx), width / 2)
  ground(_sub(p, half), _add(p, half), side: normal, t: t, spacing: spacing, style: style)
}
