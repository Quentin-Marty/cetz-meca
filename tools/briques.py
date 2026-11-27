#!/usr/bin/env python3
"""Brick index of cetz-meca (src/**/*.typ): generation, search, lint.

  briques.py [--figures DIR ...] [--out FILE]            regenerate the index and print it
  briques.py [--figures DIR ...] <word>                  bricks whose name, family or alias contains <word>
  briques.py [--figures DIR ...] [--out FILE] --lint     regenerate the index and check:
      errors (exit 1): brick without its normalised comment, missing field, unknown `uses`,
                       circular dependency, figure still using the old French names;
      warnings: figure that draws by hand what a brick already draws (raw CeTZ calls, arrow + its
                label, curve + its opposite, ...), figure that defines a local drawing function or
                imports drawing code from another figure.

--figures: folders of documents that use the bricks (default: gallery/), listed per brick in the index.
--out: index file (default: docs/BRIQUES.md).

Normalised comment, right above `#let <name>(` (one line per field):
  // brick: <name> | family: <family>
  // sig: … // anchors: … // uses: … // variants: … // alias: … // ex: …
"""
import math
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "src"
FIELDS = ["sig", "anchors", "uses", "variants", "alias", "ex"]
ORDER = ["primitives", "elements", "supports", "structures", "actions", "dimensions", "graphs", "plots", "blocks", "assemblies", "misc"]

# Patterns (regex over one or two consecutive lines of a figure) that a brick already draws.
PATTERNS = [
    (r"(?<![\w.-])(line|rect|circle|content|arc|bezier|hobby|mark)\(", "raw CeTZ call: use a brick (trace, tag, node, rectangle, arc-arrow, bend, smooth…)"),
    (r'arrow\([^\n]*head: "(both|bars|origin)"[^\n]*style: "dimension"', "dimension arrow: use dimension"),
    (r"curve\([^\n]*\)\s*\n\s*curve\(\s*t => -", "curve and its opposite: envelope or mode-shape(mirror: true)"),
    (r"rectangle\([^\n]*\)\s*\n\s*tag\([^\n]*\$[mM]", "rectangle + label m: mass"),
    (r'trace\(\((-?[\d.]+), (-?[\d.]+)\), \(\1, (-?[\d.]+)\), weight: "thin"\)', "small tick by hand: tick"),
    (r"(?<![\w-])cetz\.(?!canvas\(|draw\.(scale|translate|rotate|set-origin|group|on-layer)\()", "qualified CeTZ call (cetz.draw.…): use a brick; only cetz.canvas and assembly transforms (scale, translate, rotate, set-origin, group, on-layer) are allowed"),
    (r"import\s+cetz\.|import\s+\"@preview/cetz:[\d.]+\"\s*:", "CeTZ module imported into a document: use the bricks (only `#import \"@preview/cetz:…\"` for cetz.canvas)"),
    (r'#import\s+"[^"]*figures/[^"]*"', "drawing code imported from another figure: put it in cetz-meca"),
    (r"(?<![\w.-])(sx|sy)\s*(=|:)", "hand-made scale (sx, sy): describe the graph in data coordinates with plot (family plots)"),
    (r"calc\.log\(", "logarithm in a figure: use a log or dB axis of plot (scale: \"log\" | \"db\") or db()"),
]
OLD_NAMES = r"(?<![\w.-])(trait|teinte|aplat|apparait|courbe|repere|bati|appui|ressort|amortisseur|cote|console)\("


def fold(s):
    return "".join(c for c in unicodedata.normalize("NFD", s.lower()) if unicodedata.category(c) != "Mn")


