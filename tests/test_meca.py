"""meca fixture-* : add / check / approve on two small fixtures of tests/fixtures/, selection rules, the run
without corpus, and the whole private corpus when tests/corpus/ is there (slow) ; fills of the library in the
three themes."""
import shutil
import subprocess
import sys
from pathlib import Path

import pytest
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "tools"))
import meca  # noqa: E402

CORPUS = meca.CORPUS
FIXTURES = Path(__file__).resolve().parent / "fixtures"
ONE, TWO = "spring-mass", "pushed-mass"  # 1 and 2 steps


@pytest.fixture
def env(tmp_path):
    """Empty corpus (lib/ only), build dir, and the sources of ONE and TWO with their images rendered from this
    working tree in tmp/in/."""
    corpus, build, src = tmp_path / "corpus", tmp_path / "build", tmp_path / "in"
    shutil.copytree(FIXTURES / "lib", corpus / "lib")
    (corpus / "figures").mkdir(); (corpus / "ref").mkdir()
    shutil.copytree(FIXTURES, src)
    figs = [(fid, meca.steps((src / "figures" / f"{fid}.typ").read_text(encoding="utf-8"), fid)) for fid in (ONE, TWO)]
    assert meca.render(src, build, figs, src) == {}
    for fid in (ONE, TWO):
        shutil.copy(src / "figures" / f"{fid}.typ", src)
    return corpus, build, src


def run(env, *args):
    corpus, build, _ = env
    return meca.main(["--corpus", str(corpus), "--build", str(build), *map(str, args)])


def imgs(src, fid):
    return sorted(p for p in src.glob(f"{fid}-*.png") if meca._owner(p.stem) == fid)


