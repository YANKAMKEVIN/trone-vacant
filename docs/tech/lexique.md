# Lexique d'Ekondo

_14 décembre 2026. Seconde moitié du chantier n° 8 de `docs/design/a-voir-apres.md` (le
bestiaire est fait, `docs/tech/bestiaire.md`)._

Quatrième onglet des Chroniques (`Lexique`, après Le récit, Secrets et Visages). Il explique les
mots du monde au fil de l'histoire : lieux, peuples et maisons, choses, nature, coutumes et savoirs.
Rien ne s'y modifie.

## Ce que voit le joueur

- **Liste à gauche** : les mots trouvés, par ordre alphabétique sans l'article (« L'Allégeance »
  se range à A, « Les Voies » à V), la catégorie à droite de la ligne.
- **Page à droite** : la catégorie, le mot, puis ses lignes ; en bas, « 8 mots sur 35 ».
- **Un mot paraît quand sa première ligne tient**, et grandit avec l'histoire : la clé de l'Aube
  au prologue, sa veine turquoise dans les mines, ses deux moitiés au gué. Les choix laissent leur
  trace (le Grand Fourneau éteint ou ses lames fêlées).

## Données : `data/chroniques/lexique.json`

- `categories` : identifiant → nom affiché (`lieu`, `gens`, `chose`, `nature`, `coutume`).
- `entrees` : `{id, mot, categorie, lignes: [{si, texte}]}`. Les conditions « si » sont celles
  des scènes (`StoryScene.holds`, avec `|`, `&`, `!`, `=`), comme les Visages.
- `textes` : « aucun », « compte ».
- **Règle d'écriture** : le lexique ne nomme ni Sika ni Alma (il se lit avec l'un ou l'autre
  héros, et Sika ne devient Alma qu'au chapitre 11) ; les mots déjà traduits dans le glossaire
  (`docs/tech/traduction.md`) font foi en anglais.
- `tools/check_data.py` (`check_data_recit.py`) refuse un mot en double, une catégorie inconnue,
  une scène ou un secret cités qui n'existent pas, ou une scène qui se rejoue.

## Code

- `core/chronicles/chronicles_model.gd` — `lexicon(flags)`, `lexicon_size()`, `lexicon_text()`,
  `sort_key()` (sans article ni accent). Cache `_lexicon` dans `I18n.CACHES`.
- `game/ui/menu/chronicles_screen.gd` (onglet) et `chronicles_page.gd` (`show_word`).

## Vérifier

```bash
tools/test.sh -f lexicon,chronicles
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 -s tools/capture/capture_menus.gd   # chroniques_lexique.png
```

## Valeurs par défaut [D]

**Les 35 mots et leurs textes français et anglais sont [D], à valider par Kevin** (choix des mots,
ton, ce que chaque ligne révèle et quand). Catégories en cinq ; ordre alphabétique plutôt que par
catégorie ; quatrième onglet des Chroniques plutôt qu'un médaillon de plus.

## Captures

![Lexique, français](captures/lexique_fr.png)
![Lexique, anglais](captures/lexique_en.png)

Bug vu à la capture : avec quatre onglets, « THE STORY » était coupé. L'onglet devient « Récit » /
« Story » (huit lettres au plus, `test_four_tabs_fit_their_segments`).
