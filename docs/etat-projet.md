# État du projet

_Mis à jour le 2026-12-09._

## Où on en est

**Phase 1, jalon A — socle technique : fusionné le 9 décembre (PR 1), CI verte, APK de 27 Mo.** Dépôt, CI bloquante (contrôles, tests GUT,
bot, APK), sauvegarde v1, trois niveaux de graphismes, budget de perf, bot squelette dans une
salle du trône en volumes neutres, registre des droits. Détail : `docs/tech/socle.md`.
**Sauvegarde validée par Kevin sur le S24 le 9 décembre** (porte de la phase 1) : on relance et on
retrouve sa position, et la partie reste quand on installe un APK par-dessus. Le joystick, qui ne
réagissait pas sur téléphone, a été corrigé au passage (PR 6).

En parallèle, **jalon B — conception** (autre fil) : `docs/design/vision.md` v1 et bible UI/UX v0
validées (jetons dans `data/ui/tokens.json`, skill `ui-theme-trone`) ; dossier des systèmes v0
validé le 9 décembre (https://claude.ai/artifact/MyLVCaz9Eqa1BHaJfzjfG6) : sa section « Données
et tests » guide la phase 2, ses chiffres [D] iront dans `data/`.

**Phase 2, tranche verticale — lot 1 « Kamé animé » : fusionné (PR 5).** Kamé remplace la capsule :
modèle Runway rigué par Mixamo (`assets/personnages/kame/kame.glb`, 1,35 m), repos, marche et
course mélangés selon la vitesse réelle, phase de pas commune réglée sur la distance parcourue
(pieds posés immobiles, vérifié par `test_kame_model`), inclinaison dans les virages, caméra et
lumière de personnage en données (`data/player/locomotion.json`, `camera.json`).

**Lot 2 « salle du trône » : objets (PR 8), textures (PR 9) et bannières (PR 10) fusionnés ;
fenêtres et tentures Kling en PR.** Six objets peints générés avec Runway d'après
`DA_TRONE_ROYAL` (trône à têtes de lions, lions couchés, braseros, colonnes gravées, sphères au
cristal, vases ; 300 crédits validés par Kevin), allégés pour le mobile
(`tools/assets/objets_salle.sh`, 6 000 à 26 000 triangles, textures 1 024 px), posés depuis
`data/lieux/salle_du_trone.json` (`props`, [PropPlacer]) ; braseros allumés (particules, lumière
qui vacille), tapis, estrade à liserés dorés. Sol et marches en marbre rouge veiné d'or, murs et plafond en briques
gravées turquoise et or, tapis royal violet à losanges : trois textures peintes avec Runway
(`assets/decor/salle_du_trone/textures/`, 12 crédits), projetées dans le monde ([SurfaceMaterial],
section `surfaces` du lieu), compressées pour le GPU du téléphone. Huit bannières royales violettes à tête de lion (Runway, 4 crédits)
aux murs, en tissu qui ondule ([WallHangings], section `hangings`). Kling (28 crédits) : deux fenêtres
en arc où brille la lune (seul le ciel s'allume), vitrail rond au lion au-dessus de l'entrée,
tapisserie du lion sur les îles derrière le trône, bannières turquoise et pourpre. Rayons de lune
des fenêtres ([LightShafts] : volume doux, tache froide au sol, poussière qui flotte). Shaders préparés
au chargement derrière un voile ([ShaderWarmup]) : sur S24, 140 compilations figeaient l'image
(jusqu'à 2 s) à la première apparition de chaque matériau. Ombres des braseros en deux passes.

**Jalon C « combat d'équipe », lot 1 (PR en cours, autre fil que la salle).** Logique pure
(`core/battle/`) : file des tours à la FFX, dégâts, Énergie, neuf effets, armes, postures,
imprégnations, voies d'Alma, attaque liée, rangs, remplaçants, fuite, bestiaire, combat rejoué à
l'identique ; données `data/battle/` ; écran de combat (`game/battle/`, bible UI/UX : file en
haut, cartes à gauche, plaques, quatre actions et DÉFENDRE, choix de la cible avec aperçu) dans
une arène d'essai ; `--combat=essai_gardes` ; simulation d'équilibrage et bot de combat en CI.
Détail et interprétations [D] : `docs/tech/combat.md`.

**Personnages 3D (autre fil) : chaîne prête, premiers modèles en cours.** Planches de modèle
Codex (gratuites, rendu de `DA_KAME`, pose A) faites pour Alma, Nalé, Fatou et le garde d'Essomba
(dossier du projet, `trone-vacant/personnages/`). Budgets par classe (`data/personnages/`),
contrôle `tools/check_characters.py` en CI, `CharacterModel` pour tout personnage autre que Kamé.
Détail : `docs/tech/personnages.md`. Conversion en 3D : Higgsfield (Meshy, vues multiples),
abonnement ULTRA pris par Kevin le 9 décembre ; Alma en cours.

**Jalon « prologue jouable », lot 1 « récit » (PR en cours, fil du prologue).** Le plan place le
système de récit avant le prologue (dossier 00). Scènes en données (`data/recit/`) et logique pure
(`core/story/`) : répliques, choix (2–3 cartes, double toucher pour un serment), drapeaux,
sauts conditionnels, objectif gardé dans la partie, journal des 10 dernières répliques ; écrans
de la bible (panneau de dialogue, choix, bandes de cinéma, bannières, historique, bouton
contextuel PARLER/EXAMINER) et plan sur l'épaule ; `--recit=<scène>` ; le bot lit les scènes.
Deux scènes d'essai dans la salle (EXAMINER le trône, PARLER à la colonne de gauche), textes du
dossier 00. Détail : `docs/tech/recit.md`.

**Musique et sons (PR en cours, autre fil).** Thème de la salle du trône, musique de combat,
jingles de victoire et de défaite, interface et coups composés dans **KH Music Pro**
(`art/audio/khm/`) ; feu des braseros, pas sur le marbre et élans d'arme synthétisés maison.
Autoload `Audio`, données `data/audio/audio.json`. Détail et chaîne de fabrication : `docs/tech/audio.md`.

## Prochaine étape

1. Mesurer la perf sur l'A53 au niveau moyen (`tools/profile_device.sh --graphismes moyen`),
   puis sur le S24 et l'A17, et ajuster `data/graphics/tiers.json`.
2. Kevin valide sur le S24, en une session : Kamé (marche lente, marche, course, virages, pieds
   qui ne glissent pas) et la salle du lot 2 (lisible, bien placée, fluide).
3. Combat, lot 2 : combat sur place dans la salle (entrée, Avantage, caméra), sensation des
   coups, vitesse de combat, résultats ; Kevin valide le combat (lot 1 + 2) sur le S24.
4. Prologue, lot 2 : la scène 1 (appartements de l'Aube, cache-cache) et la scène 2 (la cour en
   fête), avec leurs personnages ; prix de l'art (personnages 3D, lieux) annoncé à Kevin avant.
   Le combat de Kamé et Fatou attend le lot 2 du combat (imperdable, étincelle d'Alma au tour 2).
5. Remesurer le S24 au niveau haut après la préparation des shaders (avant : p95 23,4 ms et
   916 000 triangles, hors budget). Kevin teste sur le S24 : Kamé, la salle, la caméra qui
   s'incline (pouce droit vers le haut ou le bas), les rayons de lune.

## Questions ouvertes pour Kevin

- **Maison de la Lance** : ses couleurs (les soldats du coup d'État reprennent le garde d'Essomba [D]).
- **Musique et sons** : à écouter et juger (rien n'a été écouté par une oreille humaine).
- **ElevenLabs** : la musique doit être générée sur une formule payante (Starter ou plus).
- **Combat** (non bloquant, [D] en place) : changer de posture prend-il le tour (action rapide,
  choix actuel) ou s'ajoute-t-il à une action dans le même tour ?

## Valeurs par défaut [D] du jalon A

Réglages des trois niveaux et du budget (`data/graphics/`, `data/perf/`) ; vitesses de marche
2,0 m/s et de course 4,8 m/s, course quand le joystick est poussé au bout (`data/player/motor.json`) ;
caméra à 6,5 m, inclinée de 28°, champ de 55° ; Android inconnu → niveau moyen ; un seul
emplacement de sauvegarde ; APK ≤ 150 Mo ; package `dev.kevin.tronevacant`.

## Valeurs par défaut [D] du lot « Kamé animé »

Vitesses = vitesses naturelles des animations : marche 1,2 m/s, course 3,73 m/s (foulées mesurées
par `tools/assets/mesurer_foulees.gd`) ; seuils de mélange de la démo ; inclinaison 12° au plus ;
caméra à 6 m, 28°, champ 42°, visée à 1 m ; lumière de personnage 0,6 ; capsule 1,35 × 0,25 m.

## Valeurs par défaut [D] du lot 2

Positions, hauteurs et orientations des objets (trône 3,8 m, lions 1,7 m, braseros 1,5 m,
colonnes 8 m de rayon de collision 0,85 m, sphères 1,7 m, vases 1,1 m) ; colonnes à x = ±5 m ;
estrade de 9 m, marches de 0,7 m ; feu : 28 particules, vacillement de 18 %. Textures : dalles de
1,2 m (tuile de 2,4 m), briques en tuile de 4 m, motif du tapis tous les 1,26 m, marches en marbre
comme le sol, sol brillant (rugosité 0,55), filtrage anisotrope. Bannières de 1,2 × 4,8 m (1,3 × 5,2 m
derrière le trône), centrées à 5,2 m, ondulation de 4 cm ; fenêtres 2,2 × 3,9 m à z = 2,25, lumière 1,6 ;
vitrail 3,4 m à 6,3 m de haut ; tapisserie 3,4 × 4,5 m. Rayons : 8 m, pente 0,75, 36 grains,
volume 0,2 par mètre, tache 1,0. Caméra inclinable de −60° à −10° (départ −28°), glisser vers le
haut = regarder plus haut.

## Valeurs par défaut [D] du récit, lot 1

Bouton contextuel à 1,5 m + rayon de l'objet, regard à ±60° ; plan sur l'épaule à 2,8 m, −10°,
0,9 m à droite, visée à 1,5 m, en 0,6 s ; panneau de 3 lignes ; bannière de 900 px, objectif de
1 300 px ; cartes de choix de 620 px ; au-delà de 3 bannières en file, regroupement « N nouveautés ».

## Valeurs par défaut [D] du combat, lot 1

Chiffres de `data/battle/*.json` (ceux du dossier des systèmes, plus : soin = puissance × Esprit ÷
(Esprit + 30), Lié = 50 % en plus, IA 45 % de techniques) ; interprétations listées dans
`docs/tech/combat.md` ; arène d'essai (pierre sombre, lune, deux braseros turquoise), camps face à
face sur l'axe x, caméra à 10 m et 4,6 m de haut ; plaques de 250 px, cartes de 440 × 150 px,
actions de 300 × 140 px.

## Valeurs par défaut [D] des personnages

Budgets : héros 60 000 triangles, principal 30 000, soldat 15 000, figurant 8 000 ; textures
2 048 px (héros, principal) ou 1 024 px ; 200 000 triangles de personnages à l'écran. Fondu entre
animations 0,2 s. Fatou : environ 40 ans, foulard ocre, tenue indigo délavé, tablier et couteau au
fourreau ; Nalé : robe de fête indigo à soleil levant, diadème de laiton ; garde : tunique
matelassée rouge latérite, écailles de bronze à veine braise, écharpe rouge et noir.

## Valeurs par défaut [D] du son

Musique -18 LUFS, jingles -17, bruitages -20 ; OGG q5 / q4 ; fondu 1,2 s ; pas aux phases 0 et
0,5 au-dessus de 0,3 m/s ; feu audible à 9 m ; budget audio 12 Mo (`data/audio/audio.json`).

## Reportés (rendu)

- Combat : les plaques de deux ennemis proches peuvent se chevaucher ; les ennemis et Alma sont
  des volumes neutres (aucun modèle) ; les médaillons de la file montrent des initiales en
  attendant les portraits.

- La tenue du modèle 3D (tunique bleue) ne suit pas encore `DA_KAME` (prince en violet et or,
  brassards, demi-clé) : modèle de démo à refaire avant le jeu (registre des droits).

- Le trône doré paraît vert sous les braseros turquoise (volumes neutres, sans importance avant la phase 2).
- Salle éclaircie le 9 décembre après le premier essai sur S24 (ambiance [D] : 51626e × 1,5, exposition 1,3, torches 6,0 sur 13 m) ; le vrai éclairage viendra avec la salle modelée.
