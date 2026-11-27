// src/plots/presets.typ — specialised plots: thin presets of `plot` (defaults only, no drawing of their own).
#import "../themes/mod.typ": *
#import "plot.typ": plot

// Named defaults under the user's arguments; axis dictionaries are merged key by key.
#let _preset(args, defaults) = {
  let named = args.named()
  for (k, v) in defaults {
    if k in ("x", "y") and k in named {
      let u = named.at(k)
      named.insert(k, v + if type(u) == array { (min: u.at(0), max: u.at(1)) } else { u })
    } else if k not in named { named.insert(k, v) }
  }
  arguments(..args.pos(), ..named)
}

// brick: time-plot | family: plots
// sig: time-plot(..series, x: (min:, max:), y: …, …plot options)
// anchors: same as plot
// uses: plot
// variants: time record or time response: x = $t$ (s) by default, curves "normal" (dense oscillations) ; unit: none for a dimensionless time
// alias: graphe temporel, enregistrement temporel, signal temporel, réponse temporelle, oscillogramme, chronogramme, time record, time signal, time response
// ex: time-plot(x: (min: 0, max: 5), y: (min: -1, max: 1), fn-series(t => calc.sin(6 * t)))
#let time-plot(..args) = plot(.._preset(args, (x: (label: $t$, unit: [s]), weight: "normal")))

// brick: freq-plot | family: plots
// sig: freq-plot(..series, log: false, x: (min:, max:), y: …, …plot options)
// anchors: same as plot
// uses: plot
// variants: spectrum, PSD, frequency response: x = $f$ (Hz) by default, log = logarithmic frequency axis
// alias: graphe fréquentiel, spectre, densité spectrale, DSP, réponse en fréquence, FRF, valeurs singulières, spectrum, PSD, frequency response
// ex: freq-plot(log: true, x: (min: 1, max: 100), y: (min: 0, max: 2), fn-series(f => 1 / (1 + calc.pow(f / 10, 2))))
#let freq-plot(log: false, ..args) = plot(.._preset(args, (x: (label: $f$, unit: [Hz]) + if log { (scale: "log") } else { (:) })))

// brick: transfer-plot | family: plots
// sig: transfer-plot(..series, log: false, x: (min:, max:), y: (min: dB, max: dB), …plot options)
// anchors: same as plot
// uses: freq-plot
// variants: transfer function modulus in dB: the series return |H| (or H), the y axis shows 20 log10 |H| ; y min/max in dB ; log = log frequency axis
// alias: fonction de transfert, gain en dB, module, diagramme de gain, diagramme de Bode, Bode, transfer function, gain, magnitude, dB, Bode plot
// ex: transfer-plot(log: true, x: (min: 0.1, max: 10), y: (min: -40, max: 20), fn-series(f => 1 / calc.abs(1 - f * f + 0.1)))
#let transfer-plot(log: false, ..args) = freq-plot(log: log, .._preset(args, (y: (scale: "db", unit: [dB]),)))

// brick: stem-plot | family: plots
// sig: stem-plot(..series, x: (min:, max:), y: …, …plot options)
// anchors: same as plot
// uses: plot
// variants: line spectrum or Fourier coefficients: integer ticks on x by default ; series = stem-series (amplitude, phase…)
// alias: spectre de raies, coefficients de Fourier, harmoniques, diagramme en bâtons, line spectrum, Fourier coefficients, harmonics
// ex: stem-plot(x: (min: 0, max: 6, label: $n$), y: (min: 0, max: 1), stem-series(range(1, 6).map(n => (n, 1 / n))))
#let stem-plot(..args) = plot(.._preset(args, (x: (ticks: 1),)))
