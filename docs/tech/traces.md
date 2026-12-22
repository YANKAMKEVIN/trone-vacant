# Tracé des routes : la méthode

Demande de Kevin (10 décembre) : les routes ne doivent plus être des lignes droites. Un lieu en
plein air qui se parcourt (sentier, forêt, piste, gorge) porte une section `trace` dans
`data/lieux/<id>.json` : des **voies** courbes avec leur hauteur, des **clairières** plates, des
**ravins**, un **talus**, des **hautes herbes**, une **bordure** semée et des **trouvailles**. Le
moteur en tire le terrain, le chemin peint, les bords invisibles et l'habillage. Les salles et
les places (cour d'armes, École, Cercle) n'en ont pas besoin : elles gardent leur sol plat.

Appliqué au Sentier des brumes et à la Forêt des brumes (chapitre 1), à la forêt du fleuve
(prologue, sans relief ni bornes : le passage discret ne change pas).

## Ce que doit offrir une route (grille de conception)

Inspirée des bons RPG d'aventure : une route se lit d'un coup d'œil, mais elle récompense celui
qui regarde autour. Pour chaque lieu tracé, viser au moins :

| Élément | Rôle (`role`) | Ce qu'il apporte | Règle |
|---|---|---|---|
| Route principale | `principale` | le fil de l'histoire, jamais droite plus de 8 m | une seule par lieu ; virages lisibles, la suite se devine |
| Fausse route | `cul_de_sac` | la curiosité payée | finit sur une **trouvaille** ou une vue, jamais sur rien |
| Belvédère | `belvedere` | une respiration, voir où l'on va ou d'où l'on vient | monte un peu ; regarde vers un repère (École, vallée) |
| Raccourci, contournement | `raccourci` | un autre choix : prendre un poste à revers, couper une boucle | rejoint la principale ; souvent par les **hautes herbes** |
| Fourche | `fourche` | deux chemins qui se valent | les deux mènent quelque part |
| Pont | `pont` (`suspendu`) | franchir une ravine | le sol plonge dessous ; plat |
| Dénivelé | hauteur des points | montées, descentes, paliers | pente ≤ 0,35 ; marche ≤ 0,3 m au bord d'une clairière |
| Clairière | `clairieres` | palier : combat, scène, arrivée | plate ; tout terrain de combat est une clairière |
| Hautes herbes | `herbes` | l'infiltration : le guet voit Kamé à 2,5 m s'il marche | sur le chemin d'approche d'un poste ennemi |

Ce que ça ne doit pas devenir : un labyrinthe (une seule principale, la suite toujours visible),
des allers-retours vides (chaque détour paie), des combats en pente.

## Les données

```jsonc
"trace": {
  "voies": [
    {"id": "montee", "role": "principale", "surface": "sentier", "largeur": 2.6, "accotement": 1.0,
     "zone": "sentier_brumes", "points": [[0, 29.5, 0], [3.5, 23, 0.5], [8, 16.5, 1.2]]},
    {"id": "pont", "role": "pont", "depuis": "montee", "suspendu": true, "surface": "pont",
     "zone": "pont_de_corde", "points": [[-9.5, -0.5, 3.4], [-15.8, -0.7, 3.4]]}
  ],
  "clairieres": [{"id": "parvis", "centre": [0, -26], "rayon": 5.6, "y": 6.0}],
  "ravins": [{"id": "ravine", "points": [[-13, 20], [-13, -24]], "largeur": 4.6, "profondeur": 9}],
  "herbes": [{"id": "herbes_poste_1", "centre": [-2.6, 14], "rayon": 2.4}],
  "nages": [{"id": "bras", "centre": [0, -2], "rayon": 7.5}],
  "talus": {"hauteur": 3.2, "largeur": 6.0, "bruit": 0.9},
  "marge": 14.0,
  "bornes": true,
  "bordure": [{"batisse": "rocher", "ecart": [0.2, 2.2], "pas": 4.2, "hauteur": [0.5, 1.2]},
              {"modele": "res://…/fougere.glb", "ecart": [0.2, 2.5], "pas": 9, "dense": true}]
},
"trouvailles": [{"id": "eboulis", "position": [15.6, 4.6], "modele": "res://…/jarre.glb",
                 "hauteur": 0.7, "objet": "baume", "quantite": 2}]
```

- **Points** `[x, z]` ou `[x, z, y]` : la courbe (Catmull-Rom centripète) passe par chacun ; y = la
  hauteur du sol, interpolée le long de la courbe.
- **Largeur** = le chemin peint ; **accotement** = la bande où l'on marche encore de chaque côté.
- **Clairière** = palier : dans son disque, sa hauteur l'emporte. Une voie qui la traverse arrive
  à sa hauteur (contrôlé : marche ≤ 0,3 m).
- **`depuis`** : la voie ou la clairière d'où part une branche (son premier point y est).
- **Talus** : hors du praticable le sol monte (`hauteur` sur `largeur` mètres) et ondule (`bruit`) ;
  `chute` mètres de retombée sur les `retombee` derniers mètres avant le bord du terrain (pas de
  plateau au bord : le bord naturel du lointain prend la suite, `docs/tech/lointain.md`).
- **Ravins** : creusent le sol visible ; sous un pont `suspendu`, on marche sur le pont et on voit
  le vide. Un grand ravin hors du lieu fait une vallée sous un belvédère. Un ravin `"nage": true`
  est un lit d'eau ouvert au joueur, qui y nage (`docs/tech/exploration.md`, lot 7).
- **`nages`** : disques où l'eau (zone de surface `eau`) est ouverte au joueur, qui y nage ; le sol
  garde sa hauteur (fond sous l'eau) et ce n'est pas du praticable (personnages, trouvailles). Un
  bassin touche le chemin en un seul endroit (pas de raccourci à la nage), sauf `"traversee": true`
  (un bras d'eau voulu) ; propositions : `godot --headless --path . -s tools/traces/nages.gd -- <lieu>`.
- **`bornes`** : vrai = des bords invisibles suivent le praticable ; faux = les murs du lieu
  seuls (forêt du fleuve).
- **`zone`** d'une voie : le milieu du climat sur le chemin (guet, vitesse : `sentier_brumes`,
  `pont_de_corde`) ; les hautes herbes donnent la zone `hautes_herbes`.
- Tout ce qui se pose au sol (objets, bâtisses, torches, personnages, gardes, terrains de combat,
  Kamé à l'arrivée) prend la hauteur du terrain : dans les données, `y` reste une hauteur
  au-dessus du sol.

- **`lissage`** (passes), **`usure`** (terre battue peinte), **`prairie`** (touffes) : village en relief
  sans bornes, voir `docs/tech/vitrine_kelenga.md`.

## Le code

| Couche | Fichier | Rôle |
|---|---|---|
| Logique | `core/world/trail_layout.gd` | [TrailLayout] : voies, courbes, praticable, hauteur, paliers, validation |
| Logique | `core/world/trail_field.gd` | [TrailField] : grille d'un mètre (distance au bord, hauteur, sol visible), contour, semis |
| Logique | `core/world/finds.gd` | [Finds] : trouvailles prises une fois (drapeau `trouvaille.<lieu>.<id>`, aucun champ de sauvegarde nouveau) |
| Jeu | `game/world/trail_builder.gd` | terrain (maillage + carte de hauteurs), chemins peints, bords invisibles, pose au sol |
| Jeu | `game/world/trail_terrain.gdshader` | herbe sur le plat, roche sur les pentes |
| Jeu | `game/world/grass_sway.gdshader` | le vent couche les brins en vagues (amplitude 0,09 m en pointe, phase par touffe) [D] |
| Jeu | `game/world/trail_dressing.gd` | hautes herbes, touffes, bordure semée (décor dense masqué au niveau bas) |
| Jeu | `game/world/find_spots.gd` | trouvailles : modèle, lueur d'or, PRENDRE / OUVRIR |
| Lieu | `RoomLayout.ground_y(x, z)` | la hauteur du sol, 0 dans une salle sans tracé |

Perf (mesurée par `SceneStats` en test, aux trois niveaux) : terrain ≈ 12 500 triangles en un
appel, chemins et semis en un appel chacun ; la bordure de fougères est clairsemée (8 600
triangles par fougère). Le terrain est calculé au chargement (≈ 0,3 s sur ordinateur).

## Faire un nouveau lieu tracé (chapitres suivants)

1. **Dessiner** sur papier (ou d'après l'image cible) : la principale, ses virages, un ou deux
   détours qui paient, les paliers des scènes et des combats, où l'on monte et où l'on descend.
2. **Écrire** la section `trace` et la taille du lieu (laisser 3 m entre les voies et le bord).
3. **Vérifier** : `godot --headless --path . -s tools/traces/verifier.gd -- <lieu>` (problèmes,
   hauteur de chaque voie au bord des clairières).
4. **Placer** les grands objets avec `tools/traces/semis.gd -- <lieu> <min> <max> <pas> [graine]`
   (propositions hors du praticable), à recopier et choisir dans `props`.
5. **Recaler** déclencheurs, acteurs, terrains de combat (dans une clairière, ennemis sur le
   chemin), trouvailles ; chemin du bot : `tools/traces/chemin_bot.gd -- <lieu> <voie> [pas]`.
6. **Tester** : `tools/test.sh -f traces,chapitre1` (tout sur le praticable, combats sur des
   paliers, bords qui retiennent, trouvailles), le bot du chapitre, puis les captures
   `tools/capture/capture_traces.gd` (vue de haut et vues au sol).

## Valeurs par défaut [D]

Pas des courbes 0,5 m ; case du terrain 1 m ; pente maximale 0,35 ; marche maximale 0,3 m ; bord
du chemin qui ondule de ±12 % ; chemin à 8 cm au-dessus du terrain ; roche dès que la pente
dépasse 0,18 (pleine à 0,42) ; hautes herbes 2,2 touffes/m², 0,85 à 1,15 m ; touffes des bords
tous les 0,7 m ; lueur des trouvailles or `e8c25a` ; textes « Trouvé : … » (`data/ui/trouvailles.json`).
Trouvailles du chapitre 1 : Sentier (2 baumes à l'éboulis, un sel de réveil sur l'éperon, 30
cauris au belvédère), Forêt (un tonique dans la souche creuse, 40 cauris au belvédère).
