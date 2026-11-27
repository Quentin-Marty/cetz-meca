# Audit de cetz-meca avant montée en charge (2026-11-27)

Périmètre : le dépôt cetz-meca (93 briques, 11 familles, `src/` ≈ 110 Ko) et son usage réel dans les 102 figures de `/mnt/ntfs/Work/base/figures`. Le reste de la base est couvert par `base/audit/rapport.md`. Git était propre dans les deux dépôts au départ. Scripts, planches et copies de test : `/tmp/claude-1000/-mnt-ntfs-Code-Typst-cetz-meca/d67ad4ed-61ba-40dc-8a04-b0be256e0613/scratchpad/` (`a/` usage, `b/` rendu, `f/` tests à froid). Tokens = octets / 3,5.

## Synthèse

L'architecture est saine. Les couches sont acycliques : themes → primitives → elements/supports → structures/actions → dimensions/graphs → plots → misc/assemblies. Le moteur `plot` est solide, le lint tourne en 0,07 s et la galerie en 5 s ; ce rendu est déterministe (`git status` reste propre après `just gallery`). Les trois IA du test à froid ont toutes produit une brique conforme qui passe le lint du premier coup.

Les vrais défauts sont ailleurs :
1. **Placement des étiquettes et petites tailles** : plusieurs briques posent leur label sur un trait ou débordent quand une longueur est courte, et les figures compensent à la main. 2. **API hétérogène** : `fill`, `side`, `label` et les ancres ont chacun deux ou trois conventions, et les erreurs sont muettes ou cryptiques. 3. **Documentation** : la procédure de création est dispersée en 5 copies, sans règle pour choisir une famille ni contrat écrit des bases communes.

## A. Usage réel (102 figures, script `a/usage.py`)

- 67 briques sur 93 sont appelées. Les 26 jamais appelées sont des sous-motifs (`zigzag`, `band`, `wheel`), des presets de `plots` encore sans usage (`data-series`, `stem-plot`…) ou les accesseurs de thème. Ce n'est pas un problème : **à laisser**.
- Valeurs par défaut surchargées à répétition : `dimension scale: 1` : 14 appels sur 34 (défaut 0,5) ; `plot-dim scale: 0.6` : 5 sur 7 ; `displacement scale: 0.6` : 5 sur 11 ; `displacement tick: none` : 8 sur 11 ; `axis weight: "normal"` : 13 sur 29, et `axes` : 5 sur 6 (défaut "thin") ; 18 appels d'`axis` réécrivent à la main `label-at` + `anchor`, ce qui reproduit exactement le comportement par défaut (ex. `fonction-chapeau.typ:17`) : la doc n'est pas lue ou pas crue.
- Décalages écrits à la main : 103 `tag` sur 190 ont un premier argument en `± 0.x` ; 25 fois, un `node` est suivi de son `tag` décalé (`assemblage-1d.typ:26`, `erreur-df.typ:27`…), car `node` n'a pas de `label:` ; les 5 cotes verticales de la base ont toutes un `anchor`, un `offset` ou un `label-at` corrigé à la main (`tours-couplees.typ:28`, `grille-df.typ:30`…).
- Motif répété sans brique : une matrice en grille (lignes `trace` en boucle, termes `tag`, cadres de blocs) dans `assemblage-1d.typ:32` et `assemblage-desordonne.typ:31` (copies quasi identiques). `just briques matrice|matrix|grille|grid` ne renvoie rien.

## B. Rendu et dimensionnement (planches `b/b1.png`, `b2-1.png`, `b3.png`, `b4.png`)

