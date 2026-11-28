// src/structures/cylinder.typ — cylinder.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _group, _one-of, _add, _mul
#import "../primitives/trace.typ": trace
#import "../primitives/shapes.typ": ellipse, _ellipse-pts
#import "../primitives/ground.typ": ground

// brick: cylinder | family: structures
// sig: cylinder(c, r, h, r2: auto, angle: 90deg, tilt: 0.3, top: "solid", sections: (), clamped: false, style: "stroke", weight: "normal", id: none)
// anchors: bottom, top, bottom-plus, bottom-minus, top-plus, top-minus, section-k, section-k-plus, section-k-minus (k = 1, 2… ; plus = right of the axis direction)
// uses: trace, ellipse, ground
// variants: oblique view of a solid cylinder (radius r, height h) whose axis starts at c (centre of the bottom face) in the direction angle (90deg = vertical, 0deg = to the right) ; r2 = radius of the top face (auto = r ; another value → truncated cone, tapered bar) ; faces seen as ellipses flattened by tilt, hidden half of the bottom face dashed ; top="solid"|"dashed" (face hidden under a plate)|"none" ; sections = distances along the axis of dashed cross-sections S(z) ; clamped=true → hatching on the visible half of the bottom face
// alias: cylindre, lopin, barre cylindrique, tronc de cône, poutre conique, section variable, éprouvette, plot cylindrique, cylindre en perspective, section droite, encastré à la base, cylinder, billet, specimen, solid cylinder, bar, truncated cone, frustum, tapered bar, cross-section
// ex: cylinder((0, 0), 0.9, 2.4, clamped: true, sections: (1.2,)); cylinder((2.4, 0.5), 0.4, 2.4, r2: 0.7, angle: 0deg)
#let cylinder(c, r, h, r2: auto, angle: 90deg, tilt: 0.3, top: "solid", sections: (), clamped: false, style: "stroke", weight: "normal", id: none) = {
  let c = _xy(c, "cylinder")
  let _ = _one-of(top, ("solid", "dashed", "none"), "cylinder", "top")
  let r2 = if r2 == auto { r } else { r2 }
  let rad(z) = r + (r2 - r) * z / h
  let d = (calc.cos(angle), calc.sin(angle))           // axis direction
  let n = (calc.sin(angle), -calc.cos(angle))          // right of the axis
  let at(z, s) = _add(_add(c, _mul(d, z)), _mul(n, s))
  // a face at z: semi-axes rad(z) across the axis, rad(z)·tilt along it ; half 180→360deg = front (visible)
  let face(z, a0, a1, dash: auto) = ellipse(at(z, 0), rad(z), rad(z) * tilt, start: a0, stop: a1, angle: angle - 90deg, style: style, weight: weight, dash: dash)
  face(0, 180deg, 360deg)
  face(0, 0deg, 180deg, dash: "dashed")
  if top != "none" { face(h, 0deg, 360deg, dash: if top == "dashed" { "dashed" } else { auto }) }
  for s in (1, -1) { trace(at(0, s * r), at(h, s * r2), style: style, weight: weight) }
  for z in sections { face(z, 0deg, 360deg, dash: "dashed") }
  if clamped {
    ground(.._ellipse-pts(at(0, 0), r, r * tilt, start: 180deg, stop: 360deg, angle: angle - 90deg, n: 8), side: "right", spacing: 0.25, t: 0.16, style: style, weight: weight)
  }
  let anchors = (bottom: at(0, 0), top: at(h, 0), bottom-plus: at(0, r), bottom-minus: at(0, -r), top-plus: at(h, r2), top-minus: at(h, -r2))
  for (k, z) in sections.enumerate() {
    let name = "section-" + str(k + 1)
    anchors.insert(name, at(z, 0)); anchors.insert(name + "-plus", at(z, rad(z))); anchors.insert(name + "-minus", at(z, -rad(z)))
  }
  _group(id, anchors, ())
}
