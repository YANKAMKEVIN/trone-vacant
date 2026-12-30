# Reprise 18 — le conducteur revient dans la pierre après le tombeau

Le contrôle de campagne 5d6cbaac passe la quête réelle d’Aya mais échoue ensuite : Kamé est déplacé d’environ 2,5 m par la mise en scène, le conducteur tente de rejoindre à nouveau le point où il a déjà appuyé sur EXAMINER. Le seuil générique de saut ne reconnaissait que les déplacements de plus de 12 m. Le héros s’obstine vers l’ancienne position près de la pierre et le banc déclare STUCK ; les drapeaux de la quête sont déjà correctement posés. Il s’agit du **conducteur**, pas d’une preuve de blocage pour le joueur.

Le conducteur mémorise le début d’une prise de contrôle du récit. À son retour, le point d’attente d’une action déjà déclenchée est consommé si le récit l’a réellement déplacé hors du rayon d’arrivée. Une conversation sans déplacement garde sa pause ; une scène avant l’arrivée n’efface aucun point ; un voyage ne consomme pas deux points. Le seuil des autres déplacements reste intact. Aucun trajet, drapeau de victoire, objectif, récompense ou attente de résultat n’a été assoupli.

Validation ciblée : **2 scripts / 19 tests / 74 assertions, 2,128 s**, verts. Premier essai rejeté : indentation incorrecte dans le nouveau test unitaire, fichier ignoré par GUT malgré code de sortie zéro. Ce premier essai ne valide donc que le vieux test d’intégration et n’est pas compté dans les preuves vertes.

Chapitre 12 complet depuis son départ direct, mêmes données / attentes : **25,18 s réelles, code 0, aucune erreur du filtre**. Cette première preuve utilise un candidat non committé, dont les fichiers sont identifiés dans `source-candidat.json`. Reprise sur code figé encore à faire. Le rapport rouge initial reste conservé ; le contrôle de tous les autres parcours continue séparément. Tests headless / Dummy et profils QA ; aucune sauvegarde personnelle, fenêtre ni son.


Contrôle figé confirmé : **e1dba4fb**, 13 549 fichiers / assets inchangés après parcours, chapitre 12 direct **23,58 s réelles**, code 0, aucune erreur du filtre. La quête, les trajets et toutes les attentes d’origine sont conservés. Le rapport initial de campagne garde **23 réussites sur 24**, dont le rouge du vieux conducteur ; cette reprise corrigée n’est pas présentée comme une réécriture rétroactive de ce rapport.
