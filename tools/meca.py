#!/usr/bin/env python3
"""Non-regression corpus of figures: every figure accepted in a document using the library is frozen in
tests/corpus/ (resolved source, labels already expanded, + one reference image per step) and replayed
against the working tree of this repository. The corpus is an optional private repository cloned there
(docs/BRICK.md § 8); without it fixture-check skips and the other commands refuse.

  meca fixture-check [ID…] [--all] [--threshold 0.1] [--json]   # compare; exit 1 on any difference
  meca fixture-add <figure.typ> <image>… [--replace]            # add a fixture (one image per step, in order)
  meca fixture-approve <id>|--all                                # last rendering becomes the reference

Without ID nor --all, fixture-check is selective: everything when the package version, typst or the corpus
lib/ changed (or on the first run), otherwise only the fixtures whose source or references changed and those
calling a brick of a changed file of src/ (directly or through `uses`). Differences: build/fixtures/index.html
(reference | new | difference). Statuses: diff, size, no-reference, error, orphan-reference. Figure contract:
`#let steps = N` and `#let drawing(step: none)`. Rendering and comparison: one typst compilation for every step,
110 ppi, theme=screen, a pixel differs when one RGBA channel differs by more than 40.
"""
import argparse
import hashlib
import html
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from functools import reduce
from pathlib import Path

from PIL import Image, ImageChops

sys.path.insert(0, str(Path(__file__).resolve().parent))
from bricks import NOT_DRAWN, PURE, read_bricks  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
CORPUS = ROOT / "tests" / "corpus"
BUILD = ROOT / "build" / "fixtures"
PPI, TOL = 110, 40
INPUTS = ["--input", "theme=screen", "--ppi", str(PPI)]
STEPS = re.compile(r"^#let steps\s*=\s*(\d+)", re.M)
TEX = re.compile(r"(?<![\w-])tex\(")


class Error(Exception):
    pass


def sha(*parts: bytes) -> str:
    h = hashlib.sha256()
    for p in parts:
        h.update(p + b"\0")
    return h.hexdigest()


def steps(text: str, where) -> int:
    m = STEPS.search(text)
    if not m:
        if re.search(r"^#let etapes\b", text, re.M):
            raise Error(f"{where}: old French contract (`#let etapes`): run tools/migrate_figures.py on it")
        raise Error(f"{where}: no literal `#let steps = N`")
    return int(m[1])


def fixtures(corpus: Path) -> list[tuple[str, int]]:
    return [(f.stem, steps(f.read_text(encoding="utf-8"), f)) for f in sorted((corpus / "figures").glob("*.typ"))]


def version() -> str:
    return re.search(r'^version\s*=\s*"([^"]+)"', (ROOT / "typst.toml").read_text(encoding="utf-8"), re.M)[1]


# --- rendering --------------------------------------------------------------------------------------------------

def package_path(build: Path) -> Path:
    """--package-path whose local/cetz-meca/<version> is this working tree (never an installed copy)."""
    link = build / "packages" / "local" / "cetz-meca" / version()
    if not (link.is_symlink() and Path(os.readlink(link)) == ROOT):
        link.parent.mkdir(parents=True, exist_ok=True)
        if link.is_symlink() or link.exists():
            link.unlink()
        os.symlink(ROOT, link)
    return build / "packages"


def wrapper(figs) -> str:
    lines = ["#set page(width: auto, height: auto, margin: 3mm)"]
    lines += [f'#import "/figures/{fid}.typ" as f{i}' for i, (fid, _) in enumerate(figs)]
    pages = [f"f{i}.drawing(step: {k})" for i, (_, n) in enumerate(figs) for k in range(1, n + 1)]
    return "\n".join(lines + ["#(" + ", ".join(pages) + ",).join(pagebreak())"]) + "\n"


