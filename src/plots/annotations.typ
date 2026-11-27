// src/plots/annotations.typ — annotations placed in data coordinates (inside `annotate: p => {…}`).
#import "../themes/mod.typ": *
#import "../primitives/trace.typ": trace
#import "../primitives/tag.typ": tag
#import "../primitives/guide.typ": guide
#import "../primitives/markers.typ": node
#import "coords.typ": plot-pt, plot-x, plot-y

// Offset of a label away from its point, following the anchor ("south-west" → up and right).
#let _away(anchor, d) = ((if "west" in anchor { d } else if "east" in anchor { -d } else { 0 }), (if "south" in anchor { d } else if "north" in anchor { -d } else { 0 }))

// brick: plot-point | family: plots
// sig: plot-point(p, x, y, label: none, anchor: "south-west", drop: none, r: 0.09, style: "accent-4", fill: true)
// anchors: -
// uses: node, tag, guide, plot-pt
// variants: marked point (x, y) and its label (anchor = side of the label) ; drop "x" | "y" | "both" = dotted lines down to the axes ; fill false = open circle
// alias: point remarquable, marqueur, point de fonctionnement, maximum, valeur lue, marked point, marker, readout
// ex: plot(annotate: p => plot-point(p, 0.5, 0.5, label: [A], drop: "both"))
#let plot-point(p, x, y, label: none, anchor: "south-west", drop: none, r: 0.09, style: "accent-4", fill: true) = {
  let c = plot-pt(p, x, y)
  if drop in ("x", "both") { guide(c, (c.at(0), p.base-y), dash: "dotted") }
  if drop in ("y", "both") { guide(c, (p.base-x, c.at(1)), dash: "dotted") }
  node(c, r: r, style: style, fill: fill, outline: if fill { none } else { "medium" })
  if label != none { tag(c, label, style: style, anchor: anchor, offset: _away(anchor, r + 0.05)) }
}

// brick: plot-peak | family: plots
// sig: plot-peak(p, x, y, label, at: (0.6, 0.5), r: 0.14, style: "accent-4")
// anchors: -
// uses: node, trace, tag, plot-pt
// variants: circled peak (or antiresonance) with a leader line to its label, placed at `at` (cm) from the point
// alias: pic, pic entouré, résonance, antirésonance, renvoi, peak, circled peak, callout
// ex: plot(annotate: p => plot-peak(p, 0.5, 0.8, [1,81 Hz]))
#let plot-peak(p, x, y, label, at: (0.6, 0.5), r: 0.14, style: "accent-4") = {
  let c = plot-pt(p, x, y)
  let (dx, dy) = at
  let d = calc.sqrt(dx * dx + dy * dy)
  let q = (c.at(0) + dx, c.at(1) + dy)
  node(c, r: r, style: style, fill: false, outline: "medium")
  trace((c.at(0) + r * dx / d, c.at(1) + r * dy / d), q, style: style, weight: "thin")
  let a = if calc.abs(dy) > 2 * calc.abs(dx) { if dy > 0 { "south" } else { "north" } } else if dx > 0 { "west" } else { "east" }
  tag(q, label, style: style, anchor: a, padding: 0.06)
}

// brick: plot-vline | family: plots
// sig: plot-vline(p, x, label: none, y0: none, y1: none, style: "guide", weight: "thin", dash: "dashed")
// anchors: -
// uses: guide, tag, plot-x, plot-y
// variants: vertical line at x across the frame (or from y0 to y1 in data), label above it (resonance ω_i, cut-off frequency)
// alias: ligne verticale, résonance, fréquence propre, repère vertical, vertical line, marker line
// ex: plot(annotate: p => plot-vline(p, 0.5, label: $omega_1$))
#let plot-vline(p, x, label: none, y0: none, y1: none, style: "guide", weight: "thin", dash: "dashed") = {
  let u = plot-x(p, x)
  let a = if y0 == none { p.o.at(1) } else { plot-y(p, y0) }
  let b = if y1 == none { p.o.at(1) + p.h } else { plot-y(p, y1) }
  guide((u, a), (u, b), style: style, weight: weight, dash: dash)
  if label != none { tag((u, b + 0.08), label, anchor: "south") }
}

// brick: plot-hline | family: plots
// sig: plot-hline(p, y, label: none, x0: none, x1: none, side: "east", style: "guide", weight: "thin", dash: "dashed")
// anchors: -
// uses: guide, tag, plot-x, plot-y
// variants: horizontal line at y across the frame (or from x0 to x1 in data) ; label at the end `side` ("east" right, "west" left, outside the line)
// alias: ligne horizontale, niveau, seuil, asymptote horizontale, valeur limite, horizontal line, level, threshold
// ex: plot(annotate: p => plot-hline(p, 0.5, label: [seuil]))
#let plot-hline(p, y, label: none, x0: none, x1: none, side: "east", style: "guide", weight: "thin", dash: "dashed") = {
  let v = plot-y(p, y)
  let a = if x0 == none { p.o.at(0) } else { plot-x(p, x0) }
  let b = if x1 == none { p.o.at(0) + p.w } else { plot-x(p, x1) }
  guide((a, v), (b, v), style: style, weight: weight, dash: dash)
  if label != none {
    if side == "east" { tag((b + 0.1, v), label, anchor: "west") } else { tag((a - 0.1, v), label, anchor: "east") }
  }
}
