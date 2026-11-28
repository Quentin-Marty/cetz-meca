// src/graphs/triad.typ — triad.
#import "../themes/mod.typ": *
#import "../primitives/common.typ": _xy
#import "axes.typ": axis
#import "normal-axis.typ": normal-axis

// brick: triad | family: graphs
// sig: triad(o, angles: (0deg, 90deg), l: 1, labels: (), anchors: (), normal: none, gap: 0.08, style: "stroke", weight: "normal")
// anchors: -
// uses: axis, normal-axis
// variants: one vector per angle from o ; l = common length or one per vector (foreshortened axis of a 3D view) ; labels and anchors (auto = beyond the tip) in the order of the angles ; normal = (label: …, dir: "out"|"in", anchor: "east", r: 0.1) → third vector normal to the figure at o (normal-axis)
// alias: trièdre, base, vecteurs de base, repère oblique, repère 3D, repère cylindrique, base locale, base polaire, axe normal à la figure, triad, basis vectors, local frame, polar basis
// ex: triad((0, 0), angles: (210deg, 0deg, 90deg), l: (0.7, 1, 1), labels: ($e_1$, $e_2$, $e_3$)); triad((3, 0), labels: ($e_1$, $e_2$), normal: (label: $e_3$))
#let triad(o, angles: (0deg, 90deg), l: 1, labels: (), anchors: (), normal: none, gap: 0.08, style: "stroke", weight: "normal") = {
  let (x, y) = _xy(o, "triad")
  if type(l) == array and l.len() != angles.len() {
    panic("cetz-meca triad: l has " + str(l.len()) + " lengths for " + str(angles.len()) + " angles.")
  }
  for (k, arg) in ((labels, "labels"), (anchors, "anchors")) {
    if k.len() > angles.len() { panic("cetz-meca triad: " + arg + " has " + str(k.len()) + " entries for " + str(angles.len()) + " angles.") }
  }
  for (i, a) in angles.enumerate() {
    let r = if type(l) == array { l.at(i) } else { l }
    axis((x, y), (x + r * calc.cos(a), y + r * calc.sin(a)), label: labels.at(i, default: none), anchor: anchors.at(i, default: auto), gap: gap, style: style, weight: weight)
  }
  if normal != none {
    if type(normal) != dictionary { panic("cetz-meca triad: normal expects a dictionary (label: …, dir: \"out\"|\"in\", anchor: …, r: …), got " + repr(normal) + ".") }
    normal-axis((x, y), ..normal, style: style, weight: weight)
  }
}
