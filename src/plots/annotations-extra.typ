// src/plots/annotations-extra.typ — more annotations in data coordinates: plot-label, plot-dim, plot-band, plot-area.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/tag.typ": tag
#import "../primitives/shapes.typ": rectangle
#import "../primitives/trace.typ": trace
#import "../dimensions/dimension.typ": dimension
#import "../primitives/common.typ": _xy, _add, _mul
#import "coords.typ": plot-pt, plot-x, _box, _clip-poly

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
// variants: vertical zone x1 → x2 over the whole frame height, behind the curves, label above ; fill = style for a tint, ("zone", style) when the zone must stay visible in black and white
// alias: zone, plage, bande de fréquences, domaine d'intérêt, intervalle, band, zone, range of interest
// ex: plot(annotate: p => plot-band(p, 0.3, 0.6, label: [zone]))
#let plot-band(p, x1, x2, label: none, style: "accent-5", weight: "normal", dash: auto, fill: none) = {
  let (a, b) = (plot-x(p, x1), plot-x(p, x2))
  cetz.draw.on-layer(-1, rectangle((a, p.o.at(1)), (b, p.o.at(1) + p.h), style: style, weight: weight, dash: dash, fill: fill))
  if label != none { tag(((a + b) / 2, p.o.at(1) + p.h + 0.08), label, style: style, anchor: "south") }
}

// brick: plot-area | family: plots
// sig: plot-area(p, pts, style: "accent-5", weight: none, fill: auto, label: none, at: auto, anchor: "center")
// anchors: -
// uses: trace, tag, plot-pt
// variants: closed polygon ((x, y), …) in data coordinates, tinted behind the curves (area under a curve, quantity of matter, balance of two areas) ; weight = outline (none: tint only) ; fill=auto (tint of the style) | ("zone", style) when the area itself is the message (still visible in black and white) ; clipped to the frame ; label at `at` (data point, auto = mean of the visible vertices)
// alias: aire, surface, zone colorée, région, remplissage, aire sous la courbe, bilan de matière, area, region, shaded area, fill between
// ex: plot(annotate: p => plot-area(p, ((0.2, 0), (0.5, 0.8), (0.8, 0)), label: [$A$]))
#let plot-area(p, pts, style: "accent-5", weight: none, fill: auto, label: none, at: auto, anchor: "center") = {
  if type(pts) != array or pts.len() < 3 { panic("cetz-meca plot-area: pts = at least 3 points (x, y), got " + repr(pts) + ".") }
  let cs = pts.map(q => {
    let (x, y) = _xy(q, "plot-area")
    let c = plot-pt(p, x, y)
    if c == none { panic("cetz-meca plot-area: the point " + repr(q) + " is undefined on these axes (log axis: x, y > 0).") }
    c
  })
  let poly = _clip-poly(cs, _box(p))
  let fill = if fill == auto { style } else { fill }
  if poly.len() >= 3 { cetz.draw.on-layer(-1, trace(..poly, style: style, weight: weight, close: true, fill: fill)) }
  if label != none and (at != auto or poly.len() >= 3) {
    let c = if at == auto { _mul(poly.fold((0, 0), _add), 1 / poly.len()) } else { plot-pt(p, .._xy(at, "plot-area (at)")) }
    tag(c, label, style: style, anchor: anchor, on: fill)
  }
}
