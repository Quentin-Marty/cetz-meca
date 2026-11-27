// src/plots/legend.typ — legend of a plot (internal): column at the right of the frame, or inline.
#import "../themes/mod.typ": *
#import "../primitives/trace.typ": trace
#import "../primitives/tag.typ": tag
#import "../primitives/markers.typ": node, cross
#import "../primitives/shapes.typ": rectangle

// Sample of a series at (x, y), 0.6 wide.
#let _sample(s, r, x, y) = {
  if s.kind == "stem" {
    trace((x + 0.3, y - 0.18), (x + 0.3, y + 0.1), style: r.style, weight: r.weight)
    node((x + 0.3, y + 0.1), r: 0.06, style: r.style)
  } else if s.kind == "span" {
    rectangle((x, y - 0.12), (x + 0.6, y + 0.12), style: r.style, weight: r.weight, fill: r.style)
  } else if s.kind == "mark" {
    if s.mark == "cross" { cross((x + 0.3, y), style: r.style) } else { node((x + 0.3, y), r: 0.09, style: r.style, fill: s.mark != "ring", outline: if s.mark == "ring" { r.weight } else { none }) }
  } else { trace((x, y), (x + 0.6, y), style: r.style, weight: r.weight, dash: r.dash) }
}

// entries = ((series, resolved style, last canvas point or none), …) of the labelled series.
#let _legend(p, entries, mode, kind, step) = {
  let x = p.o.at(0) + p.w + if kind == "box" { 0.4 } else { 1.0 }
  for (i, (s, r, last)) in entries.enumerate() {
    reveal(step, s.from, if mode == "inline" {
      if last != none { tag(last, s.label, style: r.style, anchor: "west", offset: (0.1, 0), size: 0.85em) }
    } else {
      let y = p.o.at(1) + p.h - 0.2 - 0.55 * i
      _sample(s, r, x, y)
      tag((x + 0.75, y), s.label, anchor: "west", size: 0.85em)
    })
  }
}
