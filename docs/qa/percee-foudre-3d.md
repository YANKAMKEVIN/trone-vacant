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

Premier rendu distant réussi, source `26616072`, run `50201195747`, artifact `17185951297`,
empreinte vérifiée : 21,77 s, 1280×720, 30 Hz imposés, aucune piste audio, 25 PNG.
**Essai écarté** après revue : la trace persistait en triangle lors d’une pause de l’adulte
(15,17–15,55 s), et les textes Faiblesse/dégâts étaient rabattus sur la même ligne.
Film et planche conservés dans `art/animation/percee_foudre/essai_1/`.
La trace a désormais une durée de vie de 0,10 s, une longueur bornée et une rupture lors
d’un saut de pose. Les textes évitent leurs rectangles voisins après le bornage haut.
Régressions ajoutées ; 15 tests /192 assertions de la sélection corrigée réussis.
Second rendu attendu avant acceptation. Le contrôle headless seul ne valide pas les images.
Le résultat ne sera pas présenté comme équivalent à Expedition 33 ni noté 18/20.
