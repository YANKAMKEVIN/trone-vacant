# Le lointain (voie C, lot C1)

Étude « face à Expedition 33 », voie C (l'exploration et les routes). Remarque de Kevin du
11 décembre : chaque lieu se lit comme un conteneur, sans profondeur au loin. Le lot C1 met un
lointain autour des lieux en plein air du chapitre 1 (Monts Voilés), sans toucher au praticable.

## Ce qu'on voit

- **Anneaux de silhouettes** autour du lieu, sans collision ni ombre : pins (trois rangs de
  triangles à deux pans, sous-bois plus sombre), contreforts, crêtes, sommets enneigés. Chaque
  silhouette est éclairée par la lumière du moment puis voilée vers la couleur du brouillard selon
  sa distance ; ses pieds se fondent dans la mer de nuages (brouillard de hauteur peint dans les
  sommets, fondu horizontal).
- **Mer de nuages** sous les lieux, qui suit la caméra : sous l'horizon, la vue ne tombe jamais
  dans le vide.
- **Relief commun à la région** : massifs (cloches) sur un fond bosselé ; chaque lieu a sa place
  dans la région (section `lointain` du lieu : `origine` [x, z], `altitude`, `cap_deg`), si bien
  que les mêmes crêtes reviennent au même endroit d'un lieu à l'autre.
- **Repère des Monts** [D, choix de Kevin en attente] : la Forge du sommet, un pic au nord-est,
  sa fumée le jour, sa lueur le soir et la nuit. Entre 3 et 14° au-dessus de l'horizon depuis
  chaque lieu (test), là où la caméra de jeu le voit sans lever les yeux.
- **L'École vue de loin** : bâtie comme le décor courant ([KitBuildings], textures de
  `ecole_monts`) sur son éperon, sans collision ; visible du Sentier et de la Forêt, cachée dans
  l'École, la cour d'armes et le Cercle des rois. Fenêtres allumées le soir et la nuit.
- **Panorama peint** à 360° derrière tout (bande 8:1 sur un cylindre qui suit la caméra, teintée
  par le moment, fondue dans la brume en bas et dans le ciel en haut) : branché, absent tant que
  `panorama.texture` est vide (génération Kling soumise à Kevin).
- Les panneaux « nuages » plats de l'École et du Cercle des rois sont retirés.
- Le Sentier des brumes s'ouvre à l'est : la ravine « vallée » est élargie et plonge jusqu'au bord
  du lieu, et le belvédère donne enfin sur la vallée au lieu d'un talus (seul changement de tracé ;
  chemin, combats et bot inchangés).

## Données et code

| Où | Quoi |
|---|---|
| `data/lointain/<region>.json` | relief, anneaux, voile, lumière, mer de nuages, repère, bâtiments vus de loin, panorama |
| `data/lieux/<id>.json` → `lointain` | place du lieu dans la région |
| `core/world/far_layout.gd` | [FarLayout] : relief, profils des anneaux, arbres, repère, bâtiments (logique pure) |
| `game/world/far_scenery.gd` | [FarScenery] : anneaux, mer, panorama, suivi de la caméra, couleurs du moment |
| `game/world/far_landmarks.gd` | [FarLandmarks] : pic, fumée, lueur, École |
| `game/world/far_panorama.gdshader` | bande peinte |
| `tools/capture/capture_lointain.gd` | vues à la caméra de jeu (6 m derrière Kamé) |
| `tests/unit/test_far_layout.gd`, `tests/integration/test_lointain.gd` | critères du lot |

Ajouter le lointain à un lieu : une section `lointain` (origine, altitude, cap) ; à une région :
un fichier `data/lointain/<region>.json` (copier celui des Monts, régler relief et couleurs).

## Coût

Environ 7 000 triangles opaques sans lumière et 41 appels de dessin (dont l'École), aucune ombre,
aucun calcul par image hormis le suivi de la caméra. Budget des trois niveaux tenu dans les six
lieux (test). La caméra suiveuse voit à 2 400 m quand le lieu a un lointain (80 m sinon).

## Valeurs [D]

Distances des anneaux (45, 190, 400, 760 m au-delà du bord), voile (portée 500 m, entre 0,15 et
0,68), mer de nuages à -52 m, place des lieux dans la région (École au centre, cour d'armes à
l'ouest, Cercle au nord à +10 m, Sentier au sud à -4 m, Forêt plus bas à -16 m), Forge du sommet
à 740 m au nord-est.

## À valider sur le S24

Depuis le Sentier : l'École en haut, les crêtes, la vallée au belvédère ; aucune vue sur un bord
vide ; 60 images/s au niveau haut. Ensuite C2 (bords naturels), C3 (arrivées et seuils),
C4 (rencontres de route).
