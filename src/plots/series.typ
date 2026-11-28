// src/plots/series.typ — line series of a plot: fn-series, param-series, envelope-series, data-series.
// A series is data only: `plot` gives it its style (theme cycle), transforms, clips and draws it.
// Line series carry `paths: p => ((data point | none, …), …)`; `none` breaks the line.
#import "../themes/mod.typ": *
#import "scale.typ": _disp, _data

#let _line(paths, style, weight, dash, label, from, jumps) = (kind: "line", paths: paths, style: style, weight: weight, dash: dash, label: label, from: from, jumps: jumps)

// Abscissas sampled uniformly in display coordinates (log-uniform on a log axis).
#let _xs(p, domain, n) = {
  let (d0, d1) = if domain == auto { (p.xa.min, p.xa.max) } else { domain }
  let (a0, a1) = (_disp(p.xa, d0), _disp(p.xa, d1))
  range(n + 1).map(k => _data(p.xa, a0 + (a1 - a0) * k / n))
}

// brick: fn-series | family: plots
// sig: fn-series(f, domain: auto, breaks: (), n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1)
// anchors: -
// uses: -
// variants: y = f(x) ; f may return none (break) ; domain = (x0, x1), default the whole x axis ; breaks = abscissas of jumps (piecewise function, interface): the curve is cut there and each side sampled up to its one-sided limit ; poles break the curve by themselves ; style auto = theme cycle ; from = step of appearance
// alias: courbe, fonction, série, tracé de fonction, y = f(x), fonction par morceaux, discontinuité, saut, function series, curve, line plot, piecewise, jump
// ex: plot(x: (min: 0, max: 6), y: (min: -1, max: 1), fn-series(calc.sin)); plot(x: (min: 0, max: 2), y: (min: 0, max: 2), fn-series(x => if x < 1 { x } else { 2 - x / 2 }, breaks: (1,)))
#let fn-series(f, domain: auto, breaks: (), n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1) = _line(
  p => {
    let (d0, d1) = if domain == auto { (p.xa.min, p.xa.max) } else { domain }
    let cuts = (d0, ..breaks.filter(b => d0 < b and b < d1).sorted(), d1)
    let eps = 1e-9 * calc.abs(d1 - d0)
    range(cuts.len() - 1).map(i => {
      let (lo, hi) = (cuts.at(i) + if i > 0 { eps } else { 0 }, cuts.at(i + 1) - if i < cuts.len() - 2 { eps } else { 0 })
      _xs(p, (lo, hi), calc.max(2, int(n * (hi - lo) / (d1 - d0)))).map(x => (x, f(x)))
    })
  }, style, weight, dash, label, from, true)

// brick: param-series | family: plots
// sig: param-series(f, t0, t1, n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1)
// anchors: -
// uses: -
// variants: parametric curve f(t) = (x, y), t from t0 to t1 (root locus, Nyquist, Black, closed curves)
// alias: courbe paramétrée, lieu, trajectoire, paramétrique, parametric curve, locus
// ex: plot(x: (min: -1, max: 1), y: (min: -1, max: 1), equal: true, param-series(t => (calc.cos(t), calc.sin(t)), 0, 2 * calc.pi))
#let param-series(f, t0, t1, n: 200, style: auto, weight: auto, dash: auto, label: none, from: 1) = _line(
  p => (range(n + 1).map(k => f(t0 + (t1 - t0) * k / n)),), style, weight, dash, label, from, false)

// brick: envelope-series | family: plots
// sig: envelope-series(env, domain: auto, n: 200, style: auto, weight: "normal", dash: "dashed", label: none, from: 1)
// anchors: -
// uses: -
// variants: draws +env and −env (dashed: a bound) ; the signal itself is a separate fn-series
// alias: enveloppe, battement, décroissance exponentielle, borne, envelope, decay, beat
// ex: plot(x: (min: 0, max: 5), y: (min: -1, max: 1), envelope-series(t => calc.exp(-t / 2)))
#let envelope-series(env, domain: auto, n: 200, style: auto, weight: "normal", dash: "dashed", label: none, from: 1) = _line(
  p => { let xs = _xs(p, domain, n); (xs.map(x => (x, env(x))), xs.map(x => { let e = env(x); (x, if e == none { none } else { -e }) })) },
  style, weight, dash, label, from, true)

#let _cell(c) = if type(c) == str { let t = c.trim().replace(",", "."); if t == "" { none } else { float(t) } } else { c }
#let _is-num(c) = type(c) in (int, float) or (type(c) == str and c.trim().match(regex("^[-+]?[0-9]*[.,]?[0-9]+([eE][-+]?[0-9]+)?$")) != none)

// brick: data-series | family: plots
// sig: data-series(rows, x: 0, y: 1, header: auto, style: auto, weight: "normal", dash: auto, label: none, from: 1)
// anchors: -
// uses: -
// variants: points ((x, y), …) or rows of csv("data/<id>.csv") (strings, decimal point or comma) ; x, y = column indices ; header auto = first row skipped if not numeric ; empty cell = break
// alias: relevé, données, points mesurés, fichier csv, mesures, data, measured points, csv
// ex: plot(x: (min: 0, max: 2), y: (min: 0, max: 4), data-series(((0, 0), (1, 1), (2, 4))))
#let data-series(rows, x: 0, y: 1, header: auto, style: auto, weight: "normal", dash: auto, label: none, from: 1) = {
  let skip = if header == auto { rows.len() > 0 and not _is-num(rows.at(0).at(x)) } else { header }
  let pts = rows.slice(if skip { 1 } else { 0 }).map(r => { let (u, v) = (_cell(r.at(x)), _cell(r.at(y))); if u == none or v == none { none } else { (u, v) } })
  _line(p => (pts,), style, weight, dash, label, from, false)
}