- **Éléments courts.** `spring` garde n = 5 spires : une tache noire sous 0,6 cm, des dents très espacées à 6 cm. `damper` (cylindre de 0,5) et `block-element` (bloc de 1,7) plus longs que l'élément débordent au-delà de leurs extrémités, sans avertissement (`src/elements/linear.typ:54,85`).
- **Étiquettes sur un trait.** `dimension` fixe `anchor: "north"` et `offset: (0, -0.08)` (`src/dimensions/dimension.typ:16`) : sur une cote verticale ou oblique, le label est posé sur le trait. `mass-chain` avec ressort et amortisseur et h < 1,1 : les deux se chevauchent et `c` est sur le ressort, aussi dans la galerie (`src/assemblies/mass-chain.typ:38-39`). `sprung-bar` incliné : G est sur la barre. `plot` : le `title` chevauche le label de `plot-vline` et celui de `plot-band` (tous deux à h + 0,08 ou 0,15).
- **Paramètres codés en dur.** `unbalanced-disc` place ses labels à des coordonnées fixes (`src/misc/unbalanced-disc.typ:26-28`), faux dès que R ou l'angle changent. `footbridge` place la masse accordée à x = 3,65–4,25 quel que soit `l` (`src/assemblies/footbridge.typ:29`) : elle n'est à mi-portée que pour l = 8. `mass` garde des roues de r = 0,15 qui se chevauchent pour l < 0,6. `fixed-support(normal: (0.707, 0.707))` n'a aucune hachure, sans erreur (c'est documenté « axis-aligned »).
- **Proportions.** À 45°, les labels de `spring` et `damper` touchent le dessin : `linear-element` n'a que 4 ancres (`linear.typ:30`) alors que `_anchor-beyond` en a 8.
- **Légende de `plot`.** Celle de droite ajoute environ 4 cm hors de `size` : `size: "full"` donne une figure de 15 cm et non de 11 cm.
- **Mise à l'échelle.** Un `cetz.draw.scale` dans un canevas réduit les traits mais pas le texte. Aucune figure de la base ne le fait (l'échelle se règle par `echelle=` à l'inclusion) : **à laisser**.
- **Thèmes.** Dans `screen` et `print`, accent-2 = accent-3 = accent-7 = accent-11, accent-1 = accent-6 = accent-10 et accent-5 = accent-8 ; dans `bw`, accent-3 = accent-4. Or la convention écrite en tête de `BRIQUES.md` donne « charge » = accent-2 et « inconnue » = accent-3 : ces deux rôles ont la même couleur dans 8 figures (`oscillateur-1ddl`, `corde-discrete`…). C'est un choix de palette, **à trancher par toi**. `just gallery` ne rend que `screen` ; les PNG bw locaux datent d'avant 6 briques.
- **Messages d'erreur** (19 erreurs typiques, `b/err/`) : 6 sont **muettes** : `style: "accent-12"` ou `"red"` (repli silencieux sur stroke, `styles.typ:26,39`), `left: "clamped"`, une normale non axiale, `node(fill: "accent-1")` (aucun remplissage) ; 9 sont **cryptiques** : « cannot divide by zero » pour une longueur nulle, « cannot destructure string » pour `mass("m1.right")`, « dictionary does not contain key "bold" »…

## C. API et conventions

- **Arguments homonymes à sens divergents.** `fill` : `true | false | "tint"` pour `node`, `callout` et `plot-point`, mais `none | style | ("solid", style) | "paper"` partout ailleurs. D'où les erreurs muettes ou cryptiques (`mass(fill: true)` plante). `side` : `1/-1` (`labeled-arrow`, `linear-element`), `"east"` (`plot-hline`), `"right"` (`ground`). `label` : positionnel pour `dimension`, `plot-dim`, `plot-peak`, `callout` et `flow-box`, nommé pour les 23 autres briques (`dimension(…, label: $L$)` échoue).
- **Ancres.** `id:` n'existe que sur 4 bases (`linear-element`, `mass`, `beam`, `supported-beam`). Seuls `linear-element` et `ground` acceptent une ancre CeTZ (`_resolve`) : `spring("m.right", 2)` fonctionne, mais `force("m.right", 1)` plante (`common.typ:20`).
- **Arguments non transmis.** `spring-damper` refuse `weight` et `id` (`linear.typ:70`). `supported-beam` ne passe pas `style` à ses appuis (`beam.typ:38-40`), ni `torsion-spring` à son `ground` (`torsion-spring.typ:20`).
- **Règles de CLAUDE.md.** `frame(floor: "slab")` impose `"accent-1"` (`frame.typ:35`) et `footbridge` impose `"accent-5"` (`footbridge.typ:30-33`), sans option pour les changer. `footbridge` emploie `"dimension"` comme ombrage (`footbridge.typ:24`). `unbalanced-disc` redessine un `guide` en `trace(dash: "dashed")` (`unbalanced-disc.typ:22`).
- **Commentaires normalisés.** 4 `sig` incomplets : `label-style` (`dimension`), `share` (`plot`), `dash` (`beam`, `supported-beam`). 4 `uses` faux : `plot` (`reveal`), `stem-series`, `span-series` et `mark-series` (`plot-pt`, `plot-x`, `plot-y`) — script `a/uses.py`. Les 89 `// ex:` de briques qui dessinent compilent (`a/ex/`). Les 4 autres sont des `…`, un `etape` venu de la base, et un nombre (`db`).
- **Contradiction.** `curve` expose `sx:` et `sy:` (et son `ex:` les utilise) alors que le lint interdit `sx`/`sy` dans une figure (`tools/briques.py:41`).

