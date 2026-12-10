# Récolte, foyer et forge

Dernier lot du climat (« Climats et milieux » v1, décision de Kevin du 9 décembre : une récolte
légère, une poignée de points PRENDRE par lieu, qui reviennent après un repos au foyer ; remèdes
et torches au foyer ; rangs d'arme à la forge) et dossier des systèmes v0 (cinq rangs par arme,
chaque province en forge un, payés en Cauris).

## Architecture

| Couche | Fichiers | Rôle |
|---|---|---|
| Données | `data/artisanat/artisanat.json` | recettes du foyer, rangs de forge (coût, bonus), textes |
| Données | `recolte` de `data/lieux/<lieu>.json` | points PRENDRE : `id`, `objet`, `quantite`, `position` [x, z], `si` |
| Données | `data/partie/objets.json`, `data/battle/objets.json` | matières (sorte `materiaux`, onglet Récolte du Sac), torche de résine (objet de combat qui joue `lancer_torche`) |
| Logique | `core/craft/` | [CraftCatalog], [Harvest] (points, prise, repousse), [Hearth] (repos, attendre), [Crafting], [ForgeRules] |
| Logique | `core/party/battle_bag.gd` | [BattleBag] : objets du combat = prêtés par la rencontre + sac ; le sac paie ce qui a été pris |
| Scène | `game/camp/` | [CampLayer] (écrans sur les étapes `feu` et `forge`), [FoyerScreen], [ForgeScreen], [HarvestSpots] (scintillement, PRENDRE), [CampWidgets] |
| Sauvegarde | v5 | `recolte` (lieu → points pris) et `party.membres.<id>.rangs` ; v4 → v5 : récolte vide, aucune arme forgée ; témoin `tests/fixtures/save/v5.json` |

Une scène ouvre l'écran : `{"evenement": "feu"}` (foyer) ou `{"evenement": "forge", "rang": n}`.
Le foyer du Refuge des Maîtres (`ch1_foyer`) ouvre l'écran du foyer ; l'arrivée au Refuge
(`ch1_02_foyer`, événement `foyer`) soigne et fait revenir la récolte.

## Règles [D]

- Points du chapitre 1 : Sentier des brumes 2 résines, Forêt des brumes 2 herbes et 1 résine,
  École 1 herbe, Cercle des Rois 1 herbe. Le minerai attend la Forge du sommet (chapitre 2).
- Un point pris le reste jusqu'au prochain repos ; sac plein pour la matière → le point reste.
- Recettes : baume = 2 herbes ; remède = 2 herbes + 1 résine ; torche = 2 résines.
- Torche de résine : en combat, lancée sur un ennemi (feu, puissance 70, recul 0,5, atteint le
  second rang, compte comme un tir).
- Forge : +8 % de puissance par rang aux techniques de l'arme (alliés seulement) ; rang 1 =
  3 minerais + 60 Cauris, puis 150, 300, 500, 800 Cauris (coûts des rangs 2 à 5 provisoires, en
  attendant les matières des provinces). La forge des Monts va au rang 1.
- ATTENDRE : moment suivant (nuit → matin), le lieu se refait sous la nouvelle lumière ; une
  étape « lieu » du récit qui fixe un moment l'emporte ensuite.
- Combat : les objets prêtés par la rencontre partent en premier ; le reste vient du sac et en
  est retiré à la fin.
- Scintillement : 7 grains sans lumière, couleur de la matière ; aucun modèle 3D pour l'instant.

## Lancer et vérifier

```bash
tools/test.sh -f craft,camp,battle_bag,save_fixtures
tools/bot.sh banc_foyer --depart=banc_foyer      # récolte, foyer, forge, sac et rang vérifiés
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 \
  -s tools/capture/capture_foyer.gd                # captures du foyer, de la forge, du Sac
```

Le banc d'essai `banc_foyer` (volumes neutres) sert à valider la technique de la forge avant
la vraie Forge du sommet du chapitre 2.
