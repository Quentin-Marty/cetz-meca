set shell := ["bash", "-cu"]
py := "python3"

# List the recipes
default:
    @just --list

# Check every brick (normalised comment, known `uses`, no cycle) and the gallery; regenerate docs/BRIQUES.md
lint:
    {{py}} tools/briques.py --lint --figures gallery --out docs/BRIQUES.md

# Brick index, or the bricks matching a word (name, family or alias, French or English)
briques *word:
    {{py}} tools/briques.py --figures gallery --out docs/BRIQUES.md {{word}}

# Render every gallery file to PNG (theme: screen, print, bw)
gallery theme="screen":
    for f in gallery/*.typ; do typst compile --root . --input theme={{theme}} --ppi 130 "$f" "${f%.typ}{{ if theme == "screen" { "" } else { "-" + theme } }}.png"; done

# Skeleton of a new brick (file, export, gallery entry): just brique-new <family> <name> [primitives|linear-element|plot]
brique-new family name base="primitives":
    {{py}} tools/brique_new.py {{family}} {{name}} --base {{base}}

# Labels drawn on a line in the gallery (raster check of gallery/catalogue.typ and gallery/plots.typ)
overlap:
    {{py}} tools/overlap.py

# Every check before handing a change over: lint, gallery (screen; bw compiled in build/), labels on lines,
# fixtures (when tests/corpus is there), then the gallery images that changed (review them: an unintended change is a regression)
check:
    just lint
    just gallery
    for f in gallery/*.typ; do typst compile --root . --input theme=bw "$f" "build/$(basename "${f%.typ}")-bw.pdf"; done
    {{py}} tools/overlap.py
    uv run meca fixture-check
    @git status --short gallery/ | grep png || echo "gallery images unchanged"

# Replay the non-regression corpus tests/corpus, an optional private clone, skipped when absent (selective without id,
# --all for everything); differences in build/fixtures/index.html
fixtures *args:
    uv run meca fixture-check {{args}}

# The last rendering of a fixture becomes its reference — only after looking at build/fixtures/index.html
fixture-approve id:
    uv run meca fixture-approve {{id}}

# Add a fixture: resolved figure (labels expanded) + one image per step; --replace for an existing id
fixture-add figure +images:
    uv run meca fixture-add {{figure}} {{images}}

# Regenerate docs/BRIQUES.md
docs:
    {{py}} tools/briques.py --figures gallery --out docs/BRIQUES.md > /dev/null

# Install the repository as the local package @local/cetz-meca:<version> (symbolic link, once per machine)
install-local:
    v=$(grep '^version' typst.toml | cut -d'"' -f2); d=~/.local/share/typst/packages/local/cetz-meca; mkdir -p $d && ln -sfn "$PWD" $d/$v && echo "@local/cetz-meca:$v → $PWD"