def read_bricks():
    bricks, errors = {}, []
    for f in sorted(LIB.rglob("*.typ")):
        lines = f.read_text(encoding="utf-8").split("\n")
        for i, l in enumerate(lines):
            m = re.match(r"#let ([a-z][\w-]*)\(", l)
            if not m:
                continue
            name = m.group(1)
            j, block = i - 1, []
            while j >= 0 and lines[j].startswith("//"):
                block.insert(0, lines[j])
                j -= 1
            b = {"file": f.relative_to(ROOT).as_posix(), "line": i + 1}
            for c in block:
                mm = re.match(r"// brick: ([\w-]+) \| family: ([\w-]+)", c)
                if mm:
                    b["brick"], b["family"] = mm.groups()
                    continue
                mm = re.match(r"// (\w+): (.*)", c)
                if mm and mm.group(1) in FIELDS:
                    b[mm.group(1)] = mm.group(2).strip()
            if b.get("brick") != name:
                errors.append(f"{b['file']}:{i + 1}: brick `{name}` has no normalised comment (// brick: {name} | family: …)")
                continue
            missing = [c for c in FIELDS if c not in b]
            if missing:
                errors.append(f"{b['file']}:{i + 1}: brick `{name}`, missing field(s): {', '.join(missing)}")
            b["uses"] = [u.strip() for u in b.get("uses", "-").split(",") if u.strip() not in ("-", "")]
            b["alias"] = [a.strip() for a in b.get("alias", "").split(",") if a.strip()]
            bricks[name] = b
    for name, b in bricks.items():
        for u in b["uses"]:
            if u not in bricks:
                errors.append(f"{b['file']}:{b['line']}: `{name}` uses `{u}`, unknown brick")
    state = {}

    def visit(n, stack):
        state[n] = 1
        for u in bricks[n]["uses"]:
            if u not in bricks:
                continue
            if state.get(u) == 1:
                errors.append(f"circular dependency: {' → '.join(stack + [n, u])}")
            elif u not in state:
                visit(u, stack + [n])
        state[n] = 2
    for n in bricks:
        if n not in state:
            visit(n, [])
    return bricks, errors


def figure_files(dirs):
    return [f for d in dirs for f in sorted(Path(d).rglob("*.typ"))]


def usage_per_brick(bricks, figs):
    usage = {n: [] for n in bricks}
    for f in figs:
        code = re.sub(r"//.*", "", f.read_text(encoding="utf-8"))
        for n in bricks:
            if re.search(rf"(?<![\w.-]){re.escape(n)}\(", code):
                usage[n].append(f.stem)
    return usage


def generate(bricks, usage, out):
    used_by = {n: [m for m, b in bricks.items() if n in b["uses"]] for n in bricks}
    fams = sorted({b["family"] for b in bricks.values()}, key=lambda x: (ORDER.index(x) if x in ORDER else 99, x))
    text = ["# cetz-meca bricks (generated index — do not edit)", "",
            "Search: `just briques <word>`. Import: `#import \"@preview/cetz-meca:0.1.0\": *`. "
            "Styles: stroke, guide, dimension, accent-1…11; weights: thin, normal, medium, thick, heavy, band.",
            "Usual convention (local aliases in a document, never in the library): accent-1 known data · "
            "accent-2 applied load · accent-3 unknown/solution · accent-4 node · accent-5 element/spring · "
            "accent-6 imposed displacement · accent-7 initial condition · accent-8 mode 1 · accent-9…11 series.", ""]
    for fam in fams:
        text += [f"## {fam}", "", "| brick | signature | uses | used by | documents |", "|---|---|---|---|---|"]
        for n, b in sorted(bricks.items()):
            if b["family"] != fam:
                continue
            figs = usage[n]
            fig = f"{len(figs)}" + (f" ({', '.join(figs[:3])}{'…' if len(figs) > 3 else ''})" if figs else "")
            sig = b.get("sig", "").replace("|", "\\|")
            text.append(f"| `{n}` | `{sig}` | {', '.join(b['uses']) or '–'} | {', '.join(used_by[n]) or '–'} | {fig} |")
        text.append("")
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(text), encoding="utf-8")
    return "\n".join(text)


def search(word, bricks, usage):
    w = fold(word)
    found = [n for n, b in bricks.items() if w in fold(n) or w in fold(b["family"]) or any(w in fold(a) for a in b["alias"])]
    if not found:
        print(f"no brick for “{word}” (see docs/BRIQUES.md; if it is missing, add it to cetz-meca)")
        return
    used_by = {n: [x for x, b in bricks.items() if n in b["uses"]] for n in bricks}
    for n in found:
        b = bricks[n]
        print(f"{n}  [{b['family']}]  {ROOT / b['file']}:{b['line']}")
        for c in ("sig", "anchors", "variants", "ex"):
            print(f"  {c}: {b.get(c, '')}")
        print(f"  uses: {', '.join(b['uses']) or '-'}  |  used by: {', '.join(used_by[n]) or '-'}")
        print(f"  alias: {', '.join(b['alias'])}")
        print(f"  documents: {', '.join(usage[n][:8]) or '-'}{' …' if len(usage[n]) > 8 else ''}")
        print()


# ---------- figure checks ----------
class _Env(dict):
    def __missing__(self, k):
        return 2.7


def _point(e):
    """Rough evaluation of a point (x, y) of a figure (unknown names = 2.7); None if impossible."""
    try:
        v = eval(e.replace("calc.", "").replace("$", ""), {"__builtins__": {}}, _Env(sqrt=math.sqrt, sin=math.sin, cos=math.cos, pi=math.pi))
        return float(v[0]), float(v[1])
    except Exception:
        return None


