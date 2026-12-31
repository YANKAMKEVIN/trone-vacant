# C7 — premiers raccords corrigés après revue du film

Le [témoin continu e0e](../reprise18-continuite-e0e-ch7/REVUE.md) montre Kamé sur le foyer, la demande de l'apprenti filmée sur lui faute d'acteur présent, puis Kalla derrière un wagon.

- L'arrivée régionale du soir `[6,4.6]` de Sombe est redirigée vers `[12,10]` au lieu de `[10,9]`. Le test vérifie les vrais colliders du lieu : l'ancien point touche le foyer, le nouveau est libre pour un rayon de 28 cm. Le lieu historique / 2D et les autres arrivées restent identiques.
- Le même apprenti / corps `mineur` vu à l'arrivée a un acteur `apprenti_soir` à la forge d'Abena pendant `ch7.etape=soir`. Son absence ne force plus la caméra à choisir un autre corps. Le générateur régional conserve cet ajout.
- Les premières répliques d'Abena, de l'apprenti et de Kalla imposent un rapproché avec Kamé dans `collines_region` seulement. Textes, événements, récompenses et choix restent inchangés. Aucun geste de lame déroulée ni de main cachée n'est revendiqué par ce lot.

[Première reproduction](avant-deux-cas.log) : les deux cas échouent sur les données antérieures (collision du foyer, large sur le foyer, apprenti absent). Le banc a ensuite été affiné pour s'arrêter sur la vraie réplique courante de l'apprenti. [Suite finale](suite-17.log) : **17 tests / 253 assertions**, quatre scripts, 3,2 s, sans erreur ni fuite à la fermeture. Elle inclut arrivée / locuteurs, redirections / anciennes reprises, mémoire du gibet et boutons réels des quêtes de la crête.

Le test de cueillette existant détruisait le lieu sans laisser finir les libérations différées ; attendre quatre frames physiques conserve ses assertions et nettoie la suite (quatre objets / une ressource auparavant). Correctif de banc séparé, aucun changement de runtime. Deux captures natives et raccord continu sur commit à vérifier avant de conclure à l'amélioration visible. Aucun 18/20.

## Revue native sur `2342311f`

Deux bancs natifs **1 690 images chacun**, 1170 × 540 et 960 × 540, 24 images enregistrées par seconde, fenêtre minimisée dès création, profils isolés / Dummy. Code zéro, journaux propres, **12 349 sources non documentaires** sans dérive avant / après ; 24,834 et 26,703 s réelles. [Résultat 1170](resultat-1170.json) / [960](resultat-960.json) : les deux scènes canoniques se terminent, leurs drapeaux sont posés et le contrôle revient. La physique du héros est active : `[12,6.000312,10]` chez Abena, puis `[59,5.600312,3]` chez Kalla, sur le terrain.

[Film muet, 70,417 s](abena-kalla-234.mp4), revu à 0 / 10 / 20 / 30 / 40 / 50 / 60 s ; images natives étroites d'Abena et de l'apprenti relues directement. Le premier rapproché d'Abena et celui de Kalla sont lisibles ; l'apprenti a enfin son propre visage à la réplique de sa main blessée. La tenue, la coiffure et les corps restent ceux déjà livrés. [Abena](abena-960.jpg), [apprenti](apprenti-960.jpg), [Kalla](kalla-1170.jpg).

**Portée :** départ construit en `ch7.etape=soir`, scène entière d'Abena, application manuelle de sa destination régionale puis scène entière de Kalla. Le voyage / fondu de `Boot` n'est pas joué ; les titres régionaux réapparaissent dans ce banc et ne prouvent pas leur duplication dans la campagne. Ce film ne remplace pas le parcours continu. L'ouverture contient le glissement de la caméra avant sa stabilisation. La grille de revue ne prouve pas l'absence de défaut sur chaque image ou la fluidité humaine.

**Critique restante :** l'apprenti conserve un visage trop souriant pour sa blessure ; sa main n'est pas cachée, la lame / le chiffon de Seydou sont encore décrits sans objet joué. Les regards et la composition des arrière-plans restent à travailler. Le décor est plus cohérent en couleur mais les matières et silhouettes restent simples. Ce lot corrige des raccords précis, il ne termine pas le chapitre à 18/20.

**Essais exclus :** le premier conducteur réclamait à tort un voyage à la fin de Kalla ; la version suivante gelait la physique du héros et renvoyait `controle_rendu=false` malgré un code zéro. Les deux sont refusées. La version V3 laisse fonctionner le joueur et exige explicitement le contrôle et les deux fins. Une relance continue prématurée a aussi été arrêtée pour éviter deux rendus natifs simultanés ; elle n'est pas une validation. La relance continue sur source corrigée est distincte et en cours.
