# Musique et bruitages

_Lot audio de la tranche jouable, 9 décembre 2026._

## Ce qui sonne dans le jeu

| Moment | Son | Source |
|---|---|---|
| Salle du trône | « Le Trône vacant » : 12/8, ré mineur, 71 s en boucle. Kora (harpe) en ostinato, cor qui chante le thème, cordes et chœur, balafon (marimba) en hémiole, tumba en battement de cœur | `art/audio/khm/salle_du_trone.khm` |
| Combat | « La Lance et le Lion » : 12/8, 114 à la noire, 76 s en boucle. Cloche et congas du 12/8, tambours de guerre, cordes en spiccato, le thème du trône en héroïque (cor, trompette), trémolos et balafon en section C | `combat.khm` |
| Fin de combat | jingles « Victoire » (fanfare en ré majeur, 7,7 s) et « Défaite » (le thème brisé, 9,9 s) à la place de la musique | `victoire.khm`, `defaite.khm` |
| Interface | `ui_valider` à chaque toucher (branché sur `UiStyle.vibrate("toucher")`) ; `ui_tour` quand vient le tour d'un allié ; `ui_focus`, `ui_annuler`, `ui_menu_ouvrir`, `ui_menu_fermer`, `ui_erreur` prêts pour les menus | `bruitages_interface.khm` |
| Combat | `elan` à chaque action, `coup` (3 variantes), `coup_critique`, `garde` (coup bloqué), `soin`, `ko` | `bruitages_combat.khm` ; élans en synthèse (`tools/audio/synthese.py`) : ceux de Higgsfield n'étaient pas nets |
| Monde | feu des braseros en 3D (boucle de 9 s, un par flamme), pas de Kamé sur le marbre (6 variantes, posés deux fois par cycle de marche) | Higgsfield (Mirelo SFX, ~10 crédits) : `art/audio/higgsfield/`, découpés par `tools/audio/higgsfield.py` |

Tout est en données : `data/audio/audio.json` (fichiers, bus, volumes, événements → sons, phases
des pas). Logique pure : `core/audio/audio_catalog.gd`. Lecteur : autoload `Audio`
(`game/autoload/audio.gd`) : musique en fondu enchaîné sur deux lecteurs, réserve de dix lecteurs
pour les bruitages, sons 3D pour le monde. Bus : `Musique`, `Effets`, `Interface` (créés par l'écran
des réglages ; un bus absent retombe sur `Master`). Le volume du joueur se règle sur les bus.

## Refaire ou retoucher un morceau

1. Ouvrir le `.khm` dans KH Music Pro, écouter, retoucher.
2. **Exporter** en WAV (le bouton de l'appli), ou sans écran :
   `node tools/audio/rendre_khm.cjs <kh-music-pro construit> /tmp/rendus art/audio/khm/combat.khm`
   (même code que le bouton : `renderOffline`, queue de 2,5 s).
3. `tools/audio/importer.py --boucle art/audio/khm/combat.khm combat.wav assets/audio/musique/combat.ogg`
   (`--jingle` pour un jingle, `--reperes <dossier>` pour un projet de bruitages : un fichier par repère).
   La queue est repliée sur le début : la boucle reprend sans couture. Volume ramené à la cible.
4. `tools/test.sh -f audio` (et `python3 -m unittest discover -s tools/audio` pour la chaîne).

`tools/audio/composer.py` a écrit les premiers jets des `.khm` ; ne plus le relancer sur un
morceau retouché à la main (il l'écraserait).

## Valeurs par défaut [D]

Cibles de volume perçu : musique -18 LUFS, jingles -17, bruitages -20 (crête ≤ -1 dBFS) ; OGG
Vorbis q5 (musique, stéréo 44,1 kHz) et q4 (bruitages, mono) ; fondu de 1,2 s ; volumes par son
dans les données ; pas aux phases 0 et 0,5 du cycle, au-dessus de 0,3 m/s ; feu audible à 9 m ;
budget : 2 Mo par musique, 256 Ko par son, 12 Mo en tout (3,3 Mo aujourd'hui).

## Non vérifié

Personne n'a encore écouté ces sons : ils sont vérifiés par mesure (niveaux, longueurs de boucle,
spectrogrammes, chaque piste rendue seule). Le jugement à l'oreille revient à Kevin.