## D. Architecture et héritage

- **À laisser : couches et dépendances.** Graphe d'imports par famille sans cycle ; les primitives n'importent que themes ; les presets de `plot` (`_preset`, `presets.typ:6`) sont un bon modèle d'héritage.
- **Motifs dupliqués.** « Ancre du label selon une direction » est codé 5 fois : `labeled-arrow.typ:9` (`_anchor-beyond`), `callout.typ:21`, `linear.typ:30`, `annotations.typ:10` (`_away`), `annotations.typ:41`. « Point + trait de rappel + label » est codé 2 fois : `plot-peak` (`annotations.typ:34`) refait `callout`. « Point + label » est codé 3 fois (`point-mass`, `plot-point`, `sprung-bar`) et manque à `node`.
- **Contrats implicites.** Le corps de `linear-element`, `(at, L, h, style, weight) => (path:) | (span:, draw:)`, n'est décrit que dans le champ `variants:` (`linear.typ:13`). Ni la longueur minimale, ni ce qui est transmis par `..args` (label, side, gap, label-style, style, weight, id) ne sont écrits. Les helpers indispensables (`_add`, `_sub`, `_mul`, `_len`, `_lerp`, `_end`, `_resolve`, `_group`, `_fill`, `_mark`, `_theme`, `_zigzag-points`, `_anchor-beyond`) sont seulement nommés dans `USAGE.md` §5. `_anchor-beyond` est dans `labeled-arrow.typ` et non dans `common.typ`.
- **Choix de famille.** Aucune règle écrite : seule la ligne d'en-tête de chaque `mod.typ` l'indique. `graphs` (axes, déformées) et `plots` se confondent ; `misc` sert de fourre-tout. Créer une famille demande aussi `lib.typ` et `ORDER` dans `tools/briques.py:30`, ce que rien n'indique (test F3).

## E. Coût en tokens

| Lecture | Octets | Tokens |
|---|---:|---:|
| cetz-meca `CLAUDE.md` / `docs/USAGE.md` / `README.md` | 3 082 / 6 259 / 10 857 | 880 / 1 790 / 3 100 |
| `docs/BRIQUES.md` (index complet) / `tools/briques.py` | 17 000 / 13 086 | 4 860 / 3 740 |
| Une recherche `just briques <mot>` (moyenne sur 30, une fiche ≈ 130–230) | ≈ 2 600 | ≈ 740 |
| Base : `CLAUDE.md` + skill `figure` (côté figure) | 15 598 | 4 460 |

- **Recherches** (30 mots, FR/EN, `a/`). Sans résultat alors qu'il fallait trouver quelque chose : `bode` (→ `transfer-plot`) ; `matrice`, `matrix`, `maillage`, `mesh`, `grille`, `grid` (motif réel, cf. A). « Nœud » ne donne pas la même chose que « noeud » (`fold` ne décompose pas œ, `tools/briques.py:47`). Bruit : `cote` → `plot-stack` (« côte à côte ») ; `repère` → `plot-vline`, `tick`, `callout` ; `graphe` ne trouve ni `time-plot` ni `freq-plot`. Le reste est pertinent (ressort, poutre, encastrement, flèche, support…).
- **Procédure de création de brique répétée 5 fois.** Environ 8,4 Ko au total : CLAUDE.md (1,6 + 1,1), USAGE §2–3 (1,7), README (0,4), base `CLAUDE.md` règle 2 (≈ 1,5), skill `figure` étape 3 (2,2). Contradiction : le skill dit « style manquant → `lib/roles.typ` », alors que ce fichier ne fait que réexporter les thèmes de `src/themes/palettes.typ`. Contradiction : CLAUDE.md exige une entrée dans `catalogue.typ`, mais les 24 briques `plots` sont dans `gallery/plots.typ` ; `plot-band`, `plot-hline`, `arc-label`, `beam-cut` et `linear-element` ne sont rendus nulle part.

