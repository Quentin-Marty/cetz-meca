// src/themes/series.typ — series (one style per element, cycling through four accents).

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

