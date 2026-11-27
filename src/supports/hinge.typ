// src/supports/hinge.typ — hinge, beam-cut.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
#import "../primitives/markers.typ": node
#import "../primitives/zigzag.typ": zigzag

// brick: hinge | family: supports
// sig: hinge(p, r: 0.07, style: "stroke", outline: "thin")
// anchors: -
// uses: node
// variants: outline=none (plain dot)
// alias: articulation, pivot, liaison pivot, rotule, point de fixation, hinge, pin joint
// ex: hinge((0, 0))
#let hinge(p, r: 0.07, style: "stroke", outline: "thin") = node(p, r: r, style: style, outline: outline)

// brick: beam-cut | family: supports
// sig: beam-cut(a, b, h: 0.1, style: "stroke", weight: "thin")
// anchors: -
// uses: zigzag
// variants: a, b = ends of the cut line, across the beam
// alias: coupure, poutre coupée, trait de coupe, section coupée, break line, cut
// ex: beam-cut((2.7, -0.35), (2.7, 0.35))
#let beam-cut(a, b, h: 0.1, style: "stroke", weight: "thin") = zigzag(a, b, n: 1, h: h, style: style, weight: weight)
