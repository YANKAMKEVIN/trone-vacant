# Passe de mixage mesurée

_Lot du 14 décembre 2026 (chantier 11 de `docs/design/a-voir-apres.md`, première moitié)._

La musique et les sons du jeu n'avaient jamais été écoutés par une oreille humaine : chaque
`volume_db` avait été posé à l'aveugle. Ce lot mesure ce que le joueur entend vraiment, fixe des
cibles par famille de sons et corrige les volumes des données. **Aucun fichier audio n'est
retouché dans ce lot (le suivant passe un limiteur doux sur treize sons bridés), aucun son nouveau, aucune génération payante.** L'écoute sur le S24 reste à faire
(prochain lot joué) : c'est elle qui confirmera les cibles [D].

## Méthode

- `tools/audio/mesure_niveaux.py` mesure chaque fichier de `assets/audio` avec ffmpeg (filtre
  `ebur128`, norme EBU R128) : volume perçu intégré (LUFS), volume momentané le plus fort
  (fenêtre de 400 ms, pour les sons courts) et crête réelle (dBTP). Les mesures et l'empreinte de
  chaque fichier sont gardées dans `data/audio/niveaux.json` (fichier généré). Seuls les fichiers
  changés sont remesurés (`--tout` pour tout remesurer).
- **Niveau joué** = niveau du fichier + `volume_db` de la donnée (`data/audio/audio.json`,
  `data/climat/sons.json`, `data/monde/faune_voix.json`), bus à 0 dB (réglages du joueur par
  défaut). Les sons 3D (faune, brasero) sont pris à la source, avant l'éloignement.
