// src/actions/stress-element.typ — stress-element.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _add, _mul, _anchor-beyond, _away
#import "../primitives/shapes.typ": rectangle
#import "../primitives/arrow.typ": arrow
#import "../primitives/tag.typ": tag

// brick: stress-element | family: actions
// sig: stress-element(c, w, h: auto, angle: 0deg, normal: (0, 0), shear: 0, n: 1, l: 0.7, offset: 0.3, labels: (:), gap: 0.1, scale: auto, style: "stroke", load-style: "stroke", weight: "normal", load-weight: "thick")
// anchors: -
// uses: rectangle, arrow, tag
// variants: rectangle w × h (h auto = w) of centre c turned by angle ; normal = (sx, sy) signs on the faces of normal x, y (1 = tension, arrows outward ; -1 = compression, inward ; 0 = none), n arrows per face ; shear = sign of the tangential arrows on the four faces, set off by offset ; labels = (x: (face +x, face -x), y: (…), s: (top, right, bottom, left)) ; scale = arrow heads (auto: 0.45 for several arrows per face, as a distributed load, else 1)
// alias: élément de contrainte, état de contrainte, facette, traction simple, compression, cisaillement simple, cisaillement pur, carré tourné, base principale, stress element, stress state, pure shear, uniaxial tension
// ex: stress-element((0, 0), 2, normal: (1, 0), n: 3, labels: (x: ($sigma$, $-sigma$))); stress-element((5, 0), 2, shear: 1, labels: (s: ($tau$, $tau$, $-tau$, $-tau$)))
#let stress-element(c, w, h: auto, angle: 0deg, normal: (0, 0), shear: 0, n: 1, l: 0.7, offset: 0.3, labels: (:), gap: 0.1, scale: auto, style: "stroke", load-style: "stroke", weight: "normal", load-weight: "thick") = {
  let c = _xy(c, "stress-element")
  let h = if h == auto { w } else { h }
  let sc = if scale == auto { if n > 1 { 0.45 } else { 1 } } else { scale }
  for v in (..normal, shear) { if v not in (-1, 0, 1) { panic("cetz-meca stress-element: normal and shear take signs -1, 0 or 1, got " + repr(v) + ".") } }
  let ex = (calc.cos(angle), calc.sin(angle))
  let ey = (-calc.sin(angle), calc.cos(angle))
  let at(u, v) = _add(c, _add(_mul(ex, u), _mul(ey, v)))
  rectangle(_add(c, (-w / 2, -h / 2)), _add(c, (w / 2, h / 2)), angle: angle, style: style, weight: weight)
  let put(p, d, body) = if body != none { let an = _anchor-beyond(..d); tag(p, body, anchor: an, offset: _away(an, gap), style: load-style) }
  // normal arrows: on the faces ±x (half-size a, spread along b) and ±y
  for (k, (s, half, spread, e, f)) in ((normal.at(0), w / 2, h, ex, ey), (normal.at(1), h / 2, w, ey, ex)).enumerate() {
    if s != 0 {
      let names = labels.at(("x", "y").at(k), default: (none, none))
      for (j, side) in (1, -1).enumerate() {
        let out = _mul(e, side)
        for i in range(n) {
          let q = _add(_add(c, _mul(out, half)), _mul(f, if n == 1 { 0 } else { spread * (0.8 * i / (n - 1) - 0.4) }))
          let tip = _add(q, _mul(out, l))
          if s > 0 { arrow(q, tip, scale: sc, style: load-style, weight: load-weight) } else { arrow(tip, q, scale: sc, style: load-style, weight: load-weight) }
        }
        put(_add(_add(c, _mul(out, half)), _mul(out, l)), out, names.at(j, default: none))
      }
    }
  }
  // shear: top, right, bottom, left ; positive = top towards +x, right towards +y
  if shear != 0 {
    let names = labels.at("s", default: (none,) * 4)
    let faces = ((0, h / 2, ex, ey, w), (w / 2, 0, ey, ex, h), (0, -h / 2, _mul(ex, -1), _mul(ey, -1), w), (-w / 2, 0, _mul(ey, -1), _mul(ex, -1), h))
    for (i, (u, v, t, out, len)) in faces.enumerate() {
      let m = _add(at(u, v), _mul(out, offset))
      let d = _mul(t, shear * 0.3 * len)
      arrow(_add(m, _mul(d, -1)), _add(m, d), scale: sc, style: load-style, weight: load-weight)
      put(_add(m, _mul(out, 0.05)), out, names.at(i, default: none))
    }
  }
}
