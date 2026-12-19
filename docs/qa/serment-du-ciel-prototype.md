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

## Contrôles définitifs

**111 tests GUT /22 251 assertions réussis** sur la source `0db27fdb` (20 scripts),
**31 tests Python réussis** (21 existants, dix du prototype). Dix tests GUT du prototype
couvrent enfant refusé, absence de déblocage, trajectoire, prise IK, contact et sol réels,
résolution unique, restauration, mouvements réduits et bas, géométrie, observateur libéré
et vrai squelette piloté sans ticks automatiques. Taille, données, traductions et budget
d’assets conformes. Les avertissements ObjectDB et ressources retenues à la fermeture de
certains tests persistent ; aucune fuite déclarée résolue.

## Échecs et corrections

Le premier contrôle de la vraie pointe a trouvé un dépassement de 0,61 m au premier choc.
L’arrêt du bond est reculé de 0,60 m ; la plongée vise le sol près du garde. Le manifeste
rejette une pointe traversant le soldat ou une frappe finale en l’air. Éclat local également
atténué en mouvements réduits. Premier film `7f5f8b8d`, run `50276023225`, écarté et archivé
avec son contrat initial dans `essai_1/` : plan trop large et bronze uniforme également.

Les rendus intermédiaires `df85dbb8` /run `50277781499` et `81f19f87` /run `50278362349`
sont rejetés par le contrat natif : garde figée pendant le mouvement, malgré les pistes
cuites valides en headless. La démonstration prépare désormais le clip avant son horloge,
pilote le vrai AnimationTree en mode manuel avec le temps de la racine/caméra/effets et
restaure son mode d’origine. Régression sur la vraie pointe, réellement levée puis au sol.
Preuves des échecs dans `essai_2/` et `essai_3/`.

La passe visuelle réduit le recul et rapproche la caméra pendant la plongée, réutilise le
bronze patiné du décor (droit existant), ajoute crêtes à sommet plat, bordures et tracés lumineux.
La brisure fait face au plan de jeu ; les plaques sont masquées pendant l’ascension, puis
restaurées avec le menu. Aucun asset externe ajouté.

## Preuve retenue et revue

Rendu natif **réussi et relu**, source `0db27fdb9fe81928e84a6c62282984294367c5ee`,
[run `50279733381`](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50279733381),
artifact `17218962250`, SHA-256
`c6b7bad395362fdf18d79a6253a56b5d98dfdbebab6fe8e4814b924aec30349d` vérifié.
**13 PNG et film 1280×720 muet de 11,27 s**, attaque 8,73 s récupération comprise.
Le contrat natif réussit aussi sur l’archive téléchargée. Un seul choc/résolution,
dégâts 159 d’une Percée existante, énergie 75, absence de dérive, caméra et menu retrouvés.
Pointe au premier choc : `(2,113 ; 1,015 ; 1,395)` pour une cible à `(2,1 ; 0 ; 1,4)` ;
pointe finale à environ **1,2 cm du sol** dans l’image du contact.

Revue des 13 PNG sur planche et vues brutes, aperçu sur toute la durée à 0,8 image/s,
puis ascension 4–5,1 s à 4 images/s, plongée/choc/réception 7–8,6 s à 6 images/s et
retour 9–10,9 s à 3 images/s. Le corps suit désormais le clip, la pointe se lève puis
rejoint le sol, le choc reste lisible et le menu revient à droite.

**Prototype de mise en scène livré**, sans validation comme animation finale. Gestes
procéduraux, pose aérienne tenue, couronne facettée et sombre, filaments géométriques :
ces éléments demandent encore une passe artistique. Le lointain très clair en haut à
gauche est hérité du décor. Ce prototype ne promet pas la finition d’un Final Fantasy ou
d’Expedition 33. 30 Hz imposés au film, **aucune mesure FPS**, téléphone, nuit ou campagne
complète annoncée. Tests headless/Dummy, rendu Xvfb/Dummy distant, MP4 sans piste audio.

[Film muet](../../art/animation/serment_du_ciel/native_v4/serment.mp4),
[planche](../../art/animation/serment_du_ciel/native_v4/planche.jpg),
[provenance](../../art/animation/serment_du_ciel/native_v4/provenance.json),
[JUnit final](../../art/animation/serment_du_ciel/native_v4/junit.xml).

## Reproduire

Contrôle sans écran :
```sh
godot --headless --audio-driver Dummy --path . --fixed-fps 30 --quit-after 900 -s tools/capture/capture_serment.gd -- --controle
```
Film natif sur une machine disposant d’un écran virtuel Xvfb : `tools/capture_serment.sh`.
Ce script refuse de filmer sans Xvfb, vérifie le cadre 1280×720, rejette les erreurs de script,
retire l’audio et vérifie le manifeste. Sorties dans `build/captures/serment_du_ciel/`.


## Passe artistique du 18 décembre — film natif relu

Couronne à tranches biseautées et sommets courbes, bronze plus lisible avec lumière locale
sans ombre au niveau haut. Éclairs sur rubans à cœur et halo dégradés, sans texture externe
ni temps shader autonome ; synchronisation conservée avec la séquence. Deux poses ajoutées
à la suspension ; réception resserrée de 0,45 à 0,20 s après le choc, amplitude conservée.
La garde utilisée avant le prototype est désormais restaurée, y compris la nouvelle garde adulte.
Douze tests /1 344 assertions et dix tests Python réussis ; contrôle headless 11,23 s conforme.
Natif relu : `native_v5`, run `50293184538`, source `b0c7f330`, artifact `17226110535`,
SHA256 `282056ae94ada3a548a69773826a2560537b4b2fb0e87e292ed8d850ffddd927`.
Film 11,27 s muet, 13 PNG et contrat vérifiés après téléchargement ; aperçu entier puis
suspension et plongée/réception relues. Couronne plus lisible, halo plus doux et absorption
plus vive acceptés pour cette passe ; mouvement aérien encore discret, gestes procéduraux
et anneaux de choc à affiner. Le prototype reste isolé.