def _typst(root: Path, build: Path, figs, out: Path) -> str | None:
    src = root / ".meca-render.typ"
    src.write_text(wrapper(figs), encoding="utf-8")
    try:
        r = subprocess.run(["typst", "compile", "--root", str(root), "--package-path", str(package_path(build)),
                            *INPUTS, str(src), str(out / "p{p}.png")], capture_output=True, text=True)
    finally:
        src.unlink()
    return (r.stderr.strip() or "?") if r.returncode else None


def render(root: Path, build: Path, figs, png: Path) -> dict[str, str]:
    """One compilation for every step; on failure one per figure to name the culprits.
    Writes png/<id>-<step>.png, returns {id: first line of the error}."""
    png.mkdir(parents=True, exist_ok=True)
    errors = {}
    with tempfile.TemporaryDirectory(dir=png) as t:
        t = Path(t)
        batches = [figs] if _typst(root, build, figs, t) is None else [[f] for f in figs]
        for batch in batches:
            if len(batches) > 1:
                for p in t.glob("p*.png"):
                    p.unlink()
                err = _typst(root, build, batch, t)
                if err:
                    errors[batch[0][0]] = err.splitlines()[0]
                    continue
            names = [f"{fid}-{k}" for fid, n in batch for k in range(1, n + 1)]
            if len(list(t.glob("p*.png"))) != len(names):
                raise Error(f"typst: page count differs from {len(names)} steps")
            for i, name in enumerate(names, 1):
                os.replace(t / f"p{i}.png", png / f"{name}.png")
    return errors


def diff(a: Path, b: Path):
    """(% of differing pixels, mask image) ; (None, None) when the sizes differ."""
    x, y = Image.open(a).convert("RGBA"), Image.open(b).convert("RGBA")
    if x.size != y.size:
        return None, None
    m = reduce(ImageChops.lighter, ImageChops.difference(x, y).split()).point(lambda v: 255 if v > TOL else 0)
    return 100.0 * m.histogram()[255] / (x.width * x.height), m


# --- selection --------------------------------------------------------------------------------------------------

def src_hashes() -> dict[str, str]:
    return {f.relative_to(ROOT).as_posix(): sha(f.read_bytes()) for f in sorted((ROOT / "src").rglob("*.typ"))}


def fixture_hash(corpus: Path, fid: str) -> str:
    parts = [(corpus / "figures" / f"{fid}.typ").read_bytes()]
    parts += [p.read_bytes() for p in sorted((corpus / "ref").glob(f"{fid}-*.png")) if _owner(p.stem) == fid]
    return sha(*parts)


def _owner(stem: str) -> str:
    return stem.rsplit("-", 1)[0]


def globals_hash(corpus: Path) -> str:
    typst = subprocess.run(["typst", "--version"], capture_output=True, text=True).stdout.strip()
    lib = [f.read_bytes() for f in sorted((corpus / "lib").glob("*"))]
    return sha(version().encode(), typst.encode(), " ".join(INPUTS).encode(), *lib)


def affected_bricks(changed: set[str], bricks: dict, sources: dict[str, str]) -> set[str] | None:
    """Bricks whose drawing may change when the files `changed` of src/ change; None = everything.
    shortcut: a private helper or a brick of a not-drawn family (themes) used elsewhere, or a file without brick,
    makes every fixture run; a call missing from `uses` escapes the selection (the full run of a version bump
    catches it)."""
    hit = set()
    for f in changed:
        defined = {n for n, b in bricks.items() if b["file"] == f}
        if not defined or any(bricks[n]["family"] in NOT_DRAWN or n in PURE for n in defined):
            return None
        helpers = set(re.findall(r"^#let (_[\w-]+)", sources.get(f, ""), re.M))
        for other, text in sources.items():
            if other != f and any(re.search(rf"(?<![\w-]){re.escape(h)}(?![\w-])", text) for h in helpers):
                return None
        hit |= defined
    grew = True
    while grew:
        new = {n for n, b in bricks.items() if set(b["uses"]) & hit} - hit
        hit |= new
        grew = bool(new)
    return hit


def calls(text: str, names: set[str]) -> bool:
    return any(re.search(rf"(?<![\w.-]){re.escape(n)}\(", text) for n in names)


