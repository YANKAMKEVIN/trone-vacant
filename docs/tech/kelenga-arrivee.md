# Kélenga : arrivée, Tribut, Assiatou

Branche `codex/kelenga-arrivee-tribut`, créée depuis `main` (`95ad6fc1`, PR #419 fusionnée).

Le début du chapitre relie la découverte du paysage à une perte concrète pour les habitants : le Tribut emporte les réserves, les semences et les cristaux qui alimentent le puits. Assiatou décrit les conséquences du lendemain avant d'envoyer Kamé parler à Koffi. Elle ne lui accorde encore ni confiance ni serment. Les répliques de cette passe sont des propositions éditoriales [D].

## Découpage

| Temps | Traitement 3D régional | Fonction du dialogue |
|---|---|---|
| Col | Panorama mobile de 4,8 s vers le village et le Grenier | Kamé confronte le souvenir de son père à ce qu'il va découvrir ; il veut écouter avant de se présenter. |
| Tribut | 7,8 s : arrivée du convoi, détail des sacs, ancien face au soldat | Semence confisquée, puits privé de cristaux, nom du percepteur ; l'ancien détourne Kamé d'une intervention immédiate et l'envoie vers Assiatou. |
| Assiatou | Approche de 2,6 s vers sa position réelle, puis dialogue | La doyenne nomme le coût humain, identifie Massamba et Koffi et garde ses distances. |

Le soldat et l'ancien ont des interlocuteurs explicites : leurs regards et les champs-contrechamps se répondent, plutôt que de s'adresser par défaut à Kamé. Ses observations sont filmées en plan rapproché. Les indications de gestes entre parenthèses ont été retirées de ces trois scènes ; cette passe ne prétend pas animer un coup de lance ou un mouvement de capuche.

La charrette transporte les sacs du modèle existant. Son déplacement et celui des gardes se terminent pendant l'ouverture : leur position n'est plus fonction de la vitesse de lecture du dialogue. Passer une ouverture avance également ses figurants à l'instant de fin du film, puis affiche la première réplique. Cela ne termine pas le récit et n'ouvre pas Assiatou prématurément.

## Intégration

- Les dialogues FR/EN sont partagés avec la 2D et les anciens petits lieux. Les plans sont réservés au parcours 3D régional, comme les ouvertures existantes.
- Aucun nouvel embranchement, acte d'Allégeance, indice sur Issa ou changement de sauvegarde.
- Fin du Tribut : `ch5.etape=kelenga`, `ch5.pas=2`. Assiatou débloque ensuite l'interaction avec Koffi ; celui-ci assure toujours le passage au soir.
- La région conserve sa condition d'activation `region.savanes` ; cette passe ne change pas la migration des anciennes parties.

## Vérification

`tests/integration/test_chapitre5_recit.gd` rejoue les trois scènes et vérifie l'ordre des interactions dans les deux cartes, sans accorder de serment ni révéler Issa. `test_scene_opening.gd` vérifie le passage immédiat du film du Tribut et la position finale de sa charrette, sans sauter la première réplique.

Parcours de jeu ciblé (sans fenêtre, sortie audio factice) :

```sh
godot --headless --audio-driver Dummy --fixed-fps 60 --path . -- --bot=chapitre5_kelenga --depart=chapitre5_kelenga
```

Les bots désactivent les plans filmés. Leurs résultats prouvent la progression et le déplacement, pas la qualité du cadrage. Une revue de captures natives des trois ouvertures reste nécessaire pour valider l'absence de masques visuels, les raccords et le rendu sur téléphone. Aucun rendu visuel n'est déduit d'un test headless.

Résultats locaux du 23 décembre 2026 : **37/37 tests ciblés, 262 assertions** ; bot ciblé **réussi**, 104,7 secondes de jeu simulées, aucune anomalie dans son rapport, sauvegarde et relecture comprises. Le bot a utilisé le même état initial que le nouveau départ `chapitre5_kelenga`. GUT signale encore un orphelin et des ressources retenues à la fermeture ; aucune erreur de script pendant les tests. Les résultats restent fonctionnels : cadrages écrits, mais non validés par une capture native lors de cette passe.