def _args(s):
    """Top-level positional arguments of a call (text between the parentheses)."""
    out, depth, cur, in_math = [], 0, "", False
    for c in s:
        if c == "$":
            in_math = not in_math
        if not in_math and c in "([{":
            depth += 1
        elif not in_math and c in ")]}":
            depth -= 1
        if c == "," and depth == 0 and not in_math:
            out.append(cur.strip())
            cur = ""
        else:
            cur += c
    out.append(cur.strip())
    return [a for a in out if a and not re.match(r"^[a-z][\w-]*\s*:", a)]


def _arrow_label_pairs(code):
    """Lines where a raw arrow is followed by its own label (closer than 0.6): a brick does that."""
    lines = code.split("\n")
    for i in range(len(lines) - 1):
        ma = re.fullmatch(r"\s*arrow\((.*)\)\s*", lines[i])
        mt = re.fullmatch(r"\s*tag\((.*)\)\s*", lines[i + 1])
        if not (ma and mt):
            continue
        pa, pt = _args(ma.group(1)), _args(mt.group(1))
        if len(pa) != 2 or not pt:
            continue
        a, b, p = _point(pa[0]), _point(pa[1]), _point(pt[0])
        if a and b and p:
            dx, dy = b[0] - a[0], b[1] - a[1]
            t = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / (dx * dx + dy * dy or 1e-9)))
            if math.hypot(p[0] - a[0] - t * dx, p[1] - a[1] - t * dy) <= 0.6:
                yield i + 1


def _local_drawing_functions(code, bricks):
    """Functions defined in a figure whose body calls a brick: drawing code that belongs to the library."""
    drawing = [n for n, b in bricks.items() if b["family"] != "themes"]
    calls = re.compile(r"(?<![\w.-])(" + "|".join(sorted(map(re.escape, drawing), key=len, reverse=True)) + r")\(")
    for m in re.finditer(r"(?m)^\s*#?let ([a-zA-Z][\w-]*)\([^)]*\)\s*=\s*", code):
        name = m.group(1)
        if name == "dessin":
            continue
        start = m.end()
        if code[start:start + 1] == "{":
            depth, j = 0, start
            while j < len(code):
                depth += {"{": 1, "}": -1}.get(code[j], 0)
                if depth == 0:
                    break
                j += 1
            body = code[start:j + 1]
        else:
            body = code[start:code.find("\n", start)]
        if calls.search(body):
            yield code[:m.start()].count("\n") + 1, name


def check_figures(figs, bricks):
    errors, warnings = [], []
    for f in figs:
        code = re.sub(r"//[^\n]*", "", f.read_text(encoding="utf-8"))
        rel = f.relative_to(Path.cwd()) if f.is_relative_to(Path.cwd()) else f
        if re.search(OLD_NAMES, code):
            errors.append(f"{rel}: old French name: migrate to the bricks")
        for line in _arrow_label_pairs(code):
            warnings.append(f"{rel}:{line}: arrow followed by its label: force, axis, displacement, dimension or labeled-arrow")
        for line, name in _local_drawing_functions(code, bricks):
            warnings.append(f"{rel}:{line}: local drawing function `{name}`: add it to cetz-meca (brick or variant), or call the bricks directly")
        for pattern, advice in PATTERNS:
            for mo in re.finditer(pattern, code):
                warnings.append(f"{rel}:{code[:mo.start()].count(chr(10)) + 1}: {advice}")
    return errors, warnings


def main():
    args = sys.argv[1:]
    dirs, out, lint, words = [], ROOT / "docs" / "BRIQUES.md", False, []
    while args:
        a = args.pop(0)
        if a == "--figures":
            dirs.append(args.pop(0))
        elif a == "--out":
            out = Path(args.pop(0))
        elif a == "--lint":
            lint = True
        else:
            words.append(a)
    figs = figure_files(dirs or [ROOT / "gallery"])
    bricks, errors = read_bricks()
    usage = usage_per_brick(bricks, figs)
    text = generate(bricks, usage, out)
    if lint:
        e2, warnings = check_figures(figs, bricks)
        errors += e2
        for w in warnings:
            print("warning:", w)
        for e in errors:
            print("ERROR:", e)
        print(f"{len(bricks)} bricks → {out}, {len(errors)} error(s), {len(warnings)} warning(s)")
        sys.exit(1 if errors else 0)
    for e in errors:
        print("ERROR:", e)
    if words:
        search(" ".join(words), bricks, usage)
    else:
        print(text)


if __name__ == "__main__":
    main()
