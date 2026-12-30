# Prochaine passe artistique — Ngono, sans modifier l’histoire

Le lot `5d6cbaac` corrige contacts / appuis / châle / cadrage. Il ne rend pas la chute et les expressions équivalentes à une performance d’acteur. Avant toute retouche, revoir le film continu `/private/tmp/ngono-continuite-5d6c.mp4` et les preuves `docs/qa/captures/campagne-2026-12-24/reference-ngono-surfaces/`.

## Priorité 1 : chute avec transfert de poids

Base : `assets/personnages/ahou/ahou.glb`, personnage Ngono, taille jeu 1,62 m, yaw de modèle 180°, tenue Kadi et châle dédié. Ne pas remplacer le corps partagé d’Ahou. Produire un dérivé ou un clip séparé sur son squelette existant ; conserver UV, proportions, matériaux, noms d’os et clips actuels. Aucun nouveau choix ou texte.

La prise `antichambre_ngono` dure 3,6 s : course existante jusqu’à l’interposition, blessure sous l’épaule vers 1,25 s, retenue / perte d’appui puis pose couchée finale à 3,6 s. Dans le film continu, examiner 23,5–27 s, puis le corps entier à 34,7 s. La silhouette arrière et la robe doivent suivre le transfert de poids ; éviter une rotation du corps entier qui donne l’impression de flotter. Ne pas résoudre le problème en remontant tout le corps : crâne et pieds sont maintenant près du tapis.

Reprendre les positions / yaw et la pose finale depuis `data/recit/interpretation_3d.json`. Livrer une prévisualisation de profil et depuis la caméra réelle, avec sol et partenaires ; aucune bande sonore. Vérifier la transition réelle, pas seulement la pose finale. Le châle possède un seul correctif couché : toute nouvelle déformation du thorax doit être accompagnée d’une nouvelle mesure de son écart à la peau.

## Priorité 2 : regard et visage contenus

Ngono se concentre sur son fils, ne demande pas pardon, puis ferme les yeux. Essomba refuse son héritage, puis retire sa main. Conserver cette ambiguïté ; pas de sourire, triomphe ni réconciliation ajoutée. Améliorer paupières / direction du regard / tension du visage sur le modèle existant, sans changer l’identité de Ngono. Revoir 37–55 s avec le vrai panneau. La broche cyan et le tapis sont visuellement forts : proposer séparément une planche de valeur avant de toucher la palette existante.

## Priorité 3 : main tenue

Revoir 35,5–38 s puis 49,5–55,5 s. Préserver le poignet naturel et la descente depuis le dessus ; pas de doigts qui se traversent pendant l’approche. La peau est actuellement stylisée. Si les doigts sont retouchés, fournir GLB dérivé + source Blender, références de paume et nouveaux repères ; refaire les mesures et la revue native. Ne pas conserver aveuglément les offsets calibrés pour l’ancien maillage.

## Critères de livraison

Fichier `.blend`, GLB réimportable et manifeste des modifications / droits / noms de clips ; comparaison avant-après sans texte aux trois fenêtres critiques. Ni fenêtres de test au premier plan, ni son. Exécuter `test_ngono_contact_reference.gd` et `test_ngono_reference.gd` en headless / Dummy aux deux niveaux, puis vérifier passage rapide, mouvements réduits et reprise. Les tests de contacts ne remplacent pas la revue du mouvement. Proposer le dérivé sur une branche, aucune fusion automatique.
