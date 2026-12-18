#!/usr/bin/env python3
"""Migration of figure files to the English contract of cetz-meca: `#let etapes = N` -> `#let steps = N`,
`#let dessin(etape: none)` -> `#let drawing(step: none)`, and every use of these three names. Strings, comments
and raw text (the labels of tex(`…`) included) are left as they are. Idempotent.

  python3 tools/migrate_figures.py <file or dir>…           # rewrite in place (dir: every *.typ below it)
  python3 tools/migrate_figures.py --check <file or dir>…   # exit 1 when a file still uses the old names
"""
import re
import sys
from pathlib import Path

RENAME = {"etapes": "steps", "etape": "step", "dessin": "drawing"}
# raw text, string, comment, or a whole identifier (Typst identifiers may hold hyphens)
TOKEN = re.compile(r'(`+)[\s\S]*?\1|"(?:[^"\\\n]|\\.)*"|//[^\n]*|/\*[\s\S]*?\*/|(?<![\w-])[A-Za-z_][\w-]*')


def convert(text: str) -> str:
    return TOKEN.sub(lambda m: RENAME.get(m[0], m[0]), text)


def files(paths):
    for p in map(Path, paths):
        yield from sorted(p.rglob("*.typ")) if p.is_dir() else [p]


def main(argv=None) -> int:
    args = sys.argv[1:] if argv is None else argv
    check = "--check" in args
    old = []
    for f in files(a for a in args if a != "--check"):
        text = f.read_text(encoding="utf-8")
        new = convert(text)
        if new != text:
            old.append(f)
            if not check:
                f.write_text(new, encoding="utf-8")
            print(f)
    return 1 if check and old else 0


if __name__ == "__main__":
    sys.exit(main())
