# Bestiaire

_14 décembre 2026. Chantier n° 8 de `docs/design/a-voir-apres.md` (bestiaire ; le lexique
d'Ekondo et les services Play Games restent à part)._

Un écran du menu du royaume (septième médaillon, empreinte gravée) recense les ennemis et la
faune rencontrés. Il s'ouvre après la nuit du palais (`prologue.fini`, comme les Chroniques).

## Ce que voit le joueur

- **Quatre onglets** : Bêtes, Hommes d'armes, Redoutables (bêtes uniques et épreuves), Faune.
  Compte « 12 sur 83 » en haut, et sous le médaillon du menu.
- **Grille de portraits** (cases de 136 px, cible tactile ≥ 128) ; une entrée jamais vue est une
  case sombre marquée de l'empreinte, sans nom.
- **Page** : le modèle 3D du combat qui tourne lentement (le doigt le fait tourner), portrait
  peint au niveau bas ou pour les nuées ; régions, victoires, faiblesses, lore, chiffres.

| Palier | Quand | Ce qui s'ajoute |
|---|---|---|
| inconnu | jamais combattu (ou aperçu, pour la faune) | « Inconnu », rien d'autre |
| vu | au premier combat, même perdu | nom, portrait, modèle, régions, faiblesses déjà révélées |
| connu | 1 victoire [D] | la ligne de lore |
| étudié | 3 victoires [D] | niveau, caractéristiques, frappe et techniques, résistances |

Les **faiblesses** se montrent dès qu'un combat les révèle (au toucher ou par la Vision), et
restent connues : un combat suivant les affiche d'emblée (`Battle.bestiary` reçoit celles de la
partie). La **faune** est connue dès qu'une bête ou un oiseau de `data/monde/faune.json` passe à
moins de 25 m de Kamé [D] ; elle n'a pas de chiffres (« Paisible »).

## Données : `data/bestiaire/bestiaire.json`

- `entrees` : une par nom d'ennemi (les profils de combat du même nom sont regroupés : le Soldat
  de la Lance du prologue et celui du siège), avec `categorie`, `profils`, `regions`, `lore`. Nom,
  portrait et modèle viennent du profil (le plus fort déjà vu pour les chiffres). Les entrées de
  faune portent `faune` (espèce), `nom`, `figure`, `portrait`.
- `exclus` : profils hors bestiaire — personnages qui ont leur visage dans les Chroniques
  (Owona, Massamba, Modou, les jumeaux adverses…), objets d'exercice, combats d'essai [D].
  `test_bestiary` refuse un ennemi posé dans un lieu qui n'a ni entrée ni exclusion.
- `seuils`, `textes`. **Les 83 lignes de lore sont [D], à valider par Kevin.** Les petits vols,
  nuées d'insectes et poissons de la faune attendent leurs corps (lot F2) pour entrer.

## Code

- `core/bestiary/bestiary_log.gd` — [BestiaryLog], les faits gardés dans la partie (clé
  `bestiaire`) : `combat` (profil → vus, vaincus, faiblesses), `faune` (espèce → vrai).
- `core/bestiary/bestiary_model.gd` — [BestiaryModel] : onglets, lignes, paliers, page.
- `core/bestiary/bestiary_backfill.gd` — reprise d'une partie d'avant la v8.
- `core/battle/battle_report.gd` — le bilan liste `ennemis` (`{id, vaincu}`) ; vaincu = tombé,
  rendu ou tenu jusqu'au bout d'une épreuve gagnée.
- `game/battle/encounter_field.gd` (et `_2d`) — faiblesses données au combat, bilan retenu.
- `game/world/fauna/fauna_layer.gd` — note les espèces aperçues.
- `game/ui/menu/bestiary_screen.gd`, `bestiary_tile.gd`, `bestiary_page.gd`,
  `bestiary_turntable.gd` (SubViewport à part, fond transparent, MSAA 2×, seulement écran ouvert).

## Sauvegarde v8 (à valider seule sur téléphone)

`SaveMigrations` 7 → 8 : une partie existante reçoit un bestiaire tiré de ses drapeaux
`issue.<groupe>` / `combat.<groupe>` et des groupes des lieux (`data/battle/placements/`).
Prudent : un nom de groupe partagé entre lieux ne compte que les ennemis communs, pas de renforts,
personne de vaincu après une fuite ou une chaîne. Les faiblesses ne se devinent pas. Témoin
`tests/fixtures/save/v8.json`.

## Vérifier

```bash
tools/test.sh -f bestiary,save_fixtures,menu
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 -s tools/capture/capture_bestiaire.gd
```

## Valeurs par défaut [D]

Seuils 1 et 3 victoires ; ouverture à `prologue.fini` ; grille 4 colonnes, cases 136 px ;
modèle : tour en 24 s, champ 30°, marge 1,18, départ de trois quarts (−0,6 rad), lumière chaude
de face et contre-jour turquoise ; regard de la faune tous les 0,5 s à 25 m ; menu en 4 + 3.
