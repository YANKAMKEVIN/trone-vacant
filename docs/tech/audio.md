# Musique et bruitages

_Lot audio de la tranche jouable, 9 décembre 2026._

## Ce qui sonne dans le jeu

| Moment | Son | Source |
|---|---|---|
| Salle du trône | « Le Trône vacant » : 12/8, ré mineur, 71 s en boucle. Kora (harpe) en ostinato, cor qui chante le thème, cordes et chœur, balafon (marimba) en hémiole, tumba en battement de cœur | `art/audio/khm/salle_du_trone.khm` |
| Combat | « La Lance et le Lion » : 12/8, 114 à la noire, 76 s en boucle. Cloche et congas du 12/8, tambours de guerre, cordes en spiccato, le thème du trône en héroïque (cor, trompette), trémolos et balafon en section C | `combat.khm` |
| Fin de combat | jingles « Victoire » (fanfare en ré majeur, 7,7 s) et « Défaite » (le thème brisé, 9,9 s) à la place de la musique | `victoire.khm`, `defaite.khm` |
| Interface | `ui_valider` à chaque toucher (branché sur `UiStyle.vibrate("toucher")`) ; `ui_tour` quand vient le tour d'un allié ; `ui_focus`, `ui_annuler`, `ui_menu_ouvrir`, `ui_menu_fermer`, `ui_erreur` prêts pour les menus | `bruitages_interface.khm` |
| Combat | `elan` à chaque action (3 variantes), `coup` (3 variantes), `coup_critique`, `garde` (coup bloqué), `ko`, `parade`, `parade_parfaite`, `esquive`, `saut`, `onde` (coup au sol) ; `soin` | vrais bruitages Higgsfield (Mirelo SFX, lot A4 du 11 décembre) fenêtrés par `tools/audio/combat_reel.py` ; `soin` : `bruitages_combat.khm` |
| Techniques | `lame`, `terre`, `tir`, `griffe`, `charge`, `feu`, `vent`, `eau`, `magie`, `vision`, `bouclier`, `voile`, `lien`, `foudre`, `tambour`, joués par la mise en scène de chaque technique (`docs/tech/combat_rendu.md`) | vrais bruitages (`tools/audio/combat_reel.py`, lot A4) ; `vision`, `voile`, `lien` en synthèse maison (`tools/audio/synthese_combat.py`). En combat, la musique s'efface sous les coups (`combat.mixage`) |
| Monde | feu des braseros en 3D (boucle de 9 s, un par flamme), pas de Kamé sur le marbre (6 variantes, posés deux fois par cycle de marche) | Higgsfield (Mirelo SFX, ~10 crédits) : `art/audio/higgsfield/`, découpés par `tools/audio/higgsfield.py` |

Tout est en données : `data/audio/audio.json` (fichiers, bus, volumes, événements → sons, phases
des pas). Logique pure : `core/audio/audio_catalog.gd`. Lecteur : autoload `Audio`
(`game/autoload/audio.gd`) : musique en fondu enchaîné sur deux lecteurs, réserve de dix lecteurs
pour les bruitages, sons 3D pour le monde. Bus : `Musique`, `Effets`, `Ambiances`, `Voix`, `Interface` (`default_bus_layout.tres` ; un bus absent retombe sur
`Master`) ; ducking, pause et arrière-plan : voir `son_2d.md` (fin). Le volume du joueur se règle sur les bus.

## Musiques de région (10 décembre, KH Music Pro 0.38)

Une boucle de **jour** (matin et jour) et une de **nuit** (soir et nuit) pour chacune des dix
régions du climat : le même thème, en plein puis réduit à quelques instruments. Elles passent
sous les ambiances du climat (bus `Musique` d'un côté, ambiances sur `Effets` de l'autre).

