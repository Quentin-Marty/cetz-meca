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

# Regenerate docs/BRIQUES.md
docs:
    {{py}} tools/briques.py --figures gallery --out docs/BRIQUES.md > /dev/null

# Install the repository as the local package @local/cetz-meca:<version> (symbolic link, once per machine)
install-local:
    v=$(grep '^version' typst.toml | cut -d'"' -f2); d=~/.local/share/typst/packages/local/cetz-meca; mkdir -p $d && ln -sfn "$PWD" $d/$v && echo "@local/cetz-meca:$v → $PWD"
