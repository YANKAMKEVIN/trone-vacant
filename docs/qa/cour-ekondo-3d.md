# Cour d’Ekondo — première construction 3D

Branche `codex/cour-ekondo-3d`, depuis `main` (`a9978cd5`, PR #339 fusionnée).
PR [#340](https://github.com/YANKAMKEVIN/trone-vacant/pull/340) en brouillon, sans fusion.

## Ce qui est construit

Architecture réelle, via `RoomBuilder`, donc présente dans le lieu de campagne et dans
le banc de duel : galerie de chaume et bronze, claustra en volume, porte traversable,
verrou sur piédroit, conduits de céramique, dallage concentrique avec joints géométriques,
fougères aux marges. La palette et les dimensions sont dans les données.
Les anciens poteaux autour de l’aire centrale sont retirés ; râteliers et arbres restent
aux bords. La sortie est conservée à l’est et les positions de Sékou/Tidiane sont inchangées.

Les peintures déjà au registre apportent albédo, relief et rugosité. Les volumes sont
regroupés par matière/module. L’image cible est archivée comme référence hors export,
elle ne sert pas de fond à la scène. L’ancienne LightmapGI est retirée du lieu : ses UV
et ses ombres ne correspondent plus à la géométrie.

## Contrôles

- **72 tests GUT / 6 488 assertions réussis** : architecture, accès, positions de combat,
  cadrage, bâtisses, chapitre 1, narration et combats du chapitre 1.
- Régression de l’ancien poteau conservée dans un témoin dédié hors décor joué ;
  capture sans voile de chapitre également vérifiée.
- **7 tests Python du contrat de capture réussis**.
- Données : 1 861 fichiers ; code : 1 229 fichiers sous 400 lignes ; 4 723 textes traduits.
- Assets inchangés : 361,1 Mo 3D +14,5 Mo haut +92,6 Mo 2D ; version vérifiée.
- Estimation statique de la salle seule : **28 appels /75 062 triangles**, sans personnages,
  ciel ni passes d’ombre. Les budgets de la vraie scène passent aux trois niveaux dans
  `test_chapitre1`. Cela ne mesure pas les FPS sur appareil.
- Duel headless à 30 Hz : victoire, même corps, 36,28 s, **1 096 images /0 masquage par
  les accessoires**, trois actions, dégâts réels et réactions. Ce détecteur vise les
  accessoires ; la revue native contrôle aussi visuellement la nouvelle architecture.
- Les tests signalent des instances/ressources encore retenues à la fermeture GUT ;
  aucune absence de fuite annoncée.

## Preuve native finale

[Run 50114123538](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50114123538),
code `97e1829ab1096189fe2e9653751c80842d80743c` : **deux PNG 1280 ×720 relus en entier**,
caméra et HUD du jeu, écran virtuel Xvfb distant, audio Dummy. Les captures sont brutes.
Elles montrent le menu Frapper/Techniques/Posture/Objets/Défendre à droite,
les deux corps et leurs pieds visibles, le dallage, la galerie et la porte dégagés.
Lumière locale [D] : élévation 28°, azimut 250°, énergie 1,25 ; aucune autre région changée.
L'écart de finesse avec le concept reste visible : détail des formes et des matières
à enrichir dans une prochaine passe artistique ; pas de fidélité pixel pour pixel annoncée.

![Cour dans Godot](../../art/environnements/cour_ekondo/native/cour_menu.png)

[Seconde image](../../art/environnements/cour_ekondo/native/cour_menu_suite.png),
[manifeste](../../art/environnements/cour_ekondo/native/cour.json),
[provenance et empreintes](../../art/environnements/cour_ekondo/native/provenance.json),
[JUnit lot](../../art/environnements/cour_ekondo/native/gut-lot.xml) et
[JUnit climat](../../art/environnements/cour_ekondo/native/gut-climat.xml).
Le total des tests est dédupliqué par `(classe, nom)` entre ces deux exécutions.
Estimation statique du banc avec décor/corps/ciel : **101 appels, 118 571 triangles,
une lumière à ombre** ; pas une mesure de FPS sur téléphone.

Premier film/run `50110359254` retiré : faces du dallage inversées, ancien sol visible.
Régression sur le sens des faces ajoutée et réussie. Parvis ajouté, sous-sol changé en terre,
manguiers déjà enregistrés réemployés. Murs et banc ont leurs collisions, test physique
par rayons et passage du portail réussi. Deuxième run `50113136712` relu puis remplacé
par la passe chaude ci-dessus. Aucun film de ces versions retirées livré comme preuve finale.

## Limites

Première construction jouable de cette direction artistique, pas une reproduction pixel
pour pixel du concept généré. Personnages et animations conservés. Pas de nouvelle histoire,
pas de changement d’équilibrage, pas de performance mobile mesurée, pas de test sur téléphone.
La CI complète de la PR doit être verte avant toute fusion ; aucune fusion effectuée.
