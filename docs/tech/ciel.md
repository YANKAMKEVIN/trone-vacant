# Le ciel peint

Remarque de Kevin du 12 décembre : « on n'a pas vraiment de ciel dans le jeu ». Jusque-là, le
ciel des lieux en plein air était un dégradé de deux couleurs calculé par le moteur
(`ProceduralSkyMaterial`), et seul le panorama des Monts Voilés montrait de la peinture.

## Ce qu'on voit

- **Une peinture à la gouache par région et par moment** (10 régions × matin, jour, soir, nuit),
  dans la main d'Expedition 33 : nuages brossés, lumière du moment dans la peinture même
  (aube rose, cumulus de midi, nuages éclairés d'en dessous le soir, étoiles et voie lactée la
  nuit). Chaque région a son caractère : poussière dorée des Hautes Savanes, fumée des forges
  des Collines de Fer, ciel lourd et vert de la Forêt des Racines, nacre de la Source, orages
  secs du Gué…
- **Accordée à la lumière** : le shader rapproche la peinture (60 % [D], `accord`) du ciel du
  moment de `data/climat/regions.json` (`ciel_haut`, `ciel_bas`), les mêmes couleurs qui
  règlent le soleil, l'ambiance, le brouillard et la lumière cuite des villages. Changer la
  lumière d'une région change donc aussi son ciel, sans repeindre.
- **Des nuages qui bougent** : la peinture dérive lentement (un tour de ciel en 40 min [D]) et
  une seconde couche, tirée des nuages de la même peinture, plus grosse, basse sur l'horizon et
  trois fois plus rapide, passe devant : la profondeur sans un seul asset de plus.
- **Le soleil** est un halo doux à la place exacte de la lumière du moment (jamais un disque
  aveuglant) ; **la lune** est à la place de la lumière de nuit, avec son halo : peinte
  (`lune.webp`, disque fondu au bord par l'outil ; un disque pâle tracé par le shader si l'image manque) ; les étoiles
  sont dans les peintures de nuit.
- **Lune posée pour l'œil** : `climat.etalonnage.nuit.astre` d'un lieu (`deg` [hauteur, cap], `rayon`, `eclat`, `halo`)
  la place dans le cadre du chemin (Sentier, Forêt des brumes) sans tourner la lumière ni les ombres.
- **Emprunts** (`emprunts` de `ciel.json`) : tant qu'une région n'a pas sa peinture pour un
  moment, elle prend celle d'une région voisine (au plus trois sauts), recolorée par l'accord à
  ses propres couleurs. Aucun lieu ne retombe sur le dégradé du moteur. Depuis le 12 décembre,
  les dix régions ont leurs quatre peintures : les emprunts ne servent plus qu'à une région ou un
  moment ajoutés plus tard.
- Au-dessus de la bande peinte (62 % de la hauteur horizon → zénith [D]), le zénith reprend la
  couleur du haut de la peinture ; sous l'horizon, la brume puis le sol. Le panorama des Monts
  Voilés et les anneaux du lointain se posent devant, comme avant.

## Comment c'est fait

| Pièce | Rôle |
|---|---|
| `assets/decor/ciel/<région>_<moment>.webp` | jusqu'à 40 peintures (40 livrées), 2048 px de large, bords fondus (la bande fait deux fois le tour du ciel, `tours`) |
| `data/climat/ciel.json` | réglages [D], ce que garde chaque niveau, et pour chaque peinture ses couleurs du haut et du bas mesurées |
| `core/climate/sky_paint.gd` ([SkyPaint]) | logique pure : peinture, couleurs, astre, niveau → paramètres du shader |
| `game/world/painted_sky.gdshader` | shader de ciel |
| `game/world/climate_sky.gd` ([ClimateSky]) | pose le ciel peint (le dégradé si une peinture manque) et fait avancer le temps |
| `tools/assets/ciel_peint.py` | PNG Higgsfield → WebP sans couture + couleurs mesurées (`--coupe nom=part` si l'horizon n'est pas en bas) ; une planche `<région>_grille.png` 2×2 (matin, jour / soir, nuit) est découpée en quatre, `--etiquettes nom=part` rogne une colonne de légendes ; `--efface nom=lxh` recouvre un mot écrit en haut à gauche ; un cadre uni est rogné |

Fabrication : prompts dans `trone-vacant/ciel/prompts.txt` des fichiers du projet (un style
commun + un sujet par région et moment), site Higgsfield en génération illimitée (Nano Banana
Pro, 21:9, 2K, 0 crédit), puis `python3 tools/assets/ciel_peint.py <dossier des PNG>`.

## Coût (budget du S21)

- Deux lectures de texture par pixel de ciel visible (trois sur la lune), aucun calcul de
  lumière ; le ciel ne se dessine que là où rien ne le cache.
- Le temps des nuages est un paramètre **global** (`ciel_temps`, `project.godot`) : il ne marque
  pas le ciel comme changé, et la carte de reflets (inutile : l'ambiance est une couleur) est
  calculée une fois (`PROCESS_MODE_QUALITY`) au lieu d'être refaite à chaque image.
- Images en WebP dans l'APK (compressées pour la carte graphique à l'import, comme les autres textures 3D : ≈ 1,8 Mo de mémoire vidéo chacune, une
  seule en mémoire à la fois, sans mipmaps). Niveau **bas** : la peinture reste, la couche de
  nuages proches part.