## F. Test à froid (3 agents neufs, chacun sur sa copie, `f/r1..r3`)

| | F1 option : `node(label:)` | F2 brique fine : patin de Saint-Venant | F3 concept nouveau : matrice en grille |
|---|---|---|---|
| Tokens totaux de l'agent | 92 k (24 appels) | 57 k (13 appels) | 92 k (23 appels) |
| Docs et sources lus | 15 fichiers ≈ 54 Ko ≈ 15 k tok (README, USAGE et `briques.py` en entier) | 7 fichiers ≈ 14 Ko ≈ 4 k tok | 22 fichiers ≈ 79 Ko ≈ 23 k tok (BRIQUES, README, USAGE, `briques.py`, 15 sources) |
| Lint, du premier coup | oui (3 lancements sur 3) | oui (2 sur 2) | oui (4 sur 4) |
| Échecs | 1 test mal écrit | rendu illisible au 1er essai (plaques fondues) ; `sed` sur `catalogue.typ` | 1 compilation (`flatten`) ; 2 retouches visuelles |
| Résultat | option + factorisation de `_away` dans `common.typ` ; migration de `plot-point`, `sprung-bar`, `discrete-mode` (PNG identiques à l'octet) | `friction-slider` sur `linear-element`, propre | `matrix-grid` dans une **nouvelle famille** `matrices` |

Ce que le lint n'a pas détecté, et ce qui manquait pour l'éviter :
- **F2.** Le poids `"thick"` est imposé en dur, parce que la règle « jamais d'épaisseur » contre « poids nommés » est ambiguë. Rien ne protège un élément plus court que ses plaques, faute de contrat de longueur minimale dans `linear-element`. Les valeurs par défaut sont choisies à l'œil, faute d'échelle de référence (taille usuelle d'un ressort, d'une masse).
- **F3.** Il a créé une famille faute de règle de choix, en découvrant `ORDER` en lisant `briques.py`. Il a inventé ses conventions : origine en haut à gauche, indices à partir de 1, zéros en style `guide`. Aucune convention d'origine ni de « texte secondaire » n'est écrite. Il a lu l'index complet et le README.
- **F1.** `point-mass` n'est pas migré : il garde un `offset` public, faute de règle sur la compatibilité. Le sens d'`anchor` est ambigu (« côté du label » dans `plot-point`, point d'ancrage dans `tag`). Il a lu `briques.py` en entier pour ajouter une alerte au lint.
- **Communs aux trois.** Aucun n'a de moyen automatique de voir un chevauchement. Un seul a regardé le thème bw. L'emplacement d'un fichier de test n'est pas documenté (F2 a échoué hors de `--root`). La règle sur le CHANGELOG semble contredire sa section « 0.1.0 — unreleased ». Leur rendu est propre et conforme aux règles, sans duplication sauf `point-mass` en F1.

## G. Garde-fous : ce que `just lint` ne vérifie pas

| Contrôle | Faisable ? | Coût |
|---|---|---|
| Compilation des `// ex:` | oui, 89 sur 93 passent déjà | ≈ 30 lignes, + 3 s |
| `sig` ⇄ paramètres réels, `uses` ⇄ appels réels | oui (`a/sig.py`, `a/uses.py`) ; les faux positifs connus sont les briques passées en valeur | ≈ 40 lignes |
| Couverture de la galerie (toute brique qui dessine est rendue dans un fichier de `gallery/`) | oui | ≈ 10 lignes |
| Non-régression propre au dépôt | déjà implicite : `just gallery` puis `git status` ; à rendre explicite et à étendre à bw | ≈ 5 lignes |
| Label sur un trait | oui en raster (`b/ov/`) : rendu complet vs rendu « texte seul » (poids ≈ 0, aplats blancs) ; détecte 4 défauts connus sur 5, 0 faux positif sur 3 cas propres ; ne voit pas texte sur texte | ≈ 80 lignes, ½ j |
| Duplication de motifs entre briques | seulement heuristique (même suite d'appels) ; peu fiable | non recommandé |

**`just brique-new <famille> <nom> [--base linear-element|plot]` : utile mais modeste.** Il crée le fichier avec un commentaire normalisé pré-rempli et le corps-type de la base, l'export dans `mod.typ` et une ligne dans la galerie. Il évite les essais `sed` de F2 et F3, et rend la création d'une famille explicite. Gain : environ 2 appels et 1–2 k tokens par brique ; effort ≈ 60 lignes.

## Tableau des actions (trié par gain/effort)

« Fig. » = figures de la base dont le rendu change (à revoir dans `figures-check`). Effort :
S < 1 h, M ≈ ½ j, L ≥ 1 j.

| # | Constat → action | Preuve | Gain | Effort | Risque | Fig. |
|---|---|---|---|---|---|---|
| **À corriger** | | | | | | |
| 1 | `dimension` : label orienté selon la cote (`_anchor-beyond`, côté `side`), défaut `scale: 1` | B ; 14/34 `scale: 1` ; 5/5 cotes verticales corrigées à la main | Élevé (prio 1) | S | rendu de toutes les cotes | ≤ 21 |
| 2 | Validation des entrées : style, poids, `head`, `size`, `left/right` inconnus, longueur nulle → `panic` lisible (helper `_check` dans `common.typ`) | 6 erreurs muettes et 9 cryptiques sur 19 | Élevé | S–M | nul | 0 |
| 3 | Éléments courts : n auto selon L pour `spring`, cylindre ou bloc ≤ L pour `damper` et `block-element` ; contrat « longueur minimale » dans `linear-element` | `b1.png` ; erreur reproduite en F2 | Élevé | S | rendu des ressorts si n auto | `spring` : 11 |
| 4 | `mass-chain` : écart ressort/amortisseur calculé sur leur demi-hauteur, et non sur h | galerie, `b3.png` | Moyen | S | faible | à mesurer (5 fig. à ressort + amortisseur) |
| 5 | `plot` : empiler le titre au-dessus des labels de `plot-vline` et `plot-band` | `b4.png` | Moyen | S | faible | ≤ 9 |
| 6 | Commentaires `sig`/`uses` faux (8), `ex` non compilables (4) | C | Faible, mais base des contrôles G | S | nul | 0 |
| **À améliorer** | | | | | | |
| 7 | Une seule référence `docs/BRICK.md` (≤ 2 Ko, un exemple par cas : option, brique fine sur base, brique de primitives, nouvelle famille, contrats de `linear-element` et `plot`, helpers avec signature, choix de famille, poids nommés permis, fichier de test). CLAUDE.md, USAGE, README, base `CLAUDE.md` et skill y renvoient ; contradiction `roles.typ` corrigée | E, F | Élevé (prio 2–3) | M | nul | 0 |
| 8 | Lint : `ex` compilés, `sig`/`uses` vérifiés, couverture de la galerie | G | Élevé (prio 4) | M | nul | 0 |
| 9 | `node(label:, anchor:)` + `_anchor-beyond`/`_away` dans `common.typ` (5 copies → 1) ; `plot-peak` → `callout` | A (25 paires), D ; fait par F1 sans écart de PNG | Moyen | S–M | faible | 0 (migration des 25 paires facultative) |
| 10 | Défauts : `displacement tick: none`, `axis`/`axes weight: "normal"` ; doc d'`axis` claire (label au-delà de la pointe par défaut) | A : 8/11, 13/29, 5/6, 18 réécritures inutiles | Moyen | S | rendu | ≈ 19 (`axis`) + 3 (`displacement`) |
| 11 | Recherche : alias `bode`, `matrice`, `maillage` ; `œ` → `oe` dans `fold` ; retirer « côte à côte » des alias de `plot-stack` | E | Moyen | S | nul | 0 |
| 12 | Brique `matrix-grid` (2 usages réels, F3 en a produit une version ; famille à décider : `blocks` ou nouvelle) et migration des 2 figures | A, F3 | Moyen | M | rendu des 2 figures | 2 |
| 13 | Contrôle raster des labels sur les traits, sur la galerie | G, prototype `b/ov/` | Moyen (prio 1) | M | faux positifs à régler | 0 |
| 14 | Unifier `fill` (`node`, `callout`, `plot-point` acceptent `style` ; `true` = plein) | C | Moyen | M | changement d'API | à mesurer (`node` : 27 fig.) |
| 15 | Ancres partout : `_resolve` dans `labeled-arrow`, `node`, `tag`… ; `id:` sur `spring-damper` ; transmettre `weight`, `style` | C | Moyen | M | faible | 0 |
| 16 | Styles imposés → options : `frame` slab, `footbridge` ; `footbridge` paramétré par `l` ; labels d'`unbalanced-disc` calculés | B, C | Faible | S | rendu | 3 |
| 17 | `just brique-new` | G, F2, F3 | Faible à moyen | S | nul | 0 |
| 18 | `just gallery` rend aussi bw ; la non-régression = `git diff --stat gallery/` | B | Faible | S | nul | 0 |
| **À laisser tel quel** | | | | | | |
| 19 | Couches, absence de cycle, moteur `plot` et presets, performances, briques non utilisées, `scale` dans le canevas, conventions de `side` (documenter suffit) | D, A, B | — | — | — | — |
| **À trancher (toi)** | accent-2 = accent-3 (charge = inconnue) en screen et print ; accent-3 = accent-4 en bw | B | | S | rendu | 8 |

## Parcours d'une IA qui ajoute une brique

| Étape | Mesuré (F1–F3) | Cible |
|---|---|---|
| 1. Règles | CLAUDE.md + justfile + souvent README + USAGE : 4–21 k octets | CLAUDE.md réduit à un renvoi + `docs/BRICK.md` : ≈ 3 k octets |
| 2. Trouver quoi réutiliser | 1–5 `just briques`, parfois `BRIQUES.md` en entier (17 k) | 2–3 `just briques` (alias complétés) : ≈ 2 k |
| 3. Base et helpers | 2–15 sources, `briques.py` en entier dans 2 cas sur 3 | la base voisine (≈ 5 k) ; helpers et contrats dans `BRICK.md` |
| 4. Squelette, export, galerie | `sed`/python à la main, 1 échec | `just brique-new` |
| 5. Vérifier | lint + gallery + lecture du PNG entier (≈ 2,5 k tok), 1–3 tours | lint (ex, sig, uses, couverture, labels sur traits) + vignette recadrée de la brique (≈ 0,5 k tok) |
| Docs et sources lus | 4 k / 15 k / 23 k tokens | ≈ 3–4 k tokens |
| Total de l'agent | 57–92 k tokens, 13–24 appels | ≈ 35–45 k (estimation), ≈ 10 appels |

## Lots proposés (indépendants, un à la fois)

- **L1 — Étiquettes et petites tailles** (actions 1, 3, 4, 5, puis 9). Rendu de nombreuses figures modifié : planches `figures-check` à valider.
- **L2 — Erreurs lisibles** (2) : aucun rendu modifié.
- **L3 — Garde-fous** (6, 8, 13, 18) : aucun rendu modifié ; `audit/` ajouté à `exclude` dans `typst.toml`.
- **L4 — Documentation unique** (7, 11, 17) : côté base, seuls `CLAUDE.md` et le skill raccourcis avec renvoi.
- **L5 — Défauts et API** (10, 14, 15, 16) : changements d'API, migration des figures dans le même lot.
- **L6 — `matrix-grid`** (12), après ta décision sur la famille.
- **Hors lot** : la palette (accent-2 / accent-3), ta décision.

Ordre conseillé : L2 → L3 → L1 → L4 → L5 → L6. Les garde-fous d'abord, pour que les lots suivants soient vérifiés automatiquement.

