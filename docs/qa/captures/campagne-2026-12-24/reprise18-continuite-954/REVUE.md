# C4 continu — soin de la sœur sur 954c766e

Source `954c766ede0424e74bae8ddaa6e6eeab2286a2f2`, depuis la vraie sauvegarde QA de fin C3 `1cb6938d`. Profil isolé, Dummy, fenêtre minimisée dès création. Aucun état personnel utilisé.

- **364,533 s réelles**, **2 461,350 s simulées**, **91 repères**, **19 696 images**. Sources : 14 032 fichiers figés, aucune dérive. [Exécution](execution.json), [session](session.json), [cadence](capture.json).
- État final identique à `a21f0423` hors temps de jeu **+9,535 s** : [comparaison](comparaison-a21.json). Enveloppe valide, état reconstruit, clé et équipe de Sika conservées, niveau 13, Kamé actif aux Savanes : [contrôle](sauvegardes-reconstruites.json).
- Une réplique descriptive de moins dans le conducteur : le soin visible la remplace ; elle reste dans l’historique / les variantes non vues. La sœur est ici soignée avant la mère, contrairement au banc construit qui la soigne en dernier.
- Sept textures GPU historiques signalées à la fermeture, conservées au [journal](film.log). La durée réelle ne constitue pas un benchmark.
- C4 complet **2D natif minimisé** : 50,228 s réelles / 274,8 s simulées, **40 sauvegardes relues**, aucune erreur de matériau ou de script ; sources sans dérive. [Exécution](2d-execution.json), [journal](2d-moteur.log).

## Revue ciblée du vrai parcours

[Première réplique](c4-02340.jpg) : frère, patiente et Sika visibles au-dessus du panneau. [Contact](c4-02410.jpg) : les mains restent sur la tête, Ndèye en retrait, tasse visible. [Récupération](c4-02450.jpg) puis [retour au déplacement](c4-02480.jpg) cohérents ; les cheveux cachent encore une partie du geste et la lumière du jour demeure forte. Pas de nouvelle vérification humaine de fluidité ni de son : le film capture 8 images/s avec simulation fixée à 24.

Le [tissu décrit](c4-09980.jpg) n’existe toujours pas dans le plan, et le [départ d’Aya décrit](c4-10200.jpg) reste un gros plan de Sika. Défauts confirmés sur cette source, prochain lot. Ne pas modifier les prises `tombeau_grave` / `tombeau_eau` : elles appartiennent au chapitre 12, pas à cette découverte du chapitre 4.

La relance native nord verbeuse du même soin (667 images, mêmes résultats et positions) ne reproduit aucune fuite d’objet / ressource. [Journal](nord-relance-verbeuse.log). Les avertissements des premières captures étroite / nord sont donc intermittents et restent non attribués, pas corrigés par cette relance.

Aucune note de 18/20 n’est déduite de ce parcours ou de ses tests.
