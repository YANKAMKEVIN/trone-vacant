# Owona — garder le même homme au combat

Le C6 continu `60c24efe` montre Owona sous le corps rouge / noir du capitaine d'Essomba. [Combat avant](combat-ancien-capitaine.jpg). Son modèle de récit `owona` et sa peinture 2D étaient pourtant livrés. Ses trois profils `owona`, `owona_lacs` et `owona_brume` utilisent désormais cette identité. Les données JSON comparées ne diffèrent que sur ces trois champs `figure` : aucune statistique, technique, résistance, cycle ou récompense ne change.

Même régression exécutée sur les vrais corps créés par `BattleFigure.make` et `BattleStage2D._make_figure` : [avant](avant.log), **5 tests sur 6 / 26 assertions sur 35** ; [après](apres.log), **6 tests / 35 assertions**, 1,309 s, journal propre. Les trois variantes chargent le même modèle réel que le récit, et montrent leur peinture livrée. Headless / Dummy, profil isolé.

Capture native du raccord dialogue / combat à compléter après le film C7 en cours. Les contacts du sauvetage et les limites d'animation d'Owona restent ouverts ; ce correctif d'identité ne prétend pas les résoudre. Aucune note 18/20.
