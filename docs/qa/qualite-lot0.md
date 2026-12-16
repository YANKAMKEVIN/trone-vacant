# Qualité 16/20 — lot 0 : référence et inventaire

État du 16 décembre 2026. Lot lancé à la demande de Kevin, sur la branche Codex, sans fusion.
Canon conservé : douze ans au prologue, dix-neuf après l'ellipse. Aucun test sur téléphone.

## Preuves de progression

Quatre parcours exécutés localement en headless et audio Dummy, code jeu `43eac81c`
(main `d88bddcc` intégré). Les bots vérifient leurs drapeaux et relisent la sauvegarde.

| Version | Parcours | Résultat | Durée réelle du contrôle |
|---|---|---|---:|
| 2D | prologue | réussi | 7,84 s |
| 2D | chapitre 1 | réussi | 11,53 s |
| 3D | prologue | réussi | 8,48 s |
| 3D | chapitre 1 | réussi | 16,11 s |

Ces temps sont ceux d'une exécution accélérée, pas la durée d'une partie humaine. Aucun
échec de script. Rapports : `build/audit_reference/controle/<version>/<parcours>/audit.json`.
Chaque rapport indique explicitement : aucune image, aucune revue visuelle, aucun essai
humain et aucun son écouté. Une réussite de bot ne donne pas une note artistique.

## Revue native à produire

`tools/qa/reference_audit.py` : mode `--controle` local exclusivement headless ; mode natif
refusé sans Xvfb. Captures à chaque lieu, dialogue et phase de combat, journal, manifeste
avec version, progression et erreurs. La limite d'images ou un code de sortie zéro ne
remplacent pas le marqueur de réussite du bot. Les anciennes images sont retirées avant
un nouvel essai. À l'expiration du délai, seul le groupe du processus de cet audit est fermé.
Six tests Python sans vrai moteur couvrent ces garde-fous.

Le déclenchement CI `audit_qualite=true` lance uniquement les quatre références natives,
deux à la fois, sans audio. Les PR et la CI ordinaire gardent leurs contrôles habituels.
La capture 3D peut arrêter le bot sur chaque réplique pour la relire, comme le banc 2D.

## Inventaire de départ et priorités

| ID | Version | Constat | Preuve / état | Priorité et responsable |
|---|---|---|---|---|
| Q0-01 | les deux | Progression prologue et ch1 | quatre contrôles réussis ; visuel à relire | pas de correctif préventif |
| Q0-02 | les deux | Souvenirs du gué à huit ans | corrigés en 12 ans FR/EN, `854b7676`, 15 tests / 249 assertions | résolu |
| Q0-03 | les deux | Menu massif, icône de lame pour la lance | repris dans cette branche ; 65 tests / 828 assertions, rendu natif relu | résolu dans le lot UI |
| Q0-04 | 2D | Rapport QA disant les ch12–14 absents | ajout documenté dans l'état du projet, routes et cartes présentes | corriger le statut périmé, Codex |
| Q0-05 | 2D | Figures masquées sans peinture | `figures.json` : Ebongué, Ngono, Issa, fille de la sage-femme | production artistique ; masquage ≠ réalisation |
| Q0-06 | 3D | Lieux neutres, cadrages et nuits signalés | rapport `qa-3d.md`, correctifs récents sur dix intérieurs | requalifier par captures ; ne pas compter comme tous corrigés |
| Q0-07 | les deux | Variété insuffisante des gestes | profils partagés ; trois clips Blender livrés sur une branche distincte | intégration pilote Kamé enfant, Codex |
| Q0-08 | les deux | Reconnaissance d'Alma, rôle du testament et retours des choix | scènes charnières lues, campagne non relue entièrement | propositions narratives, Kevin/Codex |

## Règles de qualification

- Un défaut corrigé doit être identifié par sa preuve et ne reste pas « à corriger » dans
  le résumé courant ; les anciens rapports gardent leur historique daté.
- Une absence d'asset et un problème de placement de l'asset sont deux tâches différentes.
- Un point signalé dans une ancienne capture reste « à revérifier » jusqu'à sa nouvelle revue.
- La note de qualité reste non attribuée avant essai humain. La couverture automatisée,
  les données conformes et un rendu réussi sont des preuves complémentaires.

## Suite du lot

Relire les quatre parcours natifs ; noter scène, capture, gravité et correction proposée.
Prioriser commandes ou attaquants cachés, texte essentiel coupé, silhouettes provisoires et
raccords de scène. Échantillonner ensuite gué, Fourneau et palais. Préparer en parallèle les
propositions de séparation, reconnaissance et dénouement sans changer silencieusement le canon.
