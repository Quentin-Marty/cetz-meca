// src/primitives/hatch.typ — hatch.
#import "../themes/mod.typ": *
#import "common.typ": _xy
#import "trace.typ": trace

// brick: hatch | family: primitives
// sig: hatch(p, q, angle: 45deg, spacing: 0.2, outline: false, outline-weight: "normal", style: "stroke", weight: "thin")
// anchors: -
// uses: trace
// variants: parallel lines filling the axis-aligned rectangle of opposite corners p, q (lines clipped at its edges) ; angle = direction of the lines (45deg → /, 135deg → \) ; spacing = distance between lines ; outline=true → also the rectangle edges (outline-weight)
// alias: hachures de coupe, zone hachurée, matière coupée, section coupée, coupe, hatching, hatched area, cut material, section view
// ex: hatch((0, 0), (2.4, 0.5), outline: true); hatch((0, -0.9), (2.4, -0.4), angle: 135deg, outline: true)
#let hatch(p, q, angle: 45deg, spacing: 0.2, outline: false, outline-weight: "normal", style: "stroke", weight: "thin") = {
  let (x0, y0) = _xy(p, "hatch")
  let (x1, y1) = _xy(q, "hatch")
  let (xa, xb) = (calc.min(x0, x1), calc.max(x0, x1))
  let (ya, yb) = (calc.min(y0, y1), calc.max(y0, y1))
  if spacing <= 0 { panic("cetz-meca hatch: spacing must be > 0, got " + repr(spacing) + ".") }
  let (dx, dy) = (calc.cos(angle), calc.sin(angle))
  let (nx, ny) = (-dy, dx)
  let cs = ((xa, ya), (xb, ya), (xa, yb), (xb, yb)).map(c => nx * c.at(0) + ny * c.at(1))
  let (c0, c1) = (calc.min(..cs), calc.max(..cs))
  let m = int(calc.floor((c1 - c0) / spacing))
  let first = c0 + ((c1 - c0) - m * spacing) / 2
  for k in range(m + 1) {
    let c = first + k * spacing
    // line: (c·n) + t·d, clipped to the rectangle
    let (ox, oy) = (c * nx, c * ny)
    let (t0, t1) = (-1e9, 1e9)
    for (o, d, lo, hi) in ((ox, dx, xa, xb), (oy, dy, ya, yb)) {
      if calc.abs(d) < 1e-9 {
        if o < lo or o > hi { (t0, t1) = (1, 0) }
      } else {
        let (ta, tb) = ((lo - o) / d, (hi - o) / d)
        t0 = calc.max(t0, calc.min(ta, tb))
        t1 = calc.min(t1, calc.max(ta, tb))
      }
    }
    if t1 - t0 > 1e-6 { trace((ox + t0 * dx, oy + t0 * dy), (ox + t1 * dx, oy + t1 * dy), style: style, weight: weight) }
  }
  if outline { trace((xa, ya), (xb, ya), (xb, yb), (xa, yb), close: true, style: style, weight: outline-weight) }
}
