// gallery/plots.typ — graphs in data coordinates (family plots): one example per type of graph.
// Render: just gallery (theme screen) or typst compile --root . gallery/plots.typ out.png --input theme=bw
#import "../lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 5mm)

#let R(x, b) = 1 / calc.sqrt(calc.pow(1 - b * b, 2) + calc.pow(2 * x * b, 2))
#let cases = (
  ("plot: log y, legend, plot-vline, plot-point", plot(
    x: (min: 0, max: 3, ticks: 1, label: $beta$), y: (min: 0.1, max: 100, scale: "log", label: $R(beta)$),
    ..(0.01, 0.05, 0.1, 0.5).map(x => fn-series(b => R(x, b), n: 600, label: $xi = #num(100 * x) thin %$)),
    annotate: p => { plot-vline(p, 1); plot-point(p, 1, 50, label: $approx 1 slash (2 xi)$, anchor: "east") },
  )),
  ("time-plot: arrow axes (symbolic ticks), envelope-series, plot-dim", time-plot(
    x: (min: 0, max: 10, ticks: none, unit: none), y: (min: -1.2, max: 1.2, ticks: none, label: $u(t)$),
    fn-series(t => calc.exp(-0.2 * t) * calc.cos(t * 2 * calc.pi / 4 * 1rad), n: 300),
    envelope-series(t => calc.exp(-0.2 * t), style: "guide"),
    annotate: p => { plot-point(p, 4, calc.exp(-0.8), drop: "x"); plot-dim(p, 4, 8, 1.1, $T_D$) },
  )),
  ("plot-stack of time-plot (shared x, strips)", plot-stack(base: time-plot, size: "strip", x: (min: 0, max: 40, ticks: 5),
    arguments(y: (min: -1.2, max: 1.2, ticks: 1, label: $theta_1$), fn-series(t => calc.cos(calc.pi * t / 20) * calc.cos(2 * calc.pi * t), n: 1600), envelope-series(t => calc.cos(calc.pi * t / 20))),
    arguments(y: (min: -1.2, max: 1.2, ticks: 1, label: $theta_2$), fn-series(t => calc.sin(calc.pi * t / 20) * calc.sin(2 * calc.pi * t), n: 1600), envelope-series(t => calc.sin(calc.pi * t / 20))),
  )),
  ("transfer-plot: dB, poles clipped", transfer-plot(
    x: (min: 0, max: 2, ticks: 0.2, label: $beta$, unit: none), y: (min: -50, max: 50, ticks: 10, label: $H$),
    fn-series(b => (1 - b * b) / (b * b * (b * b - 3)), domain: (0.001, 2), n: 800),
  )),
  ("freq-plot log-log, grid both, plot-peak", freq-plot(log: true, grid: "both",
    x: (min: 10, max: 1000), y: (min: 1e-7, max: 1e-3, scale: "log", label: [amplitude], unit: [m]),
    fn-series(f => { let b = f / 50; 1e-5 * b * b / calc.sqrt(calc.pow(1 - b * b, 2) + calc.pow(0.1 * b, 2)) }, n: 400),
    annotate: p => plot-peak(p, 50, 1e-4, [50 Hz], at: (0.8, 0.3)),
  )),
  ("freq-plot: data-series, span-series, plot-band, plot-hline", freq-plot(log: true, size: "half",
    x: (min: 0.01, max: 100), y: (min: 0, max: 3, ticks: ((1, [A]), (2, [B]))),
    span-series(((0.05, 10, 2),), label: [bande]),
    data-series(csv(bytes("f,v\n0.02,0.4\n0.1,0.9\n1,1.6\n10,0.7\n50,0.3")), label: [relevé]),
    annotate: p => { plot-band(p, 0.5, 5, label: [zone], fill: "accent-5"); plot-hline(p, 1.6, label: [threshold]) },
  )),
  ("plot: piecewise profile, plot-area (balance of two areas)", plot(size: "half", legend: none, grid: none,
    x: (min: 0, max: 4, ticks: none, label: $x$), y: (min: 0, max: 3, ticks: ((2.5, $c_0$), (1, $c_m$)), label: $c$),
    data-series(((0, 2.5), (1, 2.5), (1, 0.1), (2.5, 1), (4, 1)), style: "stroke"),
    annotate: p => { plot-area(p, ((0, 1), (1, 1), (1, 2.5), (0, 2.5)), style: "accent-3", fill: ("zone", "accent-3")); plot-area(p, ((1, 1), (1, 0.1), (2.5, 1)), style: "accent-5", fill: ("zone", "accent-5"), label: [$A$], at: (1.5, 0.75)) },
  )),
  ("stem-plot: Fourier coefficients of a square wave", stem-plot(size: "half",
    x: (min: 0, max: 10, label: $n$, unit: none), y: (min: 0, max: 1.4, label: $|c_n|$),
    stem-series(range(1, 10).map(n => (n, if calc.odd(n) { 4 / (calc.pi * n) } else { 0 }))),
  )),
  ("plot-stack row: signal and its spectrum", plot-stack(dir: "row", size: "half",
    arguments(use: time-plot, x: (min: 0, max: 4, unit: [ms]), y: (min: 0, max: 4.5, label: $F$, unit: [N]),
      fn-series(t => if t <= 1 { 4 * calc.sin(calc.pi * t * 1rad) } else { 0 }, n: 200)),
    arguments(use: freq-plot, x: (min: 0, max: 2.6, unit: [kHz]), y: (min: 0, max: 3, label: $|X|$),
      fn-series(f => { let d = 1 - calc.pow(2 * f, 2); if calc.abs(d) < 1e-3 { 2.0 } else { 8 / calc.pi * calc.abs(calc.cos(calc.pi * f * 1rad) / d) } }, n: 300)),
  )),
  ("plot: parametric curve, equal axes, cross frame, mark-series, plot-label", plot(size: (4, 4), equal: true, frame: "cross",
    x: (min: -2, max: 1, ticks: none, label: $"Re"$), y: (min: -1.5, max: 1.5, ticks: none, label: $"Im"$),
    param-series(k => (-0.5, calc.sqrt(k)), 0, 1.5), param-series(k => (-0.5, -calc.sqrt(k)), 0, 1.5, style: "accent-1"),
    mark-series(((-1, 0), (0, 0)), mark: "cross"),
    annotate: p => plot-label(p, -0.5, 0, [$-1 slash 2$], anchor: "south-east", offset: (-0.08, 0.08)),
  )),
  ("fn-series: breaks (piecewise function with a jump)", plot(size: "half", legend: none,
    x: (min: 0, max: 2, ticks: 0.5, label: $r$), y: (min: 0, max: 1.5, ticks: 0.5, label: $sigma$),
    fn-series(x => if x <= 1 { 0.2 + 0.3 * x } else { 1.6 - 0.4 * x }, breaks: (1,)),
    annotate: p => plot-vline(p, 1))),
)

#grid(columns: 2, column-gutter: 1.2cm, row-gutter: 0.8cm,
  ..cases.map(((name, body)) => stack(spacing: 2mm, cetz.canvas(body), text(size: 0.8em, raw(name)))))
