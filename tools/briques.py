#!/usr/bin/env python3
"""Brick index of cetz-meca (src/**/*.typ): generation, search, lint.

  briques.py [--figures DIR ...] [--out FILE]            regenerate the index and print it
  briques.py [--figures DIR ...] <word>                  bricks whose name, family or alias contains <word>
  briques.py [--figures DIR ...] [--out FILE] --lint     regenerate the index and check:
      errors (exit 1): brick without its normalised comment, missing field, unknown `uses`,
                       circular dependency, `sig` that differs from the real parameters, `uses` that
                       misses a brick the body calls, `ex` that does not compile (inside a canvas),
                       drawing brick shown in no gallery file, figure still using the old French names;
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
import subprocess
import re
import sys
import unicodedata
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LIB = ROOT / "src"
FIELDS = ["sig", "anchors", "uses", "variants", "alias", "ex"]
ORDER = ["primitives", "elements", "supports", "structures", "actions", "dimensions", "graphs", "plots", "blocks", "matrices", "assemblies", "misc"]

# Patterns (regex over one or two consecutive lines of a figure) that a brick already draws.
PATTERNS = [
    (r"(?<![\w.-])(line|rect|circle|content|arc|bezier|hobby|mark)\(", "raw CeTZ call: use a brick (trace, tag, node, rectangle, arc-arrow, bend, smooth…)"),
    (r'arrow\([^\n]*head: "(both|bars|origin)"[^\n]*style: "dimension"', "dimension arrow: use dimension"),
    (r"curve\([^\n]*\)\s*\n\s*curve\(\s*t => -", "curve and its opposite: envelope or mode-shape(mirror: true)"),
    (r"rectangle\([^\n]*\)\s*\n\s*tag\([^\n]*\$[mM]", "rectangle + label m: mass"),
    (r'trace\(\((-?[\d.]+), (-?[\d.]+)\), \(\1, (-?[\d.]+)\), weight: "thin"\)', "small tick by hand: tick"),
    (r"(?<![\w-])cetz\.(?!canvas\(|draw\.(scale|translate|set-origin|group|on-layer)\()", "qualified CeTZ call (cetz.draw.…): use a brick; only cetz.canvas and assembly transforms (scale, translate, set-origin, group, on-layer) are allowed — a rotation that orients a brick is a missing option (angle:, dir:) of that brick"),
    (r"import\s+cetz\.|import\s+\"@preview/cetz:[\d.]+\"\s*:", "CeTZ module imported into a document: use the bricks (only `#import \"@preview/cetz:…\"` for cetz.canvas)"),
    (r'#import\s+"[^"]*figures/[^"]*"', "drawing code imported from another figure: put it in cetz-meca"),
    (r"(?<![\w.-])(sx|sy)\s*(=|:)", "hand-made scale (sx, sy): describe the graph in data coordinates with plot (family plots)"),
    (r"calc\.log\(", "logarithm in a figure: use a log or dB axis of plot (scale: \"log\" | \"db\") or db()"),
]
OLD_NAMES = r"(?<![\w.-])(trait|teinte|aplat|apparait|courbe|repere|bati|appui|ressort|amortisseur|cote|console)\("


def fold(s):
    s = s.lower().replace("œ", "oe").replace("æ", "ae")
    return "".join(c for c in unicodedata.normalize("NFD", s) if unicodedata.category(c) != "Mn")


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
            todo = [c for c in FIELDS if "TODO" in b.get(c, "")]
            if todo:
                errors.append(f"{b['file']}:{i + 1}: brick `{name}`, field(s) still TODO: {', '.join(todo)}")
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


# ---------- consistency of the normalised comments with the code ----------
NOT_DRAWN = {"themes"}                                  # families that need not appear in the gallery
PURE = {"plot-x", "plot-y", "plot-pt", "num", "db"}     # value functions, shown through other bricks


def _params(s):
    """Top-level comma-separated items of a parameter list."""
    out, depth, cur = [], 0, ""
    for c in s:
        depth += c in "([{"
        depth -= c in ")]}"
        if c == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += c
    out.append(cur.strip())
    return [o for o in out if o]


def _paren(text, start):
    """Text between the parenthesis at `start` and its match."""
    depth = 0
    for i in range(start, len(text)):
        depth += text[i] == "("
        depth -= text[i] == ")"
        if depth == 0:
            return text[start + 1:i]
    return ""


def _bodies(bricks):
    """name → (signature text, body text without comments) of each brick, read from its file."""
    out, per_file = {}, {}
    for n, b in bricks.items():
        per_file.setdefault(b["file"], []).append((b["line"], n))
    for f, lst in per_file.items():
        lines = (ROOT / f).read_text(encoding="utf-8").split("\n")
        lst.sort()
        for i, (ln, n) in enumerate(lst):
            end = lst[i + 1][0] - 1 if i + 1 < len(lst) else len(lines)
            text = "\n".join(lines[ln - 1:end])
            sig = _paren(text, text.index("("))
            body = re.sub(r"//[^\n]*", "", text[text.index("(") + len(sig) + 2:])
            out[n] = (sig, body)
    return out


def check_comments(bricks):
    errors, bodies = [], _bodies(bricks)
    names = sorted(bricks, key=len, reverse=True)
    call = re.compile(r"(?<![\w.-])(?:P\.)?(" + "|".join(map(re.escape, names)) + r")\(")
    for n, b in bricks.items():
        where = f"{b['file']}:{b['line']}: `{n}`"
        sig, body = bodies[n]
        code = _params(sig)
        named = {p.split(":")[0].strip() for p in code if ":" in p}
        spread = any(p.startswith("..") for p in code)
        doc = b.get("sig", "")
        if "(" in doc:
            documented = {p.split(":")[0].strip() for p in _params(_paren(doc, doc.index("("))) if ":" in p and not p.startswith((".", "…"))}
            if named - documented:
                errors.append(f"{where}: sig lacks parameter(s) {', '.join(sorted(named - documented))}")
            if documented - named and not spread:
                errors.append(f"{where}: sig lists unknown parameter(s) {', '.join(sorted(documented - named))}")
        called = {m.group(1) for m in call.finditer(body)} - {n}
        missing = [u for u in called - set(b["uses"]) if bricks[u]["family"] not in NOT_DRAWN]
        if missing:
            errors.append(f"{where}: calls {', '.join(sorted(missing))} but `uses` does not list it")
    return errors


def check_examples(bricks):
    """Every `ex` compiles inside a canvas (one Typst run; on failure, one run per brick to name it)."""
    build = ROOT / "build"
    build.mkdir(exist_ok=True)
    head = '#import "/lib.typ": *\n#import "@preview/cetz:0.5.2"\n#set page(width: auto, height: auto)\n'
    def run(items, name):
        src = build / f"{name}.typ"
        src.write_text(head + "\n#pagebreak()\n".join(f"#cetz.canvas({{ {b['ex']} }})" for _, b in items) + "\n", encoding="utf-8")
        r = subprocess.run(["typst", "compile", "--root", str(ROOT), str(src), str(build / f"{name}.pdf")], capture_output=True, text=True)
        return r.returncode, r.stderr
    items = [(n, b) for n, b in bricks.items() if b.get("ex")]
    if run(items, "lint-ex")[0] == 0:
        return []
    errors = []
    for n, b in items:
        code, err = run([(n, b)], "lint-ex-one")
        if code:
            msg = next((l for l in err.splitlines() if l.startswith("error")), "?")
            errors.append(f"{b['file']}:{b['line']}: `{n}`: ex does not compile inside a canvas: {msg}")
    return errors


def check_gallery(bricks):
    code = "".join(re.sub(r"//[^\n]*", "", f.read_text(encoding="utf-8")) for f in (ROOT / "gallery").glob("*.typ"))
    return [f"{b['file']}:{b['line']}: `{n}` is shown in no gallery file (gallery/catalogue.typ, or gallery/plots.typ for plots)"
            for n, b in bricks.items()
            if b["family"] not in NOT_DRAWN and n not in PURE and not re.search(rf"(?<![\w.-]){re.escape(n)}\(", code)]


def check_readme(bricks):
    """Every brick appears in the family table of README.md (and the table names no unknown brick)."""
    rows = [l for l in (ROOT / "README.md").read_text(encoding="utf-8").split("\n") if re.match(r"\| [a-z]+ \| `", l)]
    listed = {n: l.split("|")[1].strip() for l in rows for n in re.findall(r"`([a-z][\w-]*)`", l)}
    errors = [f"README.md: `{n}` ({b['family']}) is missing from the family table" for n, b in bricks.items()
              if b["family"] not in NOT_DRAWN and n not in listed]
    errors += [f"README.md: family table lists `{n}`, which is not a brick" for n in listed if n not in bricks]
    errors += [f"README.md: `{n}` is listed under {f}, its family is {bricks[n]['family']}" for n, f in listed.items()
               if n in bricks and f != bricks[n]["family"]]
    return errors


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
        errors += e2 + check_comments(bricks) + check_gallery(bricks) + check_readme(bricks) + check_examples(bricks)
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