def test_add_check_approve(env, capsys):
    corpus, build, src = env
    assert run(env, "fixture-add", src / f"{TWO}.typ", *imgs(src, TWO)) == 0
    assert (corpus / "figures" / f"{TWO}.typ").is_file() and len(list(corpus.glob("ref/*.png"))) == 2
    assert run(env, "fixture-check") == 0

    ref = corpus / "ref" / f"{TWO}-2.png"   # a reference that no longer matches
    im = Image.open(ref).convert("RGBA")
    im.paste((0, 0, 255, 255), (0, 0, im.width // 2, im.height // 2))
    im.save(ref)
    capsys.readouterr()
    assert run(env, "fixture-check") == 1
    out = capsys.readouterr().out
    assert f"{TWO}-2: diff" in out and f"{TWO}-1" not in out
    page = (build / "index.html").read_text(encoding="utf-8")
    assert f"meca fixture-approve {TWO}" in page and "difference" in page
    assert (build / "diff" / f"{TWO}-2.png").is_file()

    assert run(env, "fixture-check", "--threshold", "100") == 0      # 25 % of the pixels tolerated
    assert run(env, "fixture-approve", TWO) == 0
    assert run(env, "fixture-check", "--all") == 0
    with pytest.raises(SystemExit):                                  # the French names are gone
        run(env, "fixture-check", "--seuil", "100")


def test_add_refusals(env):
    corpus, build, src = env
    f = src / f"{ONE}.typ"
    assert run(env, "fixture-add", f, *imgs(src, TWO)) == 2                 # 1 step, 2 images
    bad = src / "resolu.typ"
    bad.write_text(f.read_text(encoding="utf-8") + "\n#let x = tex(`\\vect{u}`)\n", encoding="utf-8")
    assert run(env, "fixture-add", bad, *imgs(src, ONE)) == 2               # tex( left
    assert run(env, "fixture-add", f, imgs(src, TWO)[0]) == 2               # image of another figure
    old = src / "old.typ"
    old.write_text(f.read_text(encoding="utf-8").replace("#let steps", "#let etapes"), encoding="utf-8")
    assert run(env, "fixture-add", old, *imgs(src, ONE)) == 2               # old French contract
    assert not list((corpus / "figures").glob("*.typ"))


def test_add_existing_needs_replace(env):
    """A figure changed on purpose upstream: source and references both replaced, old steps removed."""
    corpus, build, src = env
    assert run(env, "fixture-add", src / f"{TWO}.typ", *imgs(src, TWO)) == 0
    new = src / "new" / f"{TWO}.typ"            # same id, now the drawing of ONE (1 step)
    new.parent.mkdir()
    new.write_text((src / f"{ONE}.typ").read_text(encoding="utf-8"), encoding="utf-8")
    assert run(env, "fixture-add", new, *imgs(src, ONE)) == 2
    with pytest.raises(SystemExit):
        run(env, "fixture-add", new, *imgs(src, ONE), "--remplacer")
    assert (corpus / "figures" / f"{TWO}.typ").read_bytes() == (src / f"{TWO}.typ").read_bytes()
    assert run(env, "fixture-add", new, *imgs(src, ONE), "--replace") == 0
    assert (corpus / "figures" / f"{TWO}.typ").read_bytes() == new.read_bytes()
    assert sorted(p.name for p in corpus.glob("ref/*.png")) == [f"{TWO}-1.png"]
    assert (corpus / "ref" / f"{TWO}-1.png").read_bytes() == imgs(src, ONE)[0].read_bytes()
    assert run(env, "fixture-check", "--all") == 0


def test_approve_needs_rendering(env):
    corpus, build, src = env
    assert run(env, "fixture-add", src / f"{ONE}.typ", *imgs(src, ONE)) == 0
    assert run(env, "fixture-approve", ONE) == 2          # never rendered by fixture-check
    assert run(env, "fixture-approve", "inconnue") == 2


def test_selection(env):
    corpus, build, src = env
    for fid in (ONE, TWO):
        assert run(env, "fixture-add", src / f"{fid}.typ", *imgs(src, fid)) == 0
    figs = meca.fixtures(corpus)
    assert meca.select(corpus, build, figs, {})[0] == "all"           # first run
    assert meca.check(corpus, build, [], False, 0.1)["results"] == []
    state = meca.load_state(build)
    assert meca.select(corpus, build, figs, state) == ("selective", [])
    state["fixtures"][ONE] = "old"                                    # source or references changed
    assert meca.select(corpus, build, figs, state) == ("selective", [(ONE, 1)])
    state["globals"] = "old"                                          # version / typst / lib changed
    assert meca.select(corpus, build, figs, state)[0] == "all"


def test_affected_bricks():
    b = lambda f, fam="elements", uses=(): {"file": f, "family": fam, "uses": list(uses)}  # noqa: E731
    bricks = {"spring": b("e.typ"), "mass": b("m.typ"), "chain": b("a.typ", "assemblies", ["spring", "mass"]),
              "big": b("x.typ", "assemblies", ["chain"]), "theme-x": b("t.typ", "themes")}
    src = {"e.typ": "#let _coil(x) = x\n#let spring() = none", "m.typ": "", "a.typ": "", "x.typ": "", "t.typ": "",
           "h.typ": "#let _shared() = none"}
    assert meca.affected_bricks({"e.typ"}, bricks, src) == {"spring", "chain", "big"}
    assert meca.affected_bricks({"h.typ"}, bricks, src) is None           # no brick: helpers
    assert meca.affected_bricks({"t.typ"}, bricks, src) is None           # theme: used without `uses`
    src["m.typ"] = "_coil(1)"
    assert meca.affected_bricks({"e.typ"}, bricks, src) is None           # private helper used elsewhere
    assert meca.calls("chain((0, 0))", {"chain"}) and not meca.calls("mass-chain(", {"chain"})


def fill(tmp_path, theme, value):
    """Colours {(r, g, b)} of a rectangle without outline filled with `value`, or the error of typst."""
    src = f'''#import "/lib.typ": *
#import "@preview/cetz:0.5.2"
#set page(width: auto, height: auto, margin: 0pt, fill: red)
#cetz.canvas(rectangle((0, 0), (2, 2), weight: none, fill: {value}))'''
    out = tmp_path / "fill.png"
    r = subprocess.run(["typst", "compile", "--root", str(meca.ROOT), "--input", f"theme={theme}", "-", str(out)],
                       input=src, capture_output=True, text=True, cwd=meca.ROOT)
    if r.returncode:
        return r.stderr
    im = Image.open(out).convert("RGB")
    return {c for _, c in im.crop((2, 2, im.width - 2, im.height - 2)).getcolors(1 << 24)}


def fill_bytes(tmp_path, value):
    """Image of the fill in bw."""
    fill(tmp_path, "bw", value)
    return (tmp_path / "fill.png").read_bytes()


def test_fills(tmp_path):
    """A zone is the plain tint on screen and in print, a pattern on opaque white in bw, where plain fills are white."""
    for theme in ("screen", "print"):
        assert fill(tmp_path, theme, '("zone", "accent-5")') == fill(tmp_path, theme, '"accent-5"')
    white = (255, 255, 255)
    for style in ("stroke", "guide", "dimension", *(f"accent-{k}" for k in range(1, 12))):
        assert fill(tmp_path, "bw", f'"{style}"') == {white}
        zone = fill(tmp_path, "bw", f'("zone", "{style}")')
        assert white in zone and len(zone) > 1 and all(r == g == b for r, g, b in zone), style
    # neighbouring elements of series(k) have different patterns
    assert len({fill_bytes(tmp_path, f'("zone", series({k}))') for k in range(3)}) == 3
    for bad in ('("hatched", "accent-5")', '("zone",)'):
        assert "is not a style" in fill(tmp_path, "bw", bad)
    for old in ("ecran", "impression", "nb"):                     # unknown theme: an error, never a silent screen
        assert "unknown theme" in fill(tmp_path, old, '"accent-5"')


def test_no_corpus(tmp_path, capsys):
    """Without tests/corpus/ (a clone of the public repository), fixture-check skips, add and approve refuse."""
    missing, build = tmp_path / "corpus", tmp_path / "build"
    m = lambda *a: meca.main(["--corpus", str(missing), "--build", str(build), *map(str, a)])  # noqa: E731
    assert m("fixture-check") == 0
    assert "no corpus" in capsys.readouterr().out
    assert m("fixture-approve", "--all") == 2
    assert m("fixture-add", FIXTURES / "figures" / f"{ONE}.typ", tmp_path / "x.png") == 2
    assert "no corpus" in capsys.readouterr().err
    assert not missing.exists()


@pytest.mark.slow
@pytest.mark.skipif(not (CORPUS / "figures").is_dir(),
                    reason="tests/corpus/ absent: optional private corpus (docs/BRICK.md § 8)")
def test_whole_corpus_at_head(tmp_path):
    """Every fixture against the rendering of the working tree; differences are listed, not just failed."""
    r = meca.check(CORPUS, tmp_path, [], True, 0.1)
    assert r["steps"] == sum(n for _, n in meca.fixtures(CORPUS))
    lines = [f"{x['id']} step {x['step']}: {x['status']}" + (f" {x['diff']:.2f} %" if x["diff"] is not None else "")
             for x in r["results"]]
    assert not lines, f"{len(lines)} difference(s) (report {r['report']}):\n" + "\n".join(lines)


def test_migrate_figures(tmp_path, capsys):
    """Old figure contract -> English names; strings, comments and raw text (tex labels) untouched; idempotent."""
    import migrate_figures as mf
    old = ('// dessin en 2 etapes\n#let etapes = 2\n#let description = "dessin, etape 1"\n'
           '#let dessin(etape: none) = cetz.canvas({\n  reveal(etape, 2, tag((0, 0), tex(`\\etape dessin`)))\n'
           '  plot(step: etape, etape-max: 1)\n})\n')
    new = ('// dessin en 2 etapes\n#let steps = 2\n#let description = "dessin, etape 1"\n'
           '#let drawing(step: none) = cetz.canvas({\n  reveal(step, 2, tag((0, 0), tex(`\\etape dessin`)))\n'
           '  plot(step: step, etape-max: 1)\n})\n')
    assert mf.convert(old) == new and mf.convert(new) == new
    f = tmp_path / "figures" / "a.typ"
    f.parent.mkdir()
    f.write_text(old, encoding="utf-8")
    assert mf.main(["--check", str(tmp_path)]) == 1
    assert mf.main([str(tmp_path)]) == 0 and f.read_text(encoding="utf-8") == new
    assert mf.main(["--check", str(tmp_path)]) == 0
