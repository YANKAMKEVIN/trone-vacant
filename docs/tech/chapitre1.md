# Chapitre 1 : l'enfant des Monts (dossier 01)

Le chapitre 1 du dossier 01 (« Les Monts Voilés », v1 validé par Kevin le 9 décembre,
https://claude.ai/artifact/LBZaN85WNVMKkcsubyV57Y) se joue de bout en bout, sur le modèle du
prologue : **lot 1 « mécanique »** en volumes neutres (ce document), **lot 2 « lieux peints »**
d'après les images cibles `docs/design/reference/CH1_*.webp` (validées le 10 décembre).
Départ direct : `--depart=chapitre1`. Le prologue y mène tout seul : après le titre, Kamé est au
pied du Sentier des brumes. Le bot : `tools/bot.sh chapitre1 --depart=chapitre1` (en CI, 8 s).

## Les étapes

| Étape | Lieu (moment) | Scènes | Ce qui s'ouvre |
|---|---|---|---|
| 1. La montée | Sentier des brumes (nuit) | `ch1_01_montee`, `ch1_01_porte` | — |
| 2. Le foyer | Refuge des Maîtres (nuit) | `ch1_02_foyer`, `ch1_foyer` (SE REPOSER, à volonté) | le foyer : repos et sauvegarde |
| 3. La lance du père | Refuge (matin), Cour d'armes | `ch1_03_lance`, `ch1_03_cour` | la lance ; DÉFENDRE et les objets après le premier duel perdu |
| 4. La désobéissance | École (jour), Forêt (jour), École (soir) | `ch1_04_berger`, `ch1_04_depart`, `ch1_04_foret`, `ch1_04_retour`, `ch1_04_aveu` | Assaut (dans la colère) ; ennemis visibles, Avantage, Embuscade |
| 5. Le Cercle des Rois | Cercle (jour), École (soir) | `ch1_05_cercle`, `ch1_05_veine`, `ch1_05_secret`, `ch1_05_marchand` | les secrets du roi (`secret.roi_01`) |
| 6. L'épreuve de la brume | Forêt (nuit) | `ch1_06_epreuve`, `ch1_06_leopard` | combat à tenir, faiblesse au feu |
| Le saut de 7 ans | École, la falaise (matin) | `ch1_07_saut` | carton « Sept ans plus tard. », `chapitre1.fini` |

Le fil de l'histoire tient dans un drapeau, `ch1.etape` (montee, foyer, lance, cour, berger,
desobeir, foret, aveu, cercle, marchand, epreuve, saut, fin) : chaque scène d'arrivée l'attend.
Lieux : `data/lieux/{sentier_brumes,refuge_maitres,ecole_monts,cour_armes,cercle_rois,foret_brumes}.json`,
tous sous le climat des Monts Voilés (`monts_voiles`, chapitre 1 : fin des pluies, Froid).
Portes du hub (OUVRIR) : École ↔ Refuge, École ↔ Cour d'armes.

## Combats (8)

`data/battle/rencontres.json` (`ch1_*`), placements `data/battle/placements/{cour_armes,foret_brumes}.json`.
Le poteau, deux duels contre Tidiane (entraînement ; le premier est perdu d'avance : Tidiane ne
peut pas tomber), trois groupes d'éclaireurs de la Lance avec Tidiane (deux sur le sentier, à
guetter ; le dernier, avec un loup dressé, barre la ravine et est lancé par la scène), deux loups
la nuit, le léopard. Fourchettes de victoire tenues par `test_battle_balance` ; chaque combat est
gagné par la graine du bot (`test_chapter1_battle`).

## Ce qui a été ajouté au moteur

- **Déblocages** ([Unlocks], `data/recit/deblocages.json`) : après le prologue, chaque système
  de combat (DÉFENDRE, objets, changer, chaque posture, arme et imprégnation) est fermé tant que
  son drapeau `deblocage.<x>` n'est pas posé. Fermé = refusé par les règles (« Pas encore
  appris. »), absent des menus, DÉFENDRE caché, jamais choisi par l'IA. Le prologue garde son
  combat tel qu'il a été validé.
- **Entraînement** (`entrainement`) : une défaite ne ramène pas à la sauvegarde ; « À TERRE »,
  l'histoire continue.
- **Combat à tenir** (`tenir`, `tenir_nom`) : gagné quand l'équipe est debout au tour donné ;
  compteur « JUSQU'À L'AUBE · 3 / 16 » sous la file ([HoldCounter]).
- **Ennemi inabattable** (`inabattable` dans la rencontre) : jamais sous 1 PV.
- **Arme prêtée** : l'arme de départ d'une rencontre s'ajoute aux armes du combattant (la torche,
  `frapper_torche` : feu, fait reculer dans la file).
- **Bilan** : alliés tombés (`tombes`), décisions, entraînement. Le monde pose `issue.<groupe>`
  et `tombe.<groupe>.<combattant>`.
