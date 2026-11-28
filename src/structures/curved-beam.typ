// src/structures/curved-beam.typ — curved-beam.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _group, _add, _mul, _anchor-beyond, _away
#import "../primitives/trace.typ": trace
#import "../primitives/shapes.typ": ellipse
#import "../primitives/arrow.typ": arrow
#import "../primitives/markers.typ": node
#import "../primitives/tag.typ": tag

// Point of the mean line at angle a, offset d along the outward radius.
#let _cb-pt(c, r, a, d: 0) = _add(c, _mul((calc.cos(a), calc.sin(a)), r + d))

// Cross-section seen obliquely at angle a: ellipse of semi-axes e (radial) and e·tilt (tangential).
#let _cb-section(c, r, a, e, tilt, ..args) = ellipse(_cb-pt(c, r, a), e, e * tilt, angle: a, ..args)

// brick: curved-beam | family: structures
// sig: curved-beam(c, r, start, stop, e: 0.7, tilt: 0.3, at: 0.5, s-label: none, section-label: none, point-label: none, point-anchor: "north-west", style: "stroke", weight: "normal", id: none)
// anchors: start, end, section
// uses: trace, ellipse, arrow, node, tag
// variants: perspective view of a curved beam (arch) whose mean line is the arc of centre c, radius r, from angle start to stop (anticlockwise), half-thickness e ; end sections as ellipses flattened by tilt ; dashed mean line oriented by an arrow beyond the end (label s-label) ; at = fraction of the arc where the dashed section Σ(s) and its centre P(s) are drawn (at: none → no section) ; section-label beside the section edge on the side of c, point-label beside P (point-anchor)
// alias: poutre courbe, arc, poutre en perspective, ligne moyenne, fibre moyenne, section droite, abscisse curviligne, milieu élancé, curved beam, arch, mean line, cross-section
// ex: curved-beam((0, 3), 3, 215deg, 325deg, e: 0.45, s-label: $s$, section-label: $Sigma(s)$, point-label: $P(s)$)
#let curved-beam(c, r, start, stop, e: 0.7, tilt: 0.3, at: 0.5, s-label: none, section-label: none, point-label: none, point-anchor: "north-west", style: "stroke", weight: "normal", id: none) = {
  let c = _xy(c, "curved-beam")
  if at == none and (point-label != none or section-label != none) {
    panic("cetz-meca curved-beam: point-label and section-label need a section (at: 0..1), got at: none.")
  }
  let n = 60
  let ang(k) = start + (stop - start) * k / n
  for d in (-e, e) { trace(..range(n + 1).map(k => _cb-pt(c, r, ang(k), d: d)), style: style, weight: weight) }
  for a in (start, stop) { _cb-section(c, r, a, e, tilt, style: style, weight: weight) }
  // dashed mean line, extended beyond the end along the tangent, oriented by an arrow
  let pend = _cb-pt(c, r, stop)
  let t-end = (-calc.sin(stop), calc.cos(stop))
  let tip = _add(pend, _mul(t-end, e * tilt + 0.55))
  arrow(..range(n + 1).map(k => _cb-pt(c, r, ang(k))), tip, head: "end", scale: 0.7, style: style, weight: "thin", dash: "dashed")
  if s-label != none {
    let an = _anchor-beyond(..t-end)
    tag(tip, s-label, anchor: an, offset: _away(an, 0.08))
  }
  let p = if at == none { pend } else { _cb-pt(c, r, start + (stop - start) * at) }
  if at != none {
    let a = start + (stop - start) * at
    _cb-section(c, r, a, e, tilt, style: style, weight: "thin", dash: "dashed")
    node(p, r: 0.07, style: style)
    // beside P: clear of the dashed section horizontally, close to the mean line vertically
    if point-label != none { let (ox, oy) = _away(point-anchor, 1); tag(p, point-label, anchor: point-anchor, offset: (ox * (e * tilt + 0.06), oy * 0.05)) }
    if section-label != none {
      let u = (-calc.cos(a), -calc.sin(a))
      let an = _anchor-beyond(..u)
      tag(_cb-pt(c, r, a, d: -e), section-label, anchor: an, offset: _away(an, 0.16))
    }
  }
  _group(id, (start: _cb-pt(c, r, start), end: pend, section: p), ())
}
