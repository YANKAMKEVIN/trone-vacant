# Mode photo

_Lot du 14 décembre 2026 (manque n° 12 de `docs/design/a-voir-apres.md`)._

## Ce que voit le joueur

- **Ouverture** : médaillon **Photo** du menu du royaume (huitième, grille 4 + 4), en exploration
  dans un lieu 3D. Le bouton du menu est caché en combat et pendant une scène, donc le mode photo
  aussi ; il n'existe pas dans le Trône vacant 2D (le médaillon y est absent).
- **Le monde reste figé** (pause de l'arbre ouverte par le menu), **toute l'interface du jeu se
  cache** (joystick, bouton du menu, aides, gestes…), une caméra libre prend la main.
- **Gestes** : un doigt tourne autour du point visé (tour complet, regard de −70° à +30°) ; deux
  doigts déplacent le point visé (côté et hauteur) et pincent pour zoomer ; molette au bureau.
  Le point visé reste dans un **rayon de 4 m** autour de Kamé, entre 0,25 m et 2,6 m de haut.
- **Murs** : deux rayons (des épaules de Kamé vers le point visé, puis du point visé vers l'œil)
  ramènent la caméra devant l'obstacle, à 0,25 m, jamais à moins de 0,6 m du point visé.
- **Plaque des réglages** (droite) : Zoom (champ de 70° à 22°), Inclinaison (horizon ±25°),
  Flou (niveau Haut seulement, mise au point sur Kamé ; sinon une ligne le dit), Filtre (Naturel,
  Aube, Brume, Terre, Nuit, Laiton : teintes de la palette d'Ekondo et des jetons de l'interface),
  Compagnons (Montrés / Cachés), et l'action principale **Prendre la photo** (TURQUOISE). Le
  bouton gravé en haut à gauche, à côté de ‹, cache la plaque pour juger le cadre en entier.
- **Prendre la photo** : l'interface s'efface le temps d'une image (le filtre reste), l'image à la
  taille de l'écran part dans la galerie, un éclair ivoire et une annonce le disent (« Photo
  enregistrée dans la galerie », ou « dans le jeu » si la galerie a refusé).
- **Fermer** : ‹, retour Android, ou la touche du menu ; tout revient (interface, compagnons,
  caméra d'exploration), le monde repart.

## Où va l'image

`PhotoSaver` essaie dans l'ordre :

1. **Galerie** (Android et iOS) : `OS.get_system_dir(SYSTEM_DIR_PICTURES)/Le Trône vacant/`.
   Depuis Android 11, une appli écrit ses propres images dans `Pictures/` sans permission et le
   système les indexe dans la galerie. **Pas encore vérifié sur le S24** : à valider avec le lot.
2. **Repli** : `user://photos/` (le dossier du jeu), si la galerie refuse.

Nom : `trone_vacant_AAAAMMJJ_HHMMSS.png` (`_2`, `_3`… si la même seconde existe déjà).

## Code

| Partie | Fichier |
|---|---|
| Logique pure (bornes, murs, zoom, inclinaison, flou par niveau, filtres, noms, dossiers) | `core/photo/photo_rules.gd` |
| Orchestration (interface cachée, gestes, prise, fermeture) | `game/photo/photo_mode.gd` |
| Caméra (tourne monde figé, rayons contre les murs, flou de profondeur) | `game/photo/photo_camera.gd` |
| Plaque des réglages | `game/photo/photo_panel.gd` |
| Filtre plein écran | `game/photo/photo_filter.gdshader` |
| Écriture de l'image | `game/photo/photo_saver.gd` |
| Branchement | `KingdomMenu.photo_requested`, `MenuLayer.open_photo()` ; icône `photo` d'`EngravedIcon` |

Données : `data/ui/photo.json` (toutes les valeurs [D]), textes FR/EN (`data/i18n/en/ui/photo.json`).

![Menu, mode photo (filtre Brume), cadre serré au filtre Laiton, image enregistrée](captures/mode_photo.jpg)

## Budget S21

Rien ne tourne en jeu : le mode photo n'existe que monde figé. Le flou de profondeur n'est offert
qu'au niveau haut (S24), comme celui des dialogues. Le filtre est une passe plein écran unique,
absente avec « Naturel ».

## Vérifier

```bash
tools/test.sh -f photo,menu
xvfb-run -a godot --path . --rendering-driver opengl3 --resolution 2340x1080 -s tools/capture/capture_photo.gd -- [--graphismes=moyen] [--langue=en]
```

## Valeurs par défaut [D]

Rayon 4 m ; point visé de 0,25 à 2,6 m (départ 1,1 m) ; recul 3,2 m (0,6 m au plus près) ; marge
au mur 0,25 m ; regard −70° à +30° (départ : celui de la caméra d'exploration) ; horizon ±25° ;
champ 70° à 22° (départ 45°) ; sensibilités 0,006 rad/px, 0,006 m/px, pincement 0,0025 par px ;
flou au plus 0,16, 1,2 m derrière Kamé, fondu 4 m ; teinte des filtres ramenée à sa plus forte composante (colore sans assombrir) ; filtres (teinte, force, saturation, contraste,
vignette) dans `photo.json` ; plaque de 700 px ; éclair 55 % ; annonce 2 s ; dossier « Le Trône
vacant ».

## Reportés

- Cadres et logo sur l'image, partage direct (feuille de partage Android) : à demander à Kevin.
- Poses de Kamé et des compagnons (clips Mixamo) : avec les gestes de la mise en scène.
