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

Godot headless, audio Dummy : **101 tests GUT /21 970 assertions réussis** (19 scripts), sélection finale après corrections.
Sept tests du pilote couvrent sélection, enfant/adulte ×1/×2, résolution/contact uniques,
coût, exactitude du retour, fin du clip, nettoyage, annulation, durée/longueur de la trace, mouvements réduits,
absence de lumière supplémentaire au bas, acteur tombé et conservation des critiques.
Deux régressions d’espacement des textes et six contrôles de lisibilité du HUD complètent la sélection.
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
Second rendu **réussi et relu**, source `3b4b60f8`, run `50204109789`, artifact `17184994311`,
SHA-256 `aea3d641b6076cc3aa16e1a9d7e93982a30db6ea46681b581c2e3a0968454c27` vérifié.
Film brut **21,77 s**, 25 PNG, vrai modèle enfant/adulte, caméra et HUD du jeu.
Revue des 25 PNG sur planche et vues brutes, aperçu sur toute la durée du film, puis
fenêtres enfant 7,25–10,75 s, adulte 14,5–17,7 s et adulte ×2 19,1–21,1 s à 4 images/s.
Trace figée disparue, dégâts séparés de « Faiblesse », corps et appuis lisibles ; charge
concentrée sur le fer, bond rasant, décharge brève raccordée au buste/sol, recul puis extinction
et retour exact. **Pilote accepté sur ces quatre phases**, sans équivalence artistique AAA.
Les clips sont réutilisés : source adulte procédurale, détails des prises et raccords encore
perfectibles. Bref raccord initial de pose/UI conservé dans le film brut. Les deux rendus
ne servent pas à comparer la photométrie du décor.

[Film muet](../../art/animation/percee_foudre/native_v2/signature.mp4),
[planche des quatre cas](../../art/animation/percee_foudre/native_v2/planche.jpg),
[provenance et limites](../../art/animation/percee_foudre/native_v2/provenance.json),
[JUnit final](../../art/animation/percee_foudre/native_v2/junit.xml).

**Arrêt à la demande de Kevin après ce pilote.** Autres familles non commencées.
Le résultat ne sera pas présenté comme équivalent à Expedition 33 ni noté 18/20.