- Les cibles sont dans `data/audio/mixage.json` [D] : une famille par usage, une cible, une
  tolérance, la crête maximale (−1 dBTP), les écarts voulus dans une famille, les exceptions
  (son que sa crête empêche d'atteindre sa cible) et les rapports entre familles.
- `--corriger` règle chaque `volume_db` sur son niveau visé, au demi-décibel, sans jamais
  dépasser −1 dBTP joué, en ne touchant que le nombre (la mise en page des données ne bouge pas).
  Relancé, il ne change plus rien.
- **Hiérarchie gardée** : dans une famille, les anciens volumes disaient une intention (un
  souffle sous un coup, une averse au-dessus d'une bruine, un petit vol sous un cri d'aigle).
  Leur écart à la moyenne de la famille est devenu un écart voulu (`ecarts`), rapporté au volume
  réel des fichiers. Les sections de nuit des musiques restent 2 LU plus calmes que le jour,
  comme le voulait l'import (`tools/audio/importer.py`).

## Contrôle en CI

`tools/check_audio.py` (job « Contrôles », sans ffmpeg) refuse :

- un son joué hors de la plage de sa famille ;
- un son dont la crête jouée dépasse −1 dBTP (il sature) ;
- un rapport entre familles non tenu (coups au-dessus de la musique de combat, ambiance au
  moins 10 LU sous la musique, interface au moins 4 LU sous la musique) ;
- un fichier de `assets/audio` jamais mesuré ou changé depuis sa mesure (empreinte différente),
  et une exception ou un écart qui ne désigne aucun son.

Tests : `python3 -m unittest discover tools/audio -p "test_niveaux.py"` (lecture du journal
ffmpeg, niveau joué, correction bornée par la crête, arrondi qui reste dans la plage, écarts,
exceptions, rapports, écriture d'un seul `volume_db`). Aucune logique du jeu n'est touchée : le
moteur lit les mêmes clés qu'avant, pas de test GUT nouveau.

Quand un son change ou arrive : `python3 tools/audio/mesure_niveaux.py`, puis `--corriger` si
le contrôle le refuse, et commiter `data/audio/niveaux.json` avec les données.

## Ce que la mesure a montré

1. **Les coups passaient sous la musique de combat** : −23,4 LUFS en moyenne contre −21,6 pour la
   musique. Ils sont maintenant 1 LU au-dessus en moyenne (−19 contre −20), et le compresseur
   du bus Musique creuse la musique de quelques décibels sous chaque coup.
2. **−16 LUFS pour la musique n'est pas tenable sans saturer** : les morceaux ont été rendus à
   −18 LUFS avec leurs crêtes déjà vers −1 dBTP. La cible est donc **−18 LUFS** (jour), −20 la
   nuit ; les anciens −4 dB les laissaient à −22 / −24, trop bas face aux effets.
3. **Ambiances, cris lointains, pas et faune étaient 8 à 9 dB trop bas** (ambiance à −41 LUFS en
   moyenne, pas à −35) : sur un téléphone, presque inaudibles. Ils remontent nettement, en
   restant 13 LU sous la musique pour l'ambiance. C'est **le changement le plus audible du lot**.
4. **Treize sons étaient bridés par leur crête** (attaque très sèche) : réglés au plus fort
   possible sans saturer, ils restaient sous leur niveau visé (coup 4,6 LU dessous, parade
   parfaite 7,7, saut 5, élan 3, Hautes Savanes de jour 3,5 ; plus légers pour coup critique,
   garde, tir, griffe, charge, brasero, Capitale et Gué de jour). Le lot suivant leur a passé un
   limiteur doux (voir « Limiteur doux » plus bas) : douze sont maintenant à moins de 1 LU de
   leur niveau visé, la parade parfaite gagne 2,3 LU, et plus aucune exception n'est nécessaire.
5. L'interface était déjà juste (−24 LUFS en moyenne, 5 LU sous la musique) : retouches d'un
   demi à deux décibels.

## Limiteur doux sur les sons bridés (lot du 14 décembre, suite)

Treize sons ne pouvaient pas atteindre leur niveau visé : leur crête touchait −1 dBTP avant.
`tools/audio/limiteur.py` retouche **seulement ces fichiers** (15 fichiers, certains sons ont
plusieurs variantes ; aucun fichier nouveau, aucune génération payante) :

- la liste vient de `niveaux.limiter_plan` : pour chaque son bridé, l'écart crête − niveau que
  chaque fichier doit tenir pour que le son monte à son niveau visé sans dépasser −1 dBTP
  (marge de 0,5 dB pour l'encodage). Raboter la crête d'un son sec baisse aussi un peu son
  niveau : l'outil resserre donc tant que l'écart n'est pas tenu ;
- limiteur à anticipation de ffmpeg (`alimiter`), suréchantillonné ×4 pour viser la crête
  réelle, sans changement de niveau ni décalage dans le temps (vérifié : 0 échantillon de
  décalage sur Hautes Savanes de jour, durée identique, la boucle ne bouge pas). Coups :
  anticipation 0,5 ms, relâchement 5 ms (la rafale de l'attaque dure moins de 10 ms, le corps
  du son n'est pas touché). Musiques et brasero : 5 ms et 200 ms, pour ne pas faire « pomper »
  le fond [D] ;
- **6 dB de crête au plus** sous l'original [D], pour rester transparent : la parade parfaite
  (une rafale de 9 ms à pleine échelle, presque toute son énergie) en demanderait 8 et reste donc
  5,4 LU sous son niveau visé, mais dans sa plage ;
- réencodage Vorbis qualité 5, comme l'import (`tools/audio/importer.py`) ;
- puis `mesure_niveaux.py --corriger` a remonté les 13 `volume_db`. Les quatre exceptions de
  `mixage.json` (Hautes Savanes de jour, parade parfaite, saut, élan) sont retirées : tous les
  sons tiennent leur plage normale. Le contrôle de la CI reste vert.

Tests : `LimiterPlanTest` dans `tools/audio/test_niveaux.py` (son libre laissé tel quel, écart
visé, variantes qui gardent leur place, fichier partagé).

Avant / après (niveau joué en LUFS, volume en dB ; « manque » = écart au niveau visé) :

| Son | Visé | Avant : fichier, volume → joué (manque) | Après : fichier, volume → joué (manque) | Crête après |
|---|---:|---:|---:|---:|
| musique/hautes_savanes_jour | -18.0 | -21.0, -0.5 → -21.5 (3.5) | -21.2, 3.0 → -18.2 (0.2) | -1.9 |
| musique/capitale_jour | -18.0 | -18.7, 0.0 → -18.7 (0.7) | -18.7, 0.5 → -18.2 (0.2) | -1.7 |
| musique/gue_et_camp_jour | -18.0 | -18.9, 0.5 → -18.4 (0.4) | -18.9, 1.0 → -17.9 (0.0) | -1.8 |
| son/coup | -15.5 | -20.1, 0.0 → -20.1 (4.6) | -21.1, 5.5 → -15.6 (0.1) | -1.0 |
| son/coup_critique | -14.0 | -15.9, 0.0 → -15.9 (1.9) | -16.0, 2.0 → -14.0 (0.0) | -2.2 |
| son/garde | -16.5 | -21.0, 3.0 → -18.0 (1.5) | -21.6, 5.0 → -16.6 (0.1) | -1.6 |
| son/parade_parfaite | -14.5 | -21.2, -1.0 → -22.2 (7.7) | -23.9, 4.0 → -19.9 (5.4) | -1.2 |
| son/saut | -17.5 | -22.5, 0.0 → -22.5 (5.0) | -24.4, 6.0 → -18.4 (0.9) | -1.1 |
| son/elan | -19.5 | -22.6, 0.0 → -22.6 (3.1) | -23.8, 3.5 → -20.3 (0.8) | -1.4 |
| son/tir | -19.5 | -21.5, 1.5 → -20.0 (0.5) | -21.7, 2.0 → -19.7 (0.2) | -2.3 |
| son/griffe | -18.5 | -19.2, 0.0 → -19.2 (0.7) | -19.3, 1.0 → -18.3 (0.0) | -1.1 |
| son/charge | -19.5 | -21.4, 0.5 → -20.9 (1.4) | -22.1, 2.5 → -19.6 (0.1) | -1.7 |
| son/brasero | -26.0 | -28.2, 0.0 → -28.2 (2.2) | -29.1, 3.0 → -26.1 (0.1) | -1.7 |

À l'oreille, rien n'est vérifié : **à écouter sur le S24**. Points d'attention : la deuxième
variante de l'élan (souffle dont presque toute l'énergie est dans un pic) a perdu 3,4 LU face
aux deux autres ; si elle paraît trop faible, la remonter à part ou la retirer.

## Cibles [D]

| Famille | Mesure | Cible | Usage |
|---|---|---:|---|
| musique | intégrée | −18 ± 2 LUFS | lieux, régions (nuit −20), jingles |
| musique_combat | intégrée | −20 ± 1 | musique de combat, sous les coups |
| combat | momentanée max | −18 ± 4 | coups, parades, techniques |
| interface | momentanée max | −24 ± 3 | boutons, menus |
| pas | momentanée max | −26 ± 2 | pas du héros |
| monde_boucle | intégrée | −26 ± 3 | brasero (3D, à la source), tension de la discrétion 2D (`tension_discretion`, sous la musique) |
| ambiance | intégrée | −32 ± 3 | couches du climat (environ −27 à quatre) |
| ponctuel | momentanée max | −30 ± 3 | cris et bruits lointains |
| faune | momentanée max | −20 ± 3 | voix des bêtes (3D, à la source ; environ −10 dB à 20 m) |

Crête jouée maximale : −1 dBTP pour tous.

## Avant / après

| Famille | Cible | Moyenne avant | Moyenne après |
|---|---:|---:|---:|
| musique | -18.0 ± 2.0 | -22.6 | -19.0 |
| musique_combat | -20.0 ± 1.0 | -21.6 | -20.1 |
| interface | -24.0 ± 3.0 | -23.8 | -23.9 |
| combat | -18.0 ± 4.0 | -23.4 | -19.0 |
| pas | -26.0 ± 2.0 | -34.8 | -25.8 |
| monde_boucle | -26.0 ± 3.0 | -34.2 | -28.2 |
| ambiance | -32.0 ± 3.0 | -40.8 | -32.2 |
| ponctuel | -30.0 ± 3.0 | -38.2 | -30.2 |
| faune | -20.0 ± 3.0 | -27.4 | -19.8 |

Détail par son (niveaux en LUFS, volume en dB) :

| Son | Famille | Fichier | Avant : volume → joué | Après : volume → joué | Crête après |
|---|---|---:|---:|---:|---:|
| musique/salle_du_trone | musique | -18.0 | -2.0 → -20.0 | 0.0 → -18.0 | -4.6 |
| musique/combat | musique_combat | -18.6 | -3.0 → -21.6 | -1.5 → -20.1 | -2.5 |
| musique/victoire | musique | -17.1 | -2.0 → -19.1 | -1.0 → -18.1 | -3.4 |
| musique/defaite | musique | -17.0 | -2.0 → -19.0 | -1.0 → -18.0 | -8.2 |
| musique/capitale_jour | musique | -18.7 | -4.0 → -22.7 | 0.0 → -18.7 | -1.3 |
| musique/capitale_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -6.5 |
| musique/monts_voiles_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -1.4 |
| musique/monts_voiles_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -5.6 |
| musique/source_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -5.7 |
| musique/source_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -8.3 |
| musique/hautes_savanes_jour | musique | -21.0 | -1.0 → -22.0 | -0.5 → -21.5 | -1.3 |
| musique/hautes_savanes_nuit | musique | -20.1 | -4.0 → -24.1 | 0.5 → -19.6 | -5.9 |
| musique/lacs_de_brume_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -4.6 |
| musique/lacs_de_brume_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -4.1 |
| musique/collines_de_fer_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -1.8 |
| musique/collines_de_fer_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -6.5 |
| musique/foret_des_racines_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -3.7 |
| musique/foret_des_racines_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -5.1 |
| musique/grand_fleuve_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -1.1 |
| musique/grand_fleuve_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -5.4 |
| musique/hautes_terres_jour | musique | -18.0 | -4.0 → -22.0 | 0.0 → -18.0 | -5.0 |
| musique/hautes_terres_nuit | musique | -20.0 | -4.0 → -24.0 | 0.0 → -20.0 | -8.9 |
| musique/gue_et_camp_jour | musique | -18.9 | -4.0 → -22.9 | 0.5 → -18.4 | -1.0 |
| musique/gue_et_camp_nuit | musique | -20.1 | -4.0 → -24.1 | 0.5 → -19.6 | -1.1 |
| son/ui_focus | interface | -18.2 | -8.0 → -26.2 | -7.5 → -25.7 | -15.8 |
| son/ui_valider | interface | -17.1 | -6.0 → -23.1 | -6.5 → -23.6 | -10.3 |
| son/ui_annuler | interface | -18.0 | -6.0 → -24.0 | -5.5 → -23.5 | -14.0 |
| son/ui_menu_ouvrir | interface | -17.1 | -6.0 → -23.1 | -6.5 → -23.6 | -10.1 |
| son/ui_menu_fermer | interface | -16.8 | -6.0 → -22.8 | -6.5 → -23.3 | -10.1 |
| son/ui_tour | interface | -15.3 | -7.0 → -22.3 | -9.0 → -24.3 | -10.9 |
| son/ui_erreur | interface | -18.9 | -6.0 → -24.9 | -4.5 → -23.4 | -5.7 |
| son/coup | combat | -20.1 | -2.0 → -22.1 | 0.0 → -20.1 | -1.1 |
| son/coup_critique | combat | -15.9 | 0.0 → -15.9 | 0.0 → -15.9 | -1.0 |
| son/garde | combat | -21.0 | -3.0 → -24.0 | 3.0 → -18.0 | -1.0 |
| son/soin | combat | -17.0 | -4.0 → -21.0 | -0.5 → -17.5 | -4.8 |
| son/esquive | combat | -22.3 | -5.0 → -27.3 | 4.0 → -18.3 | -1.0 |
| son/parade | combat | -16.5 | -3.0 → -19.5 | 0.0 → -16.5 | -1.5 |
| son/parade_parfaite | combat | -21.2 | -1.0 → -22.2 | -1.0 → -22.2 | -1.1 |
| son/saut | combat | -22.5 | -4.0 → -26.5 | 0.0 → -22.5 | -1.2 |
| son/onde | combat | -14.3 | -3.0 → -17.3 | -2.0 → -16.3 | -3.8 |
| son/ko | combat | -16.6 | -2.0 → -18.6 | 1.0 → -15.6 | -2.1 |
| son/elan | combat | -22.6 | -6.0 → -28.6 | 0.0 → -22.6 | -1.3 |
| son/lame | combat | -18.2 | -5.0 → -23.2 | -0.5 → -18.7 | -3.5 |
| son/terre | combat | -14.8 | -3.0 → -17.8 | -1.5 → -16.3 | -4.8 |
| son/tir | combat | -21.5 | -6.0 → -27.5 | 1.5 → -20.0 | -1.0 |
| son/griffe | combat | -19.2 | -5.0 → -24.2 | 0.0 → -19.2 | -1.0 |
| son/charge | combat | -21.4 | -6.0 → -27.4 | 0.5 → -20.9 | -1.3 |
| son/feu | combat | -16.7 | -5.0 → -21.7 | -2.0 → -18.7 | -5.8 |
| son/vent | combat | -20.3 | -7.0 → -27.3 | 0.0 → -20.3 | -6.7 |
| son/eau | combat | -19.3 | -6.0 → -25.3 | 0.0 → -19.3 | -5.6 |
| son/magie | combat | -18.6 | -7.0 → -25.6 | -2.0 → -20.6 | -5.5 |
| son/vision | combat | -18.9 | -7.0 → -25.9 | -1.5 → -20.4 | -13.0 |
| son/bouclier | combat | -20.1 | -6.0 → -26.1 | 0.5 → -19.6 | -7.1 |
| son/voile | combat | -20.8 | -7.0 → -27.8 | 0.5 → -20.3 | -10.4 |
| son/lien | combat | -19.4 | -6.0 → -25.4 | 0.0 → -19.4 | -10.1 |
| son/foudre | combat | -14.7 | -3.0 → -17.7 | -2.0 → -16.7 | -6.2 |
| son/tambour | combat | -16.2 | -5.0 → -21.2 | -2.5 → -18.7 | -5.8 |
| son/pas_marbre | pas | -24.8 | -10.0 → -34.8 | -1.0 → -25.8 | -2.1 |
| son/brasero | monde_boucle | -28.2 | -6.0 → -34.2 | 0.0 → -28.2 | -1.2 |
| ambiance/vent_doux | ambiance | -27.1 | -16.0 → -43.1 | -5.0 → -32.1 | -6.3 |
| ambiance/vent_fort | ambiance | -24.2 | -14.0 → -38.2 | -6.0 → -30.2 | -14.9 |
| ambiance/vent_montagne | ambiance | -24.2 | -15.0 → -39.2 | -7.0 → -31.2 | -10.2 |
| ambiance/ville_jour | ambiance | -24.2 | -18.0 → -42.2 | -10.0 → -34.2 | -17.1 |
| ambiance/eau_lac | ambiance | -24.3 | -16.0 → -40.3 | -7.5 → -31.8 | -15.1 |
| ambiance/riviere | ambiance | -24.3 | -15.0 → -39.3 | -6.5 → -30.8 | -7.4 |
| ambiance/source | ambiance | -24.1 | -16.0 → -40.1 | -8.0 → -32.1 | -14.5 |
| ambiance/foret_jour | ambiance | -24.2 | -17.0 → -41.2 | -9.0 → -33.2 | -23.3 |
| ambiance/savane_jour | ambiance | -24.3 | -17.0 → -41.3 | -8.5 → -32.8 | -19.1 |
| ambiance/insectes_nuit | ambiance | -24.3 | -17.0 → -41.3 | -8.5 → -32.8 | -28.9 |
| ambiance/grenouilles | ambiance | -24.4 | -18.0 → -42.4 | -9.5 → -33.9 | -24.3 |
| ambiance/pluie_douce | ambiance | -24.2 | -15.0 → -39.2 | -7.0 → -31.2 | -8.4 |
| ambiance/pluie_forte | ambiance | -24.2 | -13.0 → -37.2 | -5.0 → -29.2 | -18.4 |
| ambiance/pluie_feuilles | ambiance | -24.2 | -15.0 → -39.2 | -7.0 → -31.2 | -13.8 |
| ambiance/forge | ambiance | -24.3 | -18.0 → -42.3 | -9.5 → -33.8 | -14.5 |
| ambiance/camp | ambiance | -27.6 | -18.0 → -45.6 | -6.5 → -34.1 | -7.9 |
| ponctuel/oiseau_matin | ponctuel | -18.4 | -18.0 → -36.4 | -10.5 → -28.9 | -16.1 |
| ponctuel/rapace | ponctuel | -18.3 | -20.0 → -38.3 | -12.5 → -30.8 | -18.8 |
| ponctuel/chouette | ponctuel | -19.0 | -20.0 → -39.0 | -12.0 → -31.0 | -24.3 |
| ponctuel/tonnerre_lointain | ponctuel | -19.8 | -16.0 → -35.8 | -7.5 → -27.3 | -14.6 |
| ponctuel/tambour_lointain | ponctuel | -21.9 | -20.0 → -41.9 | -9.0 → -30.9 | -11.7 |
| ponctuel/singes | ponctuel | -17.1 | -20.0 → -37.1 | -14.0 → -31.1 | -18.1 |
| ponctuel/grues | ponctuel | -18.7 | -20.0 → -38.7 | -12.5 → -31.2 | -19.3 |
| ponctuel/hippopotame | ponctuel | -18.3 | -20.0 → -38.3 | -12.5 → -30.8 | -17.8 |
| faune/rapace | faune | -18.3 | -6.0 → -24.3 | 1.0 → -17.3 | -5.3 |
| faune/grues | faune | -18.7 | -8.0 → -26.7 | -1.0 → -19.7 | -7.8 |
| faune/singes | faune | -17.1 | -8.0 → -25.1 | -2.5 → -19.6 | -6.6 |
| faune/hippopotame | faune | -18.3 | -5.0 → -23.3 | 1.0 → -17.3 | -4.3 |
| faune/oiseau_matin | faune | -18.4 | -12.0 → -30.4 | -4.5 → -22.9 | -10.1 |
| faune/ailes | faune | -22.3 | -10.0 → -32.3 | 1.0 → -21.3 | -4.0 |
| faune/eclabousse | faune | -19.3 | -12.0 → -31.3 | -3.5 → -22.8 | -9.1 |
| faune/hippopotame.plonge | faune | -19.3 | -6.0 → -25.3 | 2.0 → -17.3 | -3.6 |
| faune/hippopotame.remonte | faune | -19.3 | -9.0 → -28.3 | -1.0 → -20.3 | -6.6 |
| faune/crocodile.plonge | faune | -19.3 | -8.0 → -27.3 | 0.0 → -19.3 | -5.6 |

## À faire

- **Écouter sur le S24 au prochain lot joué** : musique contre ambiance dans une région, un
  combat entier (les coups passent-ils ?), l'interface dans les menus, la faune de près.
- Si l'écoute le demande : déplacer une cible dans `data/audio/mixage.json`, relancer
  `--corriger`, le contrôle suit.
- Écouter en particulier les treize sons passés au limiteur (coups, parade parfaite, saut,
  élan, Hautes Savanes de jour) : attaque toujours franche, pas de grésillement.
