# Le Serment du ciel — prototype Godot

## Périmètre

Kevin demande une démonstration spectaculaire sur la même branche, sans fusion, avec tests
sans fenêtre ni son. Prototype isolé de présentation, **pas une technique livrée au joueur**.
Il ne figure ni dans les techniques, ni dans les mouvements, ni dans les menus de campagne.
Le banc utilise Kamé adulte et une cible à 900 PV ; au seul choc final, il résout une Percée
existante pour vérifier les chiffres et le HUD. Ses dégâts et son coût ne constituent pas
l’équilibrage du Serment. Aucun déblocage, progression ou nouveau pouvoir canonique.

## Réalisation

Chronologie [D] dans `data/battle/prototypes/serment_du_ciel.json` : charge, bond vers le
soldat, résistance, élévation de la lance et ascension, couronne brisée, convergence,
plongée, impact, réception lourde et retour. Environ 8,5 s de mouvement, 8,67 s récupération
comprise au contrôle. Couronne en bronze modelée dans Godot, chevrons lumineux, circuits au
sol, filaments concentrés, convergence et colonne de foudre, onde et débris géométriques.
Caméra du jeu déplacée pour révéler la couronne ; lumière du lieu temporairement atténuée.
Restauration du corps, caméra, éclairage et ressource Environment à la fin.

Le clip est cuit à partir de la garde existante, avec cinématique inverse analytique des
deux bras sur le même manche. Ce n’est ni une capture de mouvement neuve ni un clip Blender
livré par Claude. Modèle, lance, cour et HUD réels ; aucun asset externe ni génération payante.
Mouvements réduits : caméra fixe, filaments de convergence masqués, éclat atténué.
Niveau bas : pas de nouvelle lumière et nombre de débris réduit. Pas d’adaptation 2D ici.

## Contrôles

Premier contrôle headless : une résolution, un contact final, 13 vues, aucune dérive et
caméra restaurée. Correction de l’observateur de capture après libération du prototype,
avec régression GUT. Sept tests Python vérifient le contrat de preuve : résolution unique,
récupération, cadre de la couronne, absence de déblocage, dérive et interdiction de piste audio.
**110 tests GUT /22 247 assertions réussis** après correction du raccord (20 scripts),
**30 tests Python réussis** (21 existants et neuf du prototype). Neuf tests du prototype
couvrent enfant refusé, absence de déblocage, trajectoire, prise IK, contact et sol réels,
résolution unique, restauration, mouvements réduits et bas, géométrie et observateur libéré.
Taille, données, traductions et budget d’assets conformes. Les avertissements ObjectDB et
ressources retenues à la fermeture de certains tests persistent ; aucune fuite déclarée résolue.

Le contrôle de la vraie pointe a trouvé un dépassement de 0,61 m au premier choc.
L’arrêt du bond est reculé de 0,60 m ; la plongée vise le sol près du garde. Le manifeste
rejette une pointe traversant le soldat ou une frappe finale en l’air. Éclat local également
atténué en mouvements réduits. Le premier film, source `7f5f8b8d`, run `50276023225`,
artifact `17218690121`, est écarté ; preuve conservée dans `art/animation/serment_du_ciel/essai_1/`.
La revue visuelle constate aussi un plan trop large au choc et un bronze uniforme. La passe
suivante réduit le recul, rapproche la caméra pendant la plongée, réutilise la matière de
bronze patiné du décor (droit existant), ajoute crêtes à paliers, bordures et tracés turquoise.
Le cadre de la couronne et des corps est contrôlé à nouveau en headless ; treize vues,
8,67 s pour l’attaque et 11,17 s pour le banc. Neuf tests ciblés /277 assertions réussis après les premiers réglages.
Les rendus intermédiaires `df85dbb8` /run `50277781499` et `81f19f87` /run `50278362349`
sont rejetés par le contrat natif : la garde pouvait rester affichée pendant le mouvement,
malgré les pistes cuites valides en headless. La démonstration prépare désormais le clip
avant son horloge et pilote l’AnimationTree en mode manuel avec le même temps que racine,
caméra et effets, puis restaure son mode d’origine. Régression sur le vrai squelette privé
de ticks automatiques : pointe réellement levée puis posée au sol. **10 tests ciblés /281
assertions réussis** ; une dixième régression Python refuse la garde pendant le plan couronne.
La brisure est tournée vers le plan de jeu et les plaques sont masquées pendant l’ascension,
puis restaurées avec le menu. Contrôle headless final conforme : attaque 8,73 s, banc 11,23 s.
Nouveau rendu natif en cours ; **le headless ne valide pas les images**.
La preuve sera filmée sous Xvfb distant, audio Dummy, puis encodée sans piste audio.
Aucun téléphone, nuit, campagne complète ni mesure FPS annoncés.

## Reproduire

Contrôle sans écran :
```sh
godot --headless --audio-driver Dummy --path . --fixed-fps 30 --quit-after 900 -s tools/capture/capture_serment.gd -- --controle
```
Film natif sur une machine disposant d’un écran virtuel Xvfb : `tools/capture_serment.sh`.
Ce script refuse de filmer sans Xvfb, vérifie le cadre 1280×720, rejette les erreurs de script,
retire l’audio et vérifie le manifeste. Sorties dans `build/captures/serment_du_ciel/`.
