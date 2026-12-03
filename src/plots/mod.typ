// src/plots/mod.typ — graphs described in data coordinates (entry point of the family).
// Documents only call these bricks (plot, the specialised plots, the series and the annotations):
// the engine (scale, coords, frame, legend) can be replaced without touching them.
#import "format.typ": num, db
#import "coords.typ": plot-pt, plot-x, plot-y
#import "series.typ": fn-series, param-series, envelope-series, data-series
#import "series-marks.typ": stem-series, span-series, mark-series
#import "plot.typ": plot
#import "presets.typ": time-plot, freq-plot, transfer-plot, stem-plot
#import "stack.typ": plot-stack
#import "annotations.typ": plot-point, plot-peak, plot-vline, plot-hline
#import "annotations-extra.typ": plot-label, plot-dim, plot-band, plot-area
