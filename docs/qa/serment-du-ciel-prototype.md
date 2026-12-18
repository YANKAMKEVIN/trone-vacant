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
La sélection GUT finale et le rendu natif sont en cours ; **le headless ne valide pas les images**.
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
