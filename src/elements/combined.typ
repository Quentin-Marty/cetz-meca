// src/elements/combined.typ — spring-damper, block-element (built on spring, damper and linear-element).
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _add, _sub, _unit, _two, _resolve, _group, _mid
#import "../primitives/trace.typ": trace
#import "linear.typ": linear-element, spring, damper

// brick: spring-damper | family: elements
// sig: spring-damper(a, b|l, gap: 1.0, k: none, c: none, spring-args: (:), damper-args: (:), style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: spring, damper
// variants: spring on the left of a→b (above when horizontal), damper on the right ; *-args = extra arguments of each
// alias: ressort-amortisseur, Kelvin-Voigt, liaison visco-élastique, k et c en parallèle, spring and damper in parallel
// ex: spring-damper((0, 1), 3, k: $k$, c: $c$)
#let spring-damper(a, b, gap: 1.0, k: none, c: none, spring-args: (:), damper-args: (:), style: "stroke", weight: "normal", id: none) = _resolve(_two(a, b), ((a, b)) => {
  let (ux, uy) = _unit(_sub(b, a), "spring-damper")
  let n = (-uy * gap / 2, ux * gap / 2)
  spring(_add(a, n), _add(b, n), label: k, style: style, weight: weight, ..spring-args)
  damper(_sub(a, n), _sub(b, n), label: c, style: style, weight: weight, ..damper-args)
  _group(id, (start: a, end: b, center: _mid(a, b)), ())
})

// brick: block-element | family: elements
// sig: block-element(a, b|l, len: 1.7, h: 0.2, block-style: auto, fill: none, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: linear-element, trace
// variants: any direction ; rectangular block of length len and half-thickness h centred on the element (shortened to keep a lead of 0.15 at each end ; style block-style, auto = style ; fill = style of its light fill or ("zone", style))
// alias: élément de structure, élément à raideurs, barre à raideurs k_L k_T, élément fini barre, bloc élastique, structural element, stiffness element, bar element
// ex: block-element((0, 0), 3, label: $k_L, k_T$, side: -1, block-style: "accent-5", fill: "accent-5")
#let block-element(a, b, len: 1.7, h: 0.2, block-style: auto, fill: none, ..args) = linear-element(a, b, h: h, ..args, (at, L, h, s, w) => {
  let (c, k) = (L / 2, calc.min(len, calc.max(L - 0.3, 0.5 * L)) / 2)  // leads of 0.15 at least
  (span: (c - k, c + k), draw: trace(at(c - k, h), at(c + k, h), at(c + k, -h), at(c - k, -h), close: true,
    style: if block-style == auto { s } else { block-style }, weight: w, fill: fill))
})
