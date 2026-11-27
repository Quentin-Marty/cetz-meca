// src/plots/annotations-extra.typ — more annotations in data coordinates: plot-label, plot-dim, plot-band.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/tag.typ": tag
#import "../primitives/shapes.typ": rectangle
#import "../dimensions/dimension.typ": dimension
#import "coords.typ": plot-pt, plot-x

// brick: plot-label | family: plots
// sig: plot-label(p, x, y, body, anchor: "center", offset: (0, 0), style: none, size: none)
// anchors: -
// uses: tag, plot-pt
// variants: text placed at a data point (curve name, regime, value) ; offset in cm
// alias: étiquette, texte sur le graphe, nom de courbe, annotation, label, text, curve name
// ex: plot(annotate: p => plot-label(p, 0.5, 0.5, [zone], style: "accent-3"))
#let plot-label(p, x, y, body, anchor: "center", offset: (0, 0), style: none, size: none) = tag(plot-pt(p, x, y), body, anchor: anchor, offset: offset, style: style, size: size)

// brick: plot-dim | family: plots
// sig: plot-dim(p, x1, x2, y, label, scale: 0.6, ..dimension options)
// anchors: -
// uses: dimension, plot-pt
// variants: dimension between abscissas x1 and x2 at height y (data coordinates, y may be outside the frame): period T_0, pseudo-period T_D, window length
// alias: cote, période, pseudo-période, durée, écart, dimension, period, duration
// ex: plot(annotate: p => plot-dim(p, 0.2, 0.6, 0.9, $T$))
#let plot-dim(p, x1, x2, y, label, scale: 0.6, ..args) = dimension(plot-pt(p, x1, y), plot-pt(p, x2, y), label, scale: scale, ..args)

// brick: plot-band | family: plots
// sig: plot-band(p, x1, x2, label: none, style: "accent-5", weight: "normal", dash: auto, fill: none)
// anchors: -
// uses: rectangle, tag, plot-x
// variants: vertical zone x1 → x2 over the whole frame height, behind the curves, label above ; fill = style for a tint
// alias: zone, plage, bande de fréquences, domaine d'intérêt, intervalle, band, zone, range of interest
// ex: plot(annotate: p => plot-band(p, 0.3, 0.6, label: [zone]))
#let plot-band(p, x1, x2, label: none, style: "accent-5", weight: "normal", dash: auto, fill: none) = {
  let (a, b) = (plot-x(p, x1), plot-x(p, x2))
  cetz.draw.on-layer(-1, rectangle((a, p.o.at(1)), (b, p.o.at(1) + p.h), style: style, weight: weight, dash: dash, fill: fill))
  if label != none { tag(((a + b) / 2, p.o.at(1) + p.h + 0.08), label, style: style, anchor: "south") }
}