- **Groupes** : `si` (condition) et `sur_demande` (posé seulement quand une scène le lance).
- **Récit** : étape `ajoute` (compteur, l'Allégeance en silence), conditions avec `|`,
  événements `foyer` (toute l'équipe soignée ; la fin de scène sauvegarde) et `carton`
  ([StoryCard]), verbe SE REPOSER, `epargne` sur un combat (pose des drapeaux si l'équipe n'a
  jamais lancé ces techniques).

## L'Allégeance en silence

`allegeance.tidiane` : +10 à sa première apparition (`ch1_03_cour`), +5 s'il n'est tombé dans
aucun combat de la Forêt (Kamé a protégé ses arrières), +3 si Kamé avoue. Rien ne l'affiche.
Traces : `ch1.aveu` / `ch1.mensonge`, `ch1.tidiane` (sauve, blesse), `trace.misericorde` (le
léopard tenu sans jamais la lance).

## Valeurs par défaut [D]

- Répliques hors dossier 01 (montée, berger, désobéissance, forêt, retour, mensonge, veine,
  inscription, épreuve, saut) ; texte de l'inscription de Ndoumbé jeune ; gestes entre parenthèses.
- Lieux en volumes neutres (tailles, colonnes = stèles, poteaux, pins) ; moments de chaque étape.
- 8 combats au lieu d'environ 12. Progression : chaque rencontre a son `niveau_equipe` (3 à 6) ;
  Kamé passe du niveau 3 au niveau 7 (`docs/etat-projet.md`, « progression »).
- Combats : profils de Tidiane (bouclier et lance courte, « Mur de l'École » = Bouclier sur tous
  les alliés), poteau, éclaireurs (portrait du soldat de la Lance, figure du garde), loup gris,
  léopard des brumes (520 PV, faible au feu), torche (puissance 45, recul 0,5) ; léopard à tenir
  16 tours ; le dernier groupe d'éclaireurs a un loup dressé.
- Les éclaireurs se tiennent sur le sentier (terrain décalé de 2,6 m) ; guet de la salle du trône.
- La miséricorde : jamais frapper le léopard à la lance (`frapper_lance`, `percee`, `balayage`).
- Verbe SE REPOSER (absent de la liste de la bible).

## Routes tracées

Le Sentier et la Forêt des brumes sont des lieux tracés (`docs/tech/traces.md`) : lacets,
dénivelés, détours avec trouvailles, postes ennemis dans des trouées plates, hautes herbes pour les
prendre à revers. Les terrains de combat de `data/battle/placements/foret_brumes.json` sont dans
les clairières du tracé, ennemis sur le chemin.

## Lieux peints (lot 2)

D'après les images cibles `CH1_*.webp`. Sources sur la branche `claude/chapitre1-lieux-sources`
(`art/chapitre1/sources/`, `kling.tsv`, `higgsfield.tsv`).

- **Pièces uniques** (Higgsfield, Meshy 7, 38 crédits chacune) : pin tordu, stèle à glyphes, grande
  stèle, pont de corde, grande maison, porte du monastère, foyer de pierre, pilier sculpté, râtelier
  de lances, poteau d'entraînement, mannequin de paille. Allégées par `tools/assets/objets_chapitre1.sh`
  (le pin et la porte, que la simplification ordinaire ne réduit pas à cause des coutures d'UV,
  passent par `tools/assets/simplifie_permissif.mjs` : pin 28 900 → 8 600 triangles).
- **Décor courant, gratuit** (règle de Kevin du 10 décembre : les crédits Higgsfield vont aux pièces
  uniques) : section `batisses` d'un lieu, bâtie par [KitBuildings] avec les textures du lieu
  (`terre`, `pierre_seche`, `chaume`, `bois`, `roche`, `tissu`) : `maison` (soubassement, murs, porte,
  fenêtre, toit de chaume en pyramide), `abri` (plateforme, quatre poteaux, toit), `muret`, `rocher`
  (sphère bosselée, forme stable par son nom). Chaque bâtisse a sa collision.
- **Textures** : `tools/assets/textures_chapitre1.py` (raccordables 1 024 px ; nuages en panneau ;
  bannière, nattes et cercle gravé détourés). Une zone avec `decal` pose une image à plat au sol,
  sans collision (nattes du refuge, cercle des Rois).
- Tests (`test_chapitre1.gd`) : chaque lieu peint, rien de solide sur un point de passage (déclencheurs,
  acteurs, départ, chemin du bot) ni sur les places des combattants autour de chaque terrain de combat,
  budget aux trois niveaux.

## Personnages en 3D

Sékou, Tidiane (avec la course), le berger et le marchand rigués par Mixamo ; le loup gris et le
léopard des brumes sur le squelette de bête maison (`tools/assets/quadrupede_rig.py`), avec repos,
marche, course et attaque, jouée à chaque coup en combat (`CharacterModel.play_once`). En combat,
Tidiane, le loup et le léopard ont leur modèle (`figure`) et leur portrait dans la file des tours,
comme Fatou. Détail : `docs/tech/personnages.md`.

## Pas encore là

Poteau d'exercice modelé (encore un volume), technique apprise tous les trois secrets
du roi, Kamé à 19 ans et le chapitre 2, arbre de maîtrise.

## La porte de l'École s'ouvre ([HingedLeaves])

La porte peinte de `sentier_brumes` (`porte_ecole`) est un seul modèle : `HingedLeaves` en sépare les deux battants
dans le moteur et les monte sur gonds (découpe par modèle : `data/decor/battants.json`). Fermée, elle est inchangée.
Le récit l'ouvre par le drapeau **`porte_ecole.ouverte`** (étape `{"pose": {"porte_ecole.ouverte": true}}`), en 1,8 s [D],
tant que `ch1.etape` vaut `montee` ou `foyer` ; elle se referme ensuite d'elle-même. L'objet porte la clé
`"battants": {"si": "<condition>", "duree": <s>, "ouverture": <0 à 1>}` ; sans elle, le modèle n'est pas touché
(`porte_refuge` et `porte_cour` d'`ecole_monts`, même modèle, peuvent la recevoir). Une silhouette se place derrière,
vers (0 ; −30,2). La collision de la porte reste pleine.
La pièce derrière (planches sombres, sol dallé), les éclats de crépi des battants et le couvre-joint viennent de
`tools/assets/porte_monastere.py` (dans l'atlas du modèle, à lancer une fois sur le GLB d'avant). Les deux appliques
murales portent chacune une flamme (énergie 0,6, portée 6 m [D]) ; plus aucune au milieu de la baie.
