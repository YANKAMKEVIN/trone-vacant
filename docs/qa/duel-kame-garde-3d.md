# Duel Kamé–garde : garde vivante et lecture du contact

Branche `codex/kame-garde-approche`, PR #339, sans fusion. Lot A de Claude intégré
sans remplacer le maillage actif ; les lots B/C restent attendus.

## Comportement livré

- Garde Frapper de 3,20 s bouclée, sans image figée ni respiration accélérée au retrait.
- Estoc avec son anticipation originale, récupération entièrement attendue ; deux mains
  sur la lance pendant l'approche et le retour. Les autres prises restent distinctes.
- Duel à deux : caméra plus latérale et plus basse, pieds inclus dans le calcul du cadre.
  Les limites des salles et l'option de mouvements réduits restent appliquées.
- Frapper de Kamé : plan de contact propre et huit petits éclats dorés de 0,16 s,
  au lieu du grand trait blanc et de la gerbe qui masquaient le manche.
  La riposte ordinaire du garde reçoit un petit contact acier dans ce duel ; les autres
  techniques et le 2D gardent leurs effets. Les replis d'animation pour adultes et cibles
  basses sont conservés. Les humains 3D conservent leurs textures pendant le choc,
  au lieu d'être recouverts par une silhouette blanche opaque.

## Contrôles

Local uniquement headless / audio Dummy : **44 tests /1 099 assertions réussis**
sur la révision finale (garde, trois attaques originales, raccords, cadrage, approche,
cadence, murs et traduction). [Reçu du lot](mesures/duel-vivant-tests.json).
Les origines des deux pieds dérivent de **0,019 et 0,010 mm** sur deux boucles
(ce ne sont pas des mesures de semelles ou d'intrusion du manche).
La prise réelle reste à **1,04 mm à ×1 /0,39 mm à ×2**, seuil de 5 mm conservé.
Réglages [D] dans les données : entrée sans fondu supplémentaire, sortie sur 60 ms,
contact doré `e6c58e`. Les animations procédurales gardent leurs fondus usuels.

La CI précédente a décelé un cache technique 2D oublié dans le classement des traductions :
corrigé ; **11 tests /193 assertions** réussis. Données, taille et budget vérifiés.
Le banc compile avec les autoloads du jeu ; sept tests Python rejettent notamment
une action refusée ou des dégâts sans réaction corporelle.

Le banc complet isole deux combattants dans la vraie cour (pas une preuve de campagne).
Huit secondes d'attente, deux estocs encadrant une riposte, retours complets, HUD du jeu.
Les combattants actifs sont désignés avant chaque décision ; les règles appliquent
réellement les dégâts et `BattleScene.show_impact` affiche les conséquences du jeu,
chute et secousse comprises. La victoire finale est exigée par le vérificateur.
Exécution headless à 30 Hz : **36,28 s**, même corps sur les trois actions,
excursion de buste **17,24 mm**, dérive finale des trois racines **0 m**.
Dégâts réels **79 /58 /82**, deux réactions de buste d'environ **12°**, puis chute.
Le vérificateur exige aussi les images de l'approche, du contact, du recul et du retour,
une image non noire et un MP4 sans piste audio. La cadence est imposée, ce n'est pas
une mesure de fluidité du jeu.

## Revue native

Premier cadrage rejeté à la revue : un poteau sans collision masquait le garde en attente
et à l'approche. Le contrôle utilise désormais les accessoires visibles du lieu, y compris
à travers la hiérarchie réelle Place → Rencontres → Combat → Terrain. Angle de départ
45° et angles de repli dans les données ; aucun décor caché ou déplacé pour la capture.
Le plan de tour reprend l'angle dégagé. Régression reproduite dans la vraie cour à 65°.
Trois tests /28 assertions et six tests /69 assertions de réaction réussis après correction.
Le contrôle complet mesure **1 096 images /0 image masquée par les accessoires**.
Le test de direction isole maintenant la pose de base : la respiration a son propre test,
et ne doit pas fausser le signe du recul additif.

Le film précédent rognait le HUD : MovieWriter utilisait le format 1170 ×540 du projet
alors que la fenêtre et les PNG étaient en 1280 ×720. Dimensions fixées avant son
initialisation, test de rejet de l'ancien format, puis précontrôle natif de quelques images
avant le long rendu. Aucun réglage de fenêtre du jeu n'est modifié sur disque.
Sources du diagnostic : [initialisation MovieWriter](https://raw.githubusercontent.com/godotengine/godot/master/main/main.cpp),
[recadrage MovieWriter](https://raw.githubusercontent.com/godotengine/godot/master/servers/movie_writer/movie_writer.cpp).
L'essai de lecture de l'en-tête en headless a planté le pilote de rendu dummy : il n'est pas
utilisé comme validation d'image et ne sera pas rejoué localement. Toute validation vidéo
est réservée à Xvfb distant avec pilote audio Dummy.

[Rendu natif final réussi — run 49959887135](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49959887135),
code `3942dc60`, Xvfb distant / audio Dummy. **30 PNG relus** (cinq planches et vues
de contrôle), film **36,60 s /1280 ×720 /30 Hz, sans piste audio**, échantillonné sur
l'ensemble du duel puis autour des trois contacts, de l'approche et du retrait.
Le vérificateur de preuve est aussi réussi sur l'archive téléchargée.

[Film brut conservé](../../art/animation/kame_garde_vivante/native/duel.mp4),
[aperçu](../../art/animation/kame_garde_vivante/native/apercu.jpg),
[comparaison du cadrage](../../art/animation/kame_garde_vivante/native/cadrage-avant-apres.jpg),
[manifeste](../../art/animation/kame_garde_vivante/native/duel.json) et
[provenance](../../art/animation/kame_garde_vivante/native/provenance.json).

Constat visuel : garde et approche dégagées, lance et pieds lisibles, corps texturés au
contact, riposte, récupération et chute visibles, carte d'équipe et file des tours entières.
La respiration reste discrète au plan large. Le tout début du banc contient encore un
bref échauffement de pose/UI et une lueur de préparation ; aucune coupe n'a été appliquée
au film brut. Les pas restent procéduraux, les transferts artistiques B/C ne sont pas livrés.
Ce lot améliore les raccords et la lecture ; il ne valide pas un rendu artistique final.
Ne pas considérer la qualité visuelle finale comme validée sur les seuls contrôles headless.
Le pagne, les doigts, la prise source et les futurs transferts artistiques restent hors de ce lot.
