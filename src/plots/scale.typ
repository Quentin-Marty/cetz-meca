// src/plots/scale.typ — plot engine: axis scales (lin, log, dB), ticks, French number format.
// Internal (`_`). Documents never call the `_` helpers: they only talk to `plot`.
#import "../themes/mod.typ": *
#import "format.typ": num

#let _sizes = (full: (11, 5), half: (5, 3.6), strip: (11, 2.4), square: (5, 5), icon: (3.6, 1.6))

#let _bad(v) = type(v) not in (int, float) or v != v or calc.abs(v) == calc.inf

// Axis dictionary with its defaults ((min, max) accepted as a shorthand).
#let _axis(spec) = {
  let s = if type(spec) == array { (min: spec.at(0), max: spec.at(1)) } else { spec }
  let a = (scale: "lin", ticks: auto, minor: auto, label: none, unit: none, format: auto, labels: true) + s
  if a.scale not in ("lin", "log", "db") { panic("cetz-meca plot: axis scale = " + repr(a.scale) + " is not one of \"lin\", \"log\", \"db\".") }
  if "min" in a and "max" in a {
    if a.min >= a.max { panic("cetz-meca plot: axis min (" + repr(a.min) + ") must be smaller than max (" + repr(a.max) + ").") }
    if a.scale == "log" and a.min <= 0 { panic("cetz-meca plot: a log axis needs min > 0, got " + repr(a.min) + ".") }
  } else if a.scale != "lin" { panic("cetz-meca plot: a " + a.scale + " axis needs min and max (the automatic range is for linear axes only).") }
  a
}

// Data value → display coordinate (lin: v ; log: log10 v ; db: 20 log10 |v|) ; none when undefined.
#let _disp(ax, v) = {
  if _bad(v) { return none }
  if ax.scale == "log" { if v <= 0 { none } else { calc.log(v) } } else if ax.scale == "db" {
    if v == 0 { none } else { 20 * calc.log(calc.abs(v)) }
  } else { v }
}
// Display coordinate → data value (inverse of _disp, magnitude for dB).
#let _data(ax, a) = if ax.scale == "log" { calc.pow(10.0, a) } else if ax.scale == "db" { calc.pow(10.0, a / 20) } else { a }
// Display range of an axis (min and max of a dB axis are given in dB).
#let _range(ax) = if ax.scale == "log" { (calc.log(ax.min), calc.log(ax.max)) } else { (ax.min, ax.max) }

#let _nice(span, target) = {
  let raw = span / calc.max(target, 1)
  let b = calc.pow(10.0, calc.floor(calc.log(raw)))
  let m = raw / b
  (if m < 1.5 { 1 } else if m < 3.5 { 2 } else if m < 7.5 { 5 } else { 10 }) * b
}
#let _steps(a0, a1, st) = range(calc.ceil(a0 / st - 1e-6), calc.floor(a1 / st + 1e-6) + 1).map(k => calc.round(k * st, digits: 9))

// Major ticks: ((display coordinate, label or none), …) ; minor: (display coordinate, …). len = axis length (cm).
#let _ticks(ax, len) = {
  let (a0, a1) = _range(ax)
  let t = ax.ticks
  let fmt = if ax.format == auto { num } else { ax.format }
  let major = if t == none { () } else if type(t) == array {
    // explicit values are in axis units: data value on a log axis, dB on a dB axis
    let pos(v) = _disp((scale: if ax.scale == "log" { "log" } else { "lin" }), v)
    t.map(e => if type(e) == array { (pos(e.at(0)), e.at(1)) } else { (pos(e), fmt(e)) })
  } else if ax.scale == "log" {
    let st = if t == auto { calc.max(1, calc.ceil((a1 - a0) / (len / 0.9))) } else { t }
    let es = _steps(a0, a1, st).map(e => int(calc.round(e)))
    let plain = ax.format == auto and es.all(e => e >= -2 and e <= 3)
    es.map(e => (e, if ax.format != auto { fmt(calc.pow(10.0, e)) } else if plain { num(calc.pow(10.0, e)) } else { $10^(#e)$ }))
  } else {
    let st = if t == auto { _nice(a1 - a0, len / 1.8) } else { t }
    _steps(a0, a1, st).map(v => (v, fmt(v)))
  }
  if not ax.labels { major = major.map(((a, l)) => (a, none)) }
  let minor = if ax.minor == none { () } else if ax.scale == "log" and ax.minor == auto {
    range(calc.floor(a0), calc.ceil(a1)).map(d => range(2, 10).map(m => d + calc.log(m))).flatten().filter(a => a > a0 and a < a1)
  } else if ax.minor != auto { _steps(a0, a1, ax.minor) } else { () }
  (major.filter(((a, l)) => a != none and a >= a0 - 1e-9 and a <= a1 + 1e-9), minor)
}

// Axis title "label (unit)".
#let _title(ax) = if ax.label == none and ax.unit == none { none } else if ax.unit == none { ax.label } else if ax.label == none { ax.unit } else [#ax.label (#ax.unit)]
