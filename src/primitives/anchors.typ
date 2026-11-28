// src/primitives/anchors.typ — internal helpers: anchor and offset of a label put on one side of a point
// (re-exported by common.typ).

// Anchor of a label placed beyond a point in the direction (dx, dy): "west" for (1, 0), "south-west"
// for (1, 1)… (8 directions, threshold 0.38 on the unit components).
#let _anchor-beyond(dx, dy) = {
  let h = if dx > 0.38 { "west" } else if dx < -0.38 { "east" } else { none }
  let v = if dy > 0.38 { "south" } else if dy < -0.38 { "north" } else { none }
  if h == none and v == none { "center" } else if h == none { v } else if v == none { h } else { v + "-" + h }
}

// Offset that moves a label with this anchor away from its point by d ("south-west" → up and right).
#let _away(anchor, d) = ((if "west" in anchor { d } else if "east" in anchor { -d } else { 0 }), (if "south" in anchor { d } else if "north" in anchor { -d } else { 0 }))