| Région | Couleur | Jour | Nuit |
|---|---|---|---|
| Capitale | ré mineur, 12/8, 80 | balafons emboîtés, cloche, cor sur la cellule du trône | kora, mbira, flûte grave |
| Monts Voilés | mi dorien, 12/8, 68 | flûte des cimes, kalimba, quintes des cordes | kalimba seule, bourdon de violoncelle, clarinette |
| Source | fa lydien, 4/4, 68 | kalimba et harpe, chœur clair, flûte puis violon | glockenspiel, harpe, chœur |
| Hautes Savanes | la pentatonique, 12/8, 92 | balafons, congas, flûte peule, saxophone | saxophone seul sur bourdon, mbira |
| Lacs de Brume | sol pentatonique, 12/8, 76 | mbira qui tourne comme l'eau, clarinette | mbira lente, flûte au loin |
| Collines de Fer | do mineur, 4/4, 84 | balafon grave, enclume, spiccato, trombone et cor | braises : mbira grave, violoncelle |
| Forêt des Racines | si mineur, 12/8, 72 | pizzicati, marimba et balafon, clarinette, chœur fermé | kalimba, chœur, flûte lointaine |
| Grand Fleuve | si♭ mixolydien, 12/8, 78 | kora qui roule, contrebasse pincée, saxophone | saxophone doux, harpe |
| Hautes Terres | ré dorien, 6/4, 100 | hymne du cor et des cordes, harpe, kalimba | nuit glacée : flûte, violoncelle, étoiles |
| Gué et camp | mi♭ majeur, 12/8, 82 | la cellule du trône en majeur, chœur, balafons | feu de camp : kalimba, balafon, saxophone |

Choix dans le jeu ([AudioCatalog] `music_for`) : la musique propre du lieu d'abord (salle du
trône), sinon `regions[région][moments[moment]]`. Un lieu sans climat (prologue, au palais) nomme
sa région dans `lieux` et son éclairage d'histoire tient lieu de moment (`eclairages` : fête et
aube → jour, nuit → nuit). D'un lieu à l'autre de la même région au même moment, la boucle
continue sans repartir ; un changement de moment se fond. Après un combat sur place, la musique du
lieu revient en 3 s (`fondu_reprise_s`) sous le jingle.

Fabrication :
1. `tools/audio/composer_regions.py [dossier] [région…]` écrit `art/audio/khm/regions/<région>.khm`
   (repères « jour » et « nuit », export réglé sur « chaque section entre repères », Ogg, boucle
   pour jeu vidéo : Kevin peut l'ouvrir, le retoucher et l'exporter depuis l'appli).
   Briques : `regional.py` (notation « a4.3 », accords, motifs, sections), `regions_a.py`, `regions_b.py`.
2. `node tools/audio/rendre_sections.cjs <kh-music-pro construit> /tmp/rendus art/audio/khm/regions/*.khm`
   rend chaque section **seule** en boucle (`renderOffline` avec `loop`, comme l'export V38). Le
   bouton de l'appli, lui, garde la fin de la section d'avant au début de la suivante : la boucle de
   nuit claquait à chaque reprise. À corriger dans KH Music Pro.
3. `tools/audio/importer.py --section <khm> <région>_<section>.wav assets/audio/musique/regions/<région>_<section>.ogg`
   vérifie la longueur, vise -18 LUFS le jour et -20 la nuit, Ogg q4.
4. `python3 -m unittest discover -s tools/audio` et `tools/test.sh -f audio,region_music`.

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

Niveaux joués (`volume_db` des données) : réglés par la passe de mixage mesurée, cibles par
famille dans `data/audio/mixage.json`, contrôle `tools/check_audio.py` (`docs/tech/mixage.md`) ;
les « -4 dB » ci-dessous sont l'état d'avant cette passe.

Cibles de volume perçu : musique -18 LUFS, jingles -17, bruitages -20 (crête ≤ -1 dBFS) ; OGG
Vorbis q5 (musique, stéréo 44,1 kHz) et q4 (bruitages, mono) ; fondu de 1,2 s ; volumes par son
dans les données ; pas aux phases 0 et 0,5 du cycle, au-dessus de 0,3 m/s ; feu audible à 9 m ;
budget : 2 Mo par musique (1,2 Mo pour une boucle de région), 256 Ko par son, 32 Mo en tout ; musiques de région à -18 LUFS (jour) et -20 (nuit), Ogg q4, -4 dB dans les données, sous les ambiances.

## Non vérifié

Personne n'a encore écouté ces sons : ils sont vérifiés par mesure (niveaux, longueurs de boucle,
spectrogrammes, chaque piste rendue seule). Le jugement à l'oreille revient à Kevin.
