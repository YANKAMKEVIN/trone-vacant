# Aveu d’Étondè : interposition et couteau

Source : `a6474d47921beeb3de06b75ab3de8e0bffd18b50`. Les prises `aveu_couteau`, `aveu_interposition`, `aveu_renoncement` précèdent leurs répliques, sans changement de texte, de choix ou de conséquence.

La main garde une prise propre à cette scène sur le couteau existant, à son échelle réelle. `repere_os` exprime le décalage en mètres dans l’os ; aucune modification de la prise générale du combat. `_doigts_repos_Right` remet les doigts au repos réel du rig avant `_prise_Right`, pour éviter que la marche ajoute une autre courbure. La torsion supplémentaire du poignet a été supprimée. Le même objet rejoint ensuite l’os du bassin. Sa conversion de repère utilise une base orthonormalisée avant extraction des angles, afin de ne pas confondre échelle du squelette et rotation.

`degage_temoins` permet une liste de reculs sobres avec le mécanisme existant ; `degage_temoin` conserve son comportement. Les personnages sont ceux de la partie, sans nouvel acteur. Employer l’identité de suiveur déjà présente (`tidiane_guerrier`) évite de diriger le même corps à la fois sous cet identifiant et sous son alias narratif `tidiane`. Le contrôle vérifie l’unicité des corps dirigés.

`didascalie_montree` retire la didascalie déjà jouée avant la parole. La 2D, le passage rapide et les mouvements réduits conservent les descriptions lorsque le geste n’a pas été entièrement montré. Les répliques canoniques restent inchangées, donc leurs ancres de sauvegarde et leurs traductions aussi. Les règles `reprises_phases` reconstruisent le tableau adapté lorsqu’une ancienne réplique précède l’ajout des prises ; les tests vérifient aussi les index sans ancre de la version publiée 143ef044.

## Méthode réutilisable

Une pose statique correcte ne garantit pas le contact pendant la marche, la transition et le retour au repos. Vérifier les instants intermédiaires, puis comparer la vraie peau et le vrai accessoire après le rendu effectif. Un `SkeletonModifier3D` de mesure doit rester après la pose dirigée : si une prise remplace cette pose, renouveler les sondes ou vérifier leur nouvel ordre. Les matrices osseuses relues hors des modificateurs peuvent correspondre à la pose de base restaurée par Godot ; elles ne suffisent pas à calibrer une main réellement jouée.

Les mesures de contact ne remplacent ni la lecture du geste sans texte ni la revue avec le vrai panneau. Le film cible, le parcours continu et les défauts du banc restent distingués dans la [revue du lot](../qa/captures/campagne-2026-12-24/reprise18-aveu-ekwalla/REVUE.md). L’arrivée d’Étondè en pirogue, les détails des mains / du fourreau et les funérailles restent distincts de cette confrontation.
