# C7 — premiers raccords corrigés après revue du film

Le [témoin continu e0e](../reprise18-continuite-e0e-ch7/REVUE.md) montre Kamé sur le foyer, la demande de l'apprenti filmée sur lui faute d'acteur présent, puis Kalla derrière un wagon.

- L'arrivée régionale du soir `[6,4.6]` de Sombe est redirigée vers `[12,10]` au lieu de `[10,9]`. Le test vérifie les vrais colliders du lieu : l'ancien point touche le foyer, le nouveau est libre pour un rayon de 28 cm. Le lieu historique / 2D et les autres arrivées restent identiques.
- Le même apprenti / corps `mineur` vu à l'arrivée a un acteur `apprenti_soir` à la forge d'Abena pendant `ch7.etape=soir`. Son absence ne force plus la caméra à choisir un autre corps. Le générateur régional conserve cet ajout.
- Les premières répliques d'Abena, de l'apprenti et de Kalla imposent un rapproché avec Kamé dans `collines_region` seulement. Textes, événements, récompenses et choix restent inchangés. Aucun geste de lame déroulée ni de main cachée n'est revendiqué par ce lot.

[Première reproduction](avant-deux-cas.log) : les deux cas échouent sur les données antérieures (collision du foyer, large sur le foyer, apprenti absent). Le banc a ensuite été affiné pour s'arrêter sur la vraie réplique courante de l'apprenti. [Suite finale](suite-17.log) : **17 tests / 253 assertions**, quatre scripts, 3,2 s, sans erreur ni fuite à la fermeture. Elle inclut arrivée / locuteurs, redirections / anciennes reprises, mémoire du gibet et boutons réels des quêtes de la crête.

Le test de cueillette existant détruisait le lieu sans laisser finir les libérations différées ; attendre quatre frames physiques conserve ses assertions et nettoie la suite (quatre objets / une ressource auparavant). Correctif de banc séparé, aucun changement de runtime. Deux captures natives et raccord continu sur commit à vérifier avant de conclure à l'amélioration visible. Aucun 18/20.
