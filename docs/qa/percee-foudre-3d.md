# Percée imprégnée de foudre — validation du pilote 3D

## Périmètre

Même branche, PR #340 en brouillon, aucune fusion. Kevin demande d’aller au bout des quatre
phases puis de s’arrêter. Les autres armes ne sont pas commencées.

- Préparation : garde à deux mains, appuis abaissés, filaments concentrés sur la vraie lance.
- Exécution : bond rasant réutilisé, trace de la pointe en espace monde, caméra locale.
- Contact : décharge pointe–buste, branches vers le vrai sol, anneau bref et réaction renforcée.
- Récupération : attendre le vrai OneShot, extinction, retrait et retour en garde sans dérive.

Les clips enfant originaux et la source adulte existante sont réutilisés ; l’habillage
procédural n’est pas un nouveau clip Blender. Aucun asset externe ajouté. Règles, puissance,
coût 25, accès au récit, Lance d’orage liée Kamé–Sika et version 2D inchangés.
Réglages [D] dans `data/battle/percee_foudre_3d.json`. Aucun texte joueur ajouté.

## Contrôles effectués

Godot headless, audio Dummy : **92 tests GUT /21 834 assertions réussis** (17 scripts).
Six tests du pilote couvrent sélection, enfant/adulte ×1/×2, résolution/contact uniques,
coût, exactitude du retour, fin du clip, nettoyage, annulation, mouvements réduits,
absence de lumière supplémentaire au bas, acteur tombé et conservation des critiques.
**21 tests Python réussis** : neuf duel, cinq cour, sept preuve signature.
Banc headless : quatre actions en 21,73 s, Frapper ordinaire puis trois Percée/Foudre,
énergie 75, cinq phases et absence de dérive. La cible à 900 PV est un réglage du banc,
pour lire toutes les réactions, sans déblocage de campagne ou changement des règles.

Les avertissements ObjectDB et ressources retenues en fermeture persistent. Ils ne sont
pas assimilés à des erreurs de script mais aucune résolution de fuite n’est annoncée.
Pas de téléphone, de nuit, de campagne complète ni de mesure FPS dans ce lot.

## Preuve native

En attente de rendu distant Xvfb/Dummy, MP4 sans piste audio et 25 PNG, puis revue humaine
par le modèle du mouvement. Le contrôle headless ne valide ni le spectacle ni les images.
Le résultat ne sera pas présenté comme équivalent à Expedition 33 ni noté 18/20.
