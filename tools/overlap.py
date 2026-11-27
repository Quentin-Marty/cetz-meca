#!/usr/bin/env python3
"""Labels drawn on a line, in the gallery (gallery/catalogue.typ and gallery/plots.typ, list `cases`).

Each case is rendered twice with the same geometry: once complete, once with every line and fill
transparent (labels only). A label whose box contains line pixels is reported. Fills count as
background (tints are white in both renders); solid markers count as lines. It does not see a label
on another label.

  overlap.py            report, exit 1 if a label touches a line
  overlap.py --keep     also keep the renders in build/overlap/ (full-<n>.png, text-<n>.png)
"""
import re
import subprocess
import sys
from pathlib import Path

import numpy as np
from PIL import Image
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "build" / "overlap"
PPI = 150
MIN_PIXELS = 12   # line pixels inside a label box above which the label is reported
PAD, DIL = 3, 1  # label box margin and label stroke dilation (px) ; DIL ≥ 1 (0 = dilate until stable)

SRC = '''#import "/lib.typ": *
#import "@preview/cetz:0.5.2"
#import "/gallery/catalogue.typ" as cat
#import "/gallery/plots.typ" as plt
#set page(width: auto, height: auto, margin: 3mm)
#let none-c = rgb(0, 0, 0, 0)
#let th = if sys.inputs.at("mode") == "text" {
  theme.pairs().map(((k, v)) => (k, if type(v) == dictionary and "c" in v { v + (c: none-c) } else { v })).to-dict() + (flat-tint: white, paper: white, text-paint: black)
} else { theme + (flat-tint: white, paper: white, text-paint: black) }
#(cat.cases + plt.cases).map(((n, b)) => cetz.canvas({ set-theme(th); b })).join(pagebreak())
'''


def names():
    out = []
    for f in ("catalogue.typ", "plots.typ"):
        code = (ROOT / "gallery" / f).read_text(encoding="utf-8")
        block = code[code.index("#let cases"):]
        out += re.findall(r'^\s*\("([^"]+)",', block, re.M)
    return out


def render(mode):
    d = OUT / mode
    d.mkdir(parents=True, exist_ok=True)
    for f in d.glob("*.png"):
        f.unlink()
    src = OUT / "overlap.typ"
    src.write_text(SRC, encoding="utf-8")
    r = subprocess.run(["typst", "compile", "--root", str(ROOT), "--input", f"mode={mode}", "--ppi", str(PPI),
                        str(src), str(d / "{0p}.png")], capture_output=True, text=True)
    if r.returncode:
        sys.exit(r.stderr)
    return sorted(d.glob("*.png"))


def main():
    full, text = render("full"), render("text")
    cases = names()
    if len(cases) != len(full):
        sys.exit(f"{len(full)} pages for {len(cases)} cases: a case name could not be read")
    hits = 0
    for name, a, b in zip(cases, full, text):
        A = np.asarray(Image.open(a).convert("L")) < 200
        B = np.asarray(Image.open(b).convert("L")) < 200
        if A.shape != B.shape:
            print(f"{name}: renders differ in size, skipped")
            continue
        lines = A & ~ndimage.binary_dilation(B, iterations=DIL)
        lab, _ = ndimage.label(ndimage.binary_dilation(B, iterations=4))
        for k, sl in enumerate(ndimage.find_objects(lab), 1):
            ys, xs = np.nonzero((lab[sl] == k) & B[sl])  # box of the label's own pixels + PAD
            sl = (slice(sl[0].start + ys.min() - PAD, sl[0].start + ys.max() + PAD + 1), slice(sl[1].start + xs.min() - PAD, sl[1].start + xs.max() + PAD + 1))
            n = int(lines[sl].sum())
            if n > MIN_PIXELS:
                hits += 1
                y, x = (sl[0].start + sl[0].stop) / 2 / PPI * 2.54, (sl[1].start + sl[1].stop) / 2 / PPI * 2.54
                print(f"label on a line: {name} — label at ({x:.1f}, {y:.1f}) cm from the top-left of the case, {n} px")
    print(f"{len(cases)} cases, {hits} label(s) on a line")
    sys.exit(1 if hits else 0)


if __name__ == "__main__":
    main()
