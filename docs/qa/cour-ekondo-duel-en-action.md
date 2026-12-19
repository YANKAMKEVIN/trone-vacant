# Cour d’Ekondo — duel en mouvement

Branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Périmètre et méthode

Duel isolé Kamé enfant–garde dans la vraie cour, jusqu’à la victoire : attente en garde,
estoc, riposte, second estoc fatal et retours complets. Vrais corps, règles, dégâts, chute,
caméra et HUD ; banc de présentation, pas un parcours de campagne ni une saisie humaine
des timings actifs. Rendu distant Xvfb/Dummy ; tests locaux headless/Dummy. Aucun écran local,
son ou téléphone. Les PNG de cour immobile précédents ne suffisent pas à cette revue.

Référence de qualité maintenue par Kevin : **Expedition 33**. La revue juge l’élan rapide,
l’anticipation lisible, le poids du contact et la récupération crédible ; gagner des secondes
ne suffit pas si le corps semble glisser ou flotter. Cela ne prétend pas atteindre sa qualité
d’animation ni copier ses personnages ou son univers.

Référence avant : code `240daa7c`, run `50194468271` (relance indépendante).
Le run `50192709367` a été annulé involontairement par la concurrence GitHub lors du lancement
de l’après ; son artifact ne contient que 16 PNG et aucun film, il est écarté comme preuve complète.
Le vieux banc ne forçait pas le niveau
haut ; sa qualité n’était pas explicitée. Corrigé pour le rendu final, et contrôlé dans
le manifeste. Les durées et les mouvements sont comparables ; ne pas présenter les deux
films comme un comparatif photométrique à réglages identiques.

## Trois défauts ciblés [D]

1. Approche trop lente : environ 4,13 s jusqu’au contact de Frapper. Bond rasant, avec poussée
   et réception avant l’horloge offensive, bras et prise de Claude conservés.
2. Retrait trop long : l’action entière prenait environ 8,67 s. Recul bref après attente
   complète de la récupération de l’estoc, sans accélérer le clip original ni avancer le
   tour suivant avant le retour à sa place et la libération des appuis.
3. Le garde attendait avec son repos d’exploration et y retournait après son coup. Base
   locale au corps du duel, garde de lance à deux mains et pointe vers Kamé, respiration conservée.
   Groupes et exploration gardent leurs poses. La chute ne remet pas le garde debout.

Réglages dans `data/battle/presentation.json`, `duel_lance` : vitesse de déplacement,
durée bornée, élévation de 14 cm à taille adulte, flexion de 4,5 cm et phases d’appui.
Le bond est une correction procédurale de déplacement et de jambes ; aucun nouveau clip
Blender ou Mixamo n’est annoncé. Les autres techniques, les cibles basses, les corps
immobiles, les adultes et la 2D conservent leurs replis.

Premier contrôle headless : même corps, trois résolutions réelles, dégâts 79 /58 /82,
retours exacts et victoire. 22,04 s pour le banc contre 36,28 s avant ; Frapper touche en
1,37 s et se termine en 3,13 s, sans accélération de son animation source. Ce contrôle
ne vaut pas validation visuelle.

## Contrôles

**86 tests GUT /21 778 assertions et 14 tests Python réussis**, sélection finale complète
réexécutée : appuis, prise des trois gestes originaux pendant le bond, récupération entière,
réactions, cadrages, visibilité, personnages, cour, budgets aux trois niveaux, timing actif,
partitions et cadre 2D. Contrôle du banc à 30 Hz : 669 images échantillonnées, aucun masque
par les accessoires contrôlés, réactions de buste puis chute, même corps et dérive finale nulle.
Le niveau haut est explicite et le contrat du banc refuse un échantillonnage incomplet.
Taille du code, données, traductions et budget d’assets conformes : aucun nouvel asset.
Avertissements ObjectDB/ressources à la fermeture de certains tests toujours présents.

## Revue native et limites

Premier film corrigé : run `50194168126`, source `0d2f178c`, techniquement réussi, 30 PNG et
22,37 s sans piste audio. Rythme et bonds améliorés, mais attente du garde écartée à la revue :
lance trop verticale et buste rejeté en arrière. Remplacée par le profil de garde à deux mains,
avec régression de la direction de la pointe et proximité des mains au manche.
Le banc pouvait aussi étiqueter l’appui du contact comme premier retrait du garde : il attend
maintenant le vrai tween de retour ; régression dans `test_capture_court.gd`.
Preuve écartée conservée dans `duel_essai_1/` avec sa provenance.
Cas d’enchaînement corrigé : le choix du bond relit le geste de la technique courante,
pas celui de l’action précédente. Après un changement de posture, Frapper gardait sinon
le chemin de marche ; régression sur la vraie approche en ×1 et ×2.

Film final réussi : [run 50197002975](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/50197002975),
source `0b120ee0`, artifact `17183715465`, **22,37 s /1280×720 /30 Hz imposés /aucune piste audio**.
Référence : run `50194468271`, source `240daa7c`, **36,60 s**. Les 30 PNG de chaque version
sont relus sur trois planches et vues brutes ; film final échantillonné sur toute sa durée,
puis à 6 images/s sur l’approche (8,2–9,35 s) et le contact/retrait du garde (13,7–14,9 s).
Le contrat de preuve réussit aussi sur l’archive téléchargée, empreinte SHA-256 vérifiée.

| Phase, vitesse ×1 | Avant | Après |
|---|---:|---:|
| Frapper, début → contact | 4,13 s | 1,37 s |
| Frapper, cycle complet | 8,67 s | 3,13 s |
| Riposte, début → contact | 2,70 s | 1,40 s |
| Riposte, cycle complet | 5,47 s | 2,30 s |

**Gain de rythme accepté pour cette passe.** Bond bref, réception avant l’estoc et recul
lisibles ; garde pointée retrouvée après la riposte. Corps, armes, réactions et chute restent
visibles dans les phases contrôlées. Le garde ne retourne plus à son repos de conversation.
Même corps, trois résolutions réelles, dégâts 79 /58 /82, dérive finale nulle et victoire.

[Film final brut](../../art/environnements/cour_ekondo/duel_apres/duel.mp4),
[planches](../../art/environnements/cour_ekondo/duel_apres/planche-1.jpg),
[provenance et JUnit](../../art/environnements/cour_ekondo/duel_apres/provenance.json),
[mesures comparées](../../art/environnements/cour_ekondo/duel_apres/comparaison.json).
Avant conservé dans `duel_avant/`, premier après écarté dans `duel_essai_1/`.

Les appuis restent procéduraux et le clip du garde, les prises et certains raccords méritent
encore un travail artistique. Bref raccord initial de pose/UI conservé dans le film brut.
Cette passe n’atteint pas à elle seule la qualité d’Expedition 33 ; aucun nouveau pouvoir
n’est implémenté ici. Pas de mesure FPS, de nuit, de téléphone ni de parcours de campagne
annoncé validé. La CI complète reste distincte des contrôles ciblés ; PR en brouillon, sans fusion.
