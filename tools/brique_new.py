#!/usr/bin/env python3
"""Skeleton of a new brick: file with its normalised comment, export, gallery entry.

  brique_new.py <family> <name> [--base primitives|linear-element|plot]

- creates src/<family>/<name>.typ (TODO fields: `just lint` fails until they are filled);
- exports it from src/<family>/mod.typ; a new family also gets its mod.typ, its import in lib.typ
  and its place in ORDER (tools/briques.py);
- adds an entry to gallery/catalogue.typ (gallery/plots.typ for the plots family).
The procedure and the contracts of the bases are in docs/BRICK.md.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

HEAD = '''// src/{family}/{name}.typ — {name}.
#import "../themes/mod.typ": *
#import "@preview/cetz:0.5.2"
'''

TEMPLATES = {
    # a concept of its own, drawn with primitives
    "primitives": HEAD + '''#import "../primitives/common.typ": _xy, _group
#import "../primitives/trace.typ": trace
#import "../primitives/tag.typ": tag

// brick: {name} | family: {family}
// sig: {name}(p, l: 1, label: none, style: "stroke", weight: "normal", id: none)
// anchors: start, end
// uses: trace, tag
// variants: TODO what each option changes
// alias: TODO mots français, TODO English words
// ex: {name}((0, 0), label: $x$)
#let {name}(p, l: 1, label: none, style: "stroke", weight: "normal", id: none) = {{
  let (x, y) = _xy(p, "{name}")
  trace((x, y), (x + l, y), style: style, weight: weight)
  if label != none {{ tag((x + l / 2, y), label, anchor: "south", offset: (0, 0.08)) }}
  _group(id, (start: (x, y), end: (x + l, y)), ())
}}
''',
    # same implementation as spring, damper…: only the body between the leads is drawn here
    "linear-element": HEAD + '''#import "../elements/linear.typ": linear-element
#import "../primitives/trace.typ": trace

// brick: {name} | family: {family}
// sig: {name}(a, b|l, len: 0.5, h: 0.22, label: none, side: 1, gap: 0.08, style: "stroke", weight: "normal", id: none)
// anchors: start, end, center
// uses: linear-element, trace
// variants: any direction ; b = point or horizontal length ; TODO what the body shows
// alias: TODO mots français, TODO English words
// ex: {name}((0, 0), 2, label: $x$)
#let {name}(a, b, len: 0.5, h: 0.22, ..args) = linear-element(a, b, h: h, ..args, (at, L, h, s, w) => {{
  let k = calc.min(len, calc.max(L - 0.3, 0.5 * L)) / 2  // body half-length, leads of 0.15 at least
  let (s0, s1) = (L / 2 - k, L / 2 + k)
  (span: (s0, s1), draw: trace(at(s0, h), at(s1, h), at(s1, -h), at(s0, -h), close: true, style: s, weight: w))
}})
''',
    # a graph with its own defaults: no drawing of its own
    "plot": HEAD + '''#import "plot.typ": plot
#import "presets.typ": _preset

// brick: {name} | family: {family}
// sig: {name}(..series, x: (min:, max:), y: …, …plot options)
// anchors: same as plot
// uses: plot
// variants: TODO which graph, which defaults
// alias: TODO mots français, TODO English words
// ex: {name}(x: (min: 0, max: 1), y: (min: 0, max: 1), fn-series(x => x))
#let {name}(..args) = plot(.._preset(args, (x: (label: $x$),)))
''',
}


def main():
    args = sys.argv[1:]
    base = "primitives"
    if "--base" in args:
        i = args.index("--base")
        base = args[i + 1]
        del args[i:i + 2]
    if len(args) != 2 or base not in TEMPLATES:
        sys.exit(__doc__)
    family, name = args
    if not re.fullmatch(r"[a-z][a-z0-9-]*", family) or not re.fullmatch(r"[a-z][a-z0-9-]*", name):
        sys.exit("family and name: lowercase words joined by '-'")
    fdir = ROOT / "src" / family
    f = fdir / f"{name}.typ"
    if f.exists():
        sys.exit(f"{f.relative_to(ROOT)} exists already")
    if base == "plot" and family != "plots":
        sys.exit("a plot preset belongs to the plots family")
    if not fdir.exists():  # new family: mod.typ, lib.typ, ORDER
        fdir.mkdir(parents=True)
        (fdir / "mod.typ").write_text(f"// src/{family}/mod.typ — TODO one line: what this family holds (entry point of the family).\n", encoding="utf-8")
        lib = ROOT / "lib.typ"
        lib.write_text(lib.read_text(encoding="utf-8").replace('#import "src/assemblies/mod.typ": *', f'#import "src/{family}/mod.typ": *\n#import "src/assemblies/mod.typ": *'), encoding="utf-8")
        br = ROOT / "tools" / "briques.py"
        br.write_text(br.read_text(encoding="utf-8").replace('"blocks", "assemblies"', f'"blocks", "{family}", "assemblies"'), encoding="utf-8")
        print(f"new family {family}: src/{family}/mod.typ (fill its header), lib.typ, ORDER")
    f.write_text(TEMPLATES[base].format(family=family, name=name), encoding="utf-8")
    mod = fdir / "mod.typ"
    mod.write_text(mod.read_text(encoding="utf-8").rstrip("\n") + f'\n#import "{name}.typ": {name}\n', encoding="utf-8")
    ex = re.search(r"^// ex: (.*)$", f.read_text(encoding="utf-8"), re.M).group(1)
    gal = ROOT / "gallery" / ("plots.typ" if family == "plots" else "catalogue.typ")
    code = gal.read_text(encoding="utf-8")
    entry = f'  ("{name}", {ex}),\n' if family == "plots" else f'  ("{name}", {{ {ex} }}),\n'
    end = code.index("\n)\n", code.index("#let cases")) + 1
    gal.write_text(code[:end] + entry + code[end:], encoding="utf-8")
    print(f"created {f.relative_to(ROOT)} (base: {base}), exported by {mod.relative_to(ROOT)}, entry in {gal.relative_to(ROOT)}")
    print("next: draw, fill the TODO fields, then `just check` (docs/BRICK.md)")


if __name__ == "__main__":
    main()