def select(corpus: Path, build: Path, figs, state: dict) -> tuple[str, list]:
    g = globals_hash(corpus)
    if state.get("globals") != g:
        return "all", figs
    hashes = src_hashes()
    old = state.get("src", {})
    changed = {f for f in set(hashes) | set(old) if hashes.get(f) != old.get(f)}
    bricks, _ = read_bricks()
    sources = {f: (ROOT / f).read_text(encoding="utf-8") for f in hashes}
    hit = affected_bricks(changed, bricks, sources) if changed else set()
    if hit is None:
        return "all", figs
    done = state.get("fixtures", {})
    out = [(fid, n) for fid, n in figs if done.get(fid) != fixture_hash(corpus, fid)
           or calls((corpus / "figures" / f"{fid}.typ").read_text(encoding="utf-8"), hit)]
    return "selective", out


def load_state(build: Path) -> dict:
    try:
        return json.loads((build / "state.json").read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return {}


def save_state(build: Path, state: dict) -> None:
    tmp = build / f".state.{os.getpid()}.tmp"
    tmp.write_text(json.dumps(state, indent=1, sort_keys=True), encoding="utf-8")
    os.replace(tmp, build / "state.json")


# --- comparison and report --------------------------------------------------------------------------------------

def compare(corpus: Path, build: Path, figs, errors: dict, threshold: float) -> list[dict]:
    png, res = build / "png", []
    for fid, n in figs:
        if fid in errors:
            res.append({"id": fid, "step": None, "status": "error", "diff": None, "message": errors[fid]})
            continue
        for k in range(1, n + 1):
            r, q = corpus / "ref" / f"{fid}-{k}.png", png / f"{fid}-{k}.png"
            e, m = diff(r, q) if r.is_file() else (None, None)
            s = "no-reference" if not r.is_file() else "size" if e is None else "diff" if e > threshold else "ok"
            if m is not None and s == "diff":
                (build / "diff").mkdir(exist_ok=True)
                mask = Image.new("RGBA", m.size, "white")
                mask.paste((220, 0, 0, 255), mask=m)
                mask.save(build / "diff" / f"{fid}-{k}.png")
            res.append({"id": fid, "step": k, "status": s, "diff": e})
    known = dict(fixtures(corpus))
    for r in sorted((corpus / "ref").glob("*.png")):
        fid, k = _owner(r.stem), r.stem.rsplit("-", 1)[1]
        if fid not in known or int(k) > known[fid]:
            res.append({"id": fid, "step": int(k), "status": "orphan-reference", "diff": None})
    return res


def report(corpus: Path, build: Path, res: list[dict]) -> Path:
    bad = [r for r in res if r["status"] != "ok"]
    rel = lambda p: html.escape(os.path.relpath(p, build))  # noqa: E731
    rows = []
    for r in bad:
        name = f"{r['id']}-{r['step']}"
        pct = f"{r['diff']:.2f} % of pixels" if r["diff"] is not None else r.get("message", "")
        imgs = "".join(f'<figure><img src="{rel(p)}"><figcaption>{c}</figcaption></figure>'
                       for p, c in ((corpus / "ref" / f"{name}.png", "reference"), (build / "png" / f"{name}.png", "new"),
                                    (build / "diff" / f"{name}.png", "difference")) if p.is_file())
        rows.append(f'<section><h2>{html.escape(name)} — {html.escape(r["status"])} {html.escape(pct)}</h2>'
                    f'<code>meca fixture-approve {html.escape(r["id"])}</code><div>{imgs}</div></section>')
    page = build / "index.html"
    page.write_text(
        "<!DOCTYPE html><meta charset=utf-8><title>cetz-meca fixtures</title><style>"
        "body{font-family:sans-serif;margin:1em}section{border-top:1px solid #ccc;padding:.5em 0}"
        "div{display:flex;gap:1em;flex-wrap:wrap;align-items:flex-start}figure{margin:0}"
        "img{max-width:30vw;border:1px solid #ddd}code{background:#eee;padding:2px 4px}</style>"
        f"<h1>{len(bad)} difference(s) out of {len(res)} step(s)</h1>" + "".join(rows), encoding="utf-8")
    return page


# --- commands ---------------------------------------------------------------------------------------------------

def check(corpus: Path, build: Path, ids: list[str], all_: bool, threshold: float) -> dict:
    figs = fixtures(corpus)
    known = dict(figs)
    for fid in ids:
        if fid not in known:
            raise Error(f"unknown fixture: {fid}")
    build.mkdir(parents=True, exist_ok=True)
    state = load_state(build)
    if ids:
        mode, figs = "ids", [(f, known[f]) for f in sorted(set(ids))]
    elif all_:
        mode = "all"
    else:
        mode, figs = select(corpus, build, figs, state)
    shutil.rmtree(build / "diff", ignore_errors=True)
    t0 = time.perf_counter()
    errors = render(corpus, build, figs, build / "png") if figs else {}
    t1 = time.perf_counter()
    res = compare(corpus, build, figs, errors, threshold)
    t2 = time.perf_counter()
    rendered = state.setdefault("rendered", {})
    for fid, _ in figs:
        if fid not in errors:
            rendered[fid] = sha((corpus / "figures" / f"{fid}.typ").read_bytes())
    ok = all(r["status"] == "ok" for r in res)
    if ok and mode != "ids":  # selection base: only a green run
        state["globals"], state["src"] = globals_hash(corpus), src_hashes()
        state["fixtures"] = {**state.get("fixtures", {}), **{fid: fixture_hash(corpus, fid) for fid, _ in figs}}
    save_state(build, state)
    page = report(corpus, build, res) if not ok else None
    return {"mode": mode, "fixtures": len(figs), "steps": sum(n for _, n in figs), "render_s": round(t1 - t0, 2),
            "compare_s": round(t2 - t1, 2), "results": [r for r in res if r["status"] != "ok"],
            "report": str(page) if page else None}


def _replace_refs(corpus: Path, fid: str, images: list[Path]) -> None:
    for p in (corpus / "ref").glob(f"{fid}-*.png"):
        if _owner(p.stem) == fid:
            p.unlink()
    for k, img in enumerate(images, 1):
        shutil.copyfile(img, corpus / "ref" / f"{fid}-{k}.png")


def add(corpus: Path, build: Path, figure: Path, images: list[Path], replace: bool, threshold: float) -> dict:
    text = figure.read_text(encoding="utf-8")
    if TEX.search(text):
        raise Error(f"{figure}: `tex(` left, give the resolved file (labels expanded)")
    fid, n = figure.stem, steps(text, figure)
    if len(images) != n:
        raise Error(f"{figure}: {n} step(s), {len(images)} image(s)")
    for img in images:
        if not img.is_file():
            raise Error(f"image not found: {img}")
    exists = (corpus / "figures" / f"{fid}.typ").is_file()
    if exists and not replace:
        raise Error(f"fixture {fid} exists: --replace to replace its source and references")
    stage = build / "stage"
    shutil.rmtree(stage, ignore_errors=True)
    (stage / "figures").mkdir(parents=True)
    shutil.copytree(corpus / "lib", stage / "lib")
    (stage / "figures" / f"{fid}.typ").write_text(text, encoding="utf-8")
    errors = render(stage, build, [(fid, n)], stage / "png")
    if errors:
        raise Error(f"{fid}: compilation failed: {errors[fid]}")
    bad = []
    for k, img in enumerate(images, 1):
        e, _ = diff(img, stage / "png" / f"{fid}-{k}.png")
        if e is None or e > threshold:
            bad.append(f"{fid}-{k}: " + ("size differs" if e is None else f"{e:.2f} % of pixels"))
    if bad:
        raise Error("image differs from the rendering of this working tree (made with another cetz-meca?): "
                    + "; ".join(bad) + f" — new rendering in {stage / 'png'}")
    shutil.copyfile(figure, corpus / "figures" / f"{fid}.typ")
    _replace_refs(corpus, fid, images)
    return {"id": fid, "steps": n, "replaced": exists}


def approve(corpus: Path, build: Path, ids: list[str]) -> dict:
    rendered = load_state(build).get("rendered", {})
    known = dict(fixtures(corpus))
    done = []
    for fid in ids:
        if fid not in known:
            raise Error(f"unknown fixture: {fid}")
        n = known[fid]
        imgs = [build / "png" / f"{fid}-{k}.png" for k in range(1, n + 1)]
        if rendered.get(fid) != sha((corpus / "figures" / f"{fid}.typ").read_bytes()) or not all(p.is_file() for p in imgs):
            raise Error(f"{fid}: no rendering of its current source: run `meca fixture-check {fid}` and look first")
        _replace_refs(corpus, fid, imgs)
        done.append(fid)
    return {"approved": done}


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="meca", description=__doc__.split("\n\n")[0])
    ap.add_argument("--corpus", type=Path, default=CORPUS, help=argparse.SUPPRESS)
    ap.add_argument("--build", type=Path, default=BUILD, help=argparse.SUPPRESS)
    sub = ap.add_subparsers(dest="cmd", required=True)
    c = sub.add_parser("fixture-check", help="replay the corpus (selective without ID nor --all)")
    c.add_argument("ids", nargs="*")
    c.add_argument("--all", action="store_true")
    c.add_argument("--threshold", type=float, default=0.1, help="%% of differing pixels tolerated")
    c.add_argument("--json", action="store_true")
    a = sub.add_parser("fixture-add", help="add (or replace) a fixture: resolved figure + one image per step")
    a.add_argument("figure", type=Path)
    a.add_argument("images", nargs="+", type=Path)
    a.add_argument("--replace", action="store_true", help="replace the source and references of an existing id")
    a.add_argument("--threshold", type=float, default=0.1)
    p = sub.add_parser("fixture-approve", help="the last rendering of a fixture becomes its reference")
    p.add_argument("ids", nargs="*")
    p.add_argument("--all", action="store_true")
    o = ap.parse_args(argv)
    if o.cmd == "fixture-check" and not (o.corpus / "figures").is_dir():
        print(f"no corpus at {o.corpus}: skipped (optional private repository, see docs/BRICK.md § 8)")
        return 0
    try:
        if not (o.corpus / "figures").is_dir():
            raise Error(f"no corpus at {o.corpus} (optional private repository, see docs/BRICK.md § 8)")
        if o.cmd == "fixture-check":
            r = check(o.corpus, o.build, o.ids, o.all, o.threshold)
            if o.json:
                print(json.dumps(r, ensure_ascii=False))
            else:
                print(f"{r['mode']}: {r['steps']} step(s) of {r['fixtures']} fixture(s), rendered in {r['render_s']} s,"
                      f" compared in {r['compare_s']} s")
                for x in r["results"]:
                    e = f" ({x['diff']:.2f} % of pixels)" if x["diff"] is not None else f" {x.get('message', '')}"
                    print(f"{x['id']}-{x['step']}: {x['status']}{e}")
                if r["report"]:
                    print(f"{len(r['results'])} difference(s): {r['report']} ; after review: meca fixture-approve <id>")
            return 1 if r["results"] else 0
        if o.cmd == "fixture-add":
            r = add(o.corpus, o.build, o.figure, o.images, o.replace, o.threshold)
            print(f"{'replaced' if r['replaced'] else 'added'} {r['id']} ({r['steps']} step(s))")
            return 0
        ids = [f for f, _ in fixtures(o.corpus)] if o.all else o.ids
        if not ids:
            raise Error("give an id or --all")
        print(f"approved: {', '.join(approve(o.corpus, o.build, ids)['approved'])}")
        return 0
    except Error as e:
        print(f"meca: {e}", file=sys.stderr)
        return 2


if __name__ == "__main__":
    sys.exit(main())
