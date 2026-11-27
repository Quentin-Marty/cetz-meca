// src/themes/styles.typ — style accessors (ink, pen, tint…) and custom theme (set-theme).
#import "@preview/cetz:0.5.2"
#import "palettes.typ": theme, default-weights

// Custom theme for the rest of the canvas: set-theme(my-theme) (a dictionary as described above,
// e.g. themes.screen + (accent-2: (c: red, dash: none))).
// brick: set-theme | family: themes
// sig: set-theme(t)
// anchors: -
// uses: -
// variants: custom theme for the rest of the canvas (dictionary of styles, see the header of src/themes/palettes.typ)
// alias: thème personnalisé, couleurs, palette, custom theme, palette
// ex: set-theme(themes.screen + (accent-2: (c: red, dash: none)))
#let set-theme(t) = cetz.draw.set-ctx(ctx => { ctx.insert("cetz-meca-theme", t); ctx })
// Theme in force in a CeTZ context (used by the primitives).
#let _theme(ctx) = ctx.at("cetz-meca-theme", default: theme)

// Entry of a style in a theme; a clear error for an unknown style (never a silent fallback).
#let _not-styles = ("cycle", "weights", "paper", "flat-tint", "text-paint")
#let _style(style, theme) = {
  if type(style) != str or style in _not-styles or style not in theme {
    let names = theme.keys().filter(k => k not in _not-styles)
    panic("cetz-meca: unknown style " + repr(style) + ". Styles of the theme: " + names.join(", ")
      + ". A physical meaning is a local alias in the document, e.g. #let load = \"accent-2\".")
  }
  theme.at(style)
}

// Colour of a style (for fill, text(fill: …)).
// brick: ink | family: themes
// sig: ink(style, theme: theme)
// anchors: -
// uses: -
// variants: colour of a style, for text(fill: …) outside the bricks
// alias: couleur, teinte, colour, color
// ex: tag((0, 0), text(fill: ink("accent-2"))[F])
#let ink(style, theme: theme) = _style(style, theme).c

// Stroke of a style: stroke: pen("accent-2", "thick").
// `dash` forces a pattern ("dashed", "dotted") only when MEANING requires it (e.g. a rest
// position), never for looks.
// brick: pen | family: themes
// sig: pen(style, weight, dash: auto, theme: theme)
// anchors: -
// uses: -
// variants: stroke dictionary of a style
// alias: trait, épaisseur, stroke, line style
// ex: tag((0, 0), box(stroke: pen("accent-2", "thick"), inset: 2pt)[F])
#let pen(style, weight, dash: auto, theme: theme) = {
  let r = _style(style, theme)
  let ws = theme.at("weights", default: default-weights)
  if type(weight) != str or weight not in ws {
    panic("cetz-meca: unknown weight " + repr(weight) + ". Weights: " + ws.keys().join(", ") + ".")
  }
  (paint: r.c, thickness: ws.at(weight), dash: if dash == auto { r.dash } else { dash })
}

// Light fill of a style (highlighted area or element): fill: tint("accent-5").
// brick: tint | family: themes
// sig: tint(style, theme: theme)
// anchors: -
// uses: ink
// variants: light fill of a style (flat grey in black and white)
// alias: aplat, remplissage, fill, background
// ex: tag((0, 0), box(fill: tint("accent-5"), inset: 2pt)[zone])
#let tint(style, theme: theme) = {
  let flat = theme.at("flat-tint", default: none)
  if flat != none { flat } else { ink(style, theme: theme).lighten(72%) }
}

// Plain background (hides what is behind, e.g. faces in perspective).
// brick: paper-of | family: themes
// sig: paper-of(theme)
// anchors: -
// uses: -
// variants: background colour of a theme (default white)
// alias: fond, papier, background
// ex: tag((0, 0), box(fill: paper-of(theme), inset: 2pt)[x])
#let paper-of(theme) = theme.at("paper", default: white)
#let paper = paper-of(theme)

// Cyclic style no. k (k >= 0), for "one colour per element".
#let _series = ("accent-9", "accent-10", "accent-5", "accent-11")
// brick: series | family: themes
// sig: series(k)
// anchors: -
// uses: -
// variants: cyclic accent no. k (one colour per element)
// alias: série, couleur par élément, cycle, series, palette
// ex: trace((0, 0), (1, 0), style: series(2))
#let series(k) = _series.at(calc.rem(k, 4))

