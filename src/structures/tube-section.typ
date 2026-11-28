// src/structures/tube-section.typ — tube-section.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy, _group
#import "../primitives/trace.typ": trace
#import "../primitives/tag.typ": tag
#import "../primitives/hatch.typ": hatch

// brick: tube-section | family: structures
// sig: tube-section(a, l, ri, re, angle: 45deg, spacing: 0.2, bore-ends: (true, true), label: none, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center, top, bore
// uses: hatch, trace, tag
// variants: longitudinal section of a hollow tube (inner radius ri, outer radius re, length l) whose axis starts at a and goes right ; both walls hatched (angle, spacing of hatch) ; bore-ends = (left, right): edge of the bore drawn at each end, false where another part hides it (tube fitted in a bore) ; label above the upper wall ; axis of revolution drawn apart (guide, dash "dash-dotted")
// alias: tube, tube creux, cylindre creux, palier, bague, alésage, bâti, frettage, coupe longitudinale, demi-coupe, hollow tube, sleeve, bushing, bore, longitudinal section, shrink fit
// ex: tube-section((0, 0), 2.4, 0.3, 0.6, label: [tube])
#let tube-section(a, l, ri, re, angle: 45deg, spacing: 0.2, bore-ends: (true, true), label: none, gap: 0.08, style: "stroke", weight: "normal", id: none) = {
  let (x, y) = _xy(a, "tube-section")
  if not (0 <= ri and ri < re) { panic("cetz-meca tube-section: expects 0 <= ri < re, got ri = " + repr(ri) + ", re = " + repr(re) + ".") }
  if not (type(bore-ends) == array and bore-ends.len() == 2 and bore-ends.all(b => type(b) == bool)) {
    panic("cetz-meca tube-section: bore-ends expects (bool, bool) for (left, right), got " + repr(bore-ends) + ".")
  }
  for s in (1, -1) {
    hatch((x, y + s * ri), (x + l, y + s * re), angle: angle, spacing: spacing, style: style)
    trace((x, y + s * ri), (x + l, y + s * ri), (x + l, y + s * re), (x, y + s * re), close: true, style: style, weight: weight)
  }
  for (k, xe) in ((0, x), (1, x + l)) {
    if bore-ends.at(k) and ri > 0 { trace((xe, y - ri), (xe, y + ri), style: style, weight: weight) }
  }
  if label != none { tag((x + l / 2, y + re), label, anchor: "south", offset: (0, gap)) }
  _group(id, (start: (x, y), end: (x + l, y), center: (x + l / 2, y), top: (x + l / 2, y + re), bore: (x + l / 2, y + ri)), ())
}
