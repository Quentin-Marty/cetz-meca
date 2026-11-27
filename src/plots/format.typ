// src/plots/format.typ — numbers of the plots: num (French format) and db.
#import "../themes/mod.typ": *

// French number: decimal comma, true minus sign, thin space for thousands from 10 000.
// brick: num | family: plots
// sig: num(v, digits: 4)
// anchors: -
// uses: -
// variants: rounded to `digits` decimals, trailing zeros removed ; content in math font
// alias: nombre, virgule décimale, format des nombres, number, decimal comma, number format
// ex: tag((0, 0), $xi = #num(0.05)$)
#let num(v, digits: 4) = {
  let r = calc.round(float(v), digits: digits)
  let s = if calc.fract(r) == 0 and calc.abs(r) < 1e15 { str(int(calc.abs(r))) } else { str(calc.abs(r)) }
  let (ip, fp) = if "." in s { s.split(".") } else { (s, none) }
  if ip.len() > 4 {
    let g = ip.clusters().rev().chunks(3).map(c => c.rev().join()).rev()
    ip = g.join(sym.space.thin)
  }
  let t = (if r < 0 { "−" } else { "" }) + ip + (if fp == none { "" } else { "," + fp })
  $#t$
}

// brick: db | family: plots
// sig: db(v)
// anchors: -
// uses: -
// variants: 20 log10 |v| (none for 0) ; a dB axis (scale: "db") already converts, db serves labels and computed values
// alias: décibel, dB, gain en dB, conversion dB, decibel
// ex: tag((0, 0), [#num(db(0.5), digits: 1) dB])
#let db(v) = if v == 0 { none } else { 20 * calc.log(calc.abs(v)) }
