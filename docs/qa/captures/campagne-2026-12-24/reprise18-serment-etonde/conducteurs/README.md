# Conducteurs de contrôle du serment

Ces scripts de travail sont conservés pour attribuer les images à leur source ; leurs chemins `/private/tmp/…` et leur projet QA doivent être adaptés pour les rejouer. Ils utilisent uniquement les sauvegardes QA du dossier de campagne, jamais le profil personnel. Compiler et lancer Godot avec `isolated_profile` et Dummy ; pour les natifs, créer l’override de minimisation avant le processus.

- `test-etonde-572d.py` : premier lot, 19 scripts ; fonctionnellement vert, continu visuellement refusé.
- `test-etonde-f58b.py` : 22 scripts / 122 tests par profil, avant le dernier affinage optique.
- `test-etonde-l.py` : deux branches / sept arrivées, 8 tests / 2 177 assertions par profil. Sources f58b avec deux fichiers modifiés, strictement identiques à 19274e21 après intégration ; certificat à la racine du dossier.
- `portrait_guard.gd` : contre-exemple sur f58b, nom unique après correction du doublon d’héritage du premier conducteur. `portrait_grid.gd` est une mesure de calibration sans assertion, jamais comptée comme test vert.
- `etonde_target/impl.gd` : cibles finales du prototype L ; l’option `entree-reelle` reprend le premier état observé du vrai serment f58b, les autres cibles reconstruisent explicitement une phase. Arrêt après une parole, pas à la fin de la scène.
- `c9_etonde_572d/`, `c9_etonde_final/`, `c9_etonde_portrait_final/` : continuités 572d, f58b et 19274e21. Le dernier conserve aussi les positions et le voile de course pendant le serment.
- `fleuve_572d_2d_drain/`, `fleuve_f58b_2d_drain/` : parcours 2D et fermeture prolongée du banc ; pas une correction de fuite du jeu.
- `save_check.gd` et son lanceur : reconstruction de la vraie sauvegarde finale. Les premiers refus sont conservés ; la comparaison finale se fait dans le format JSON puis vérifie la stabilité d’un second aller-retour.

Pour refaire un contre-exemple historique, figer le commit indiqué et son seul overlay d’instrumentation déclaré. Faire hériter un ancien probe du test actuel changerait la preuve. Les fixtures de tissu et leur régénération sont documentées séparément dans l’atelier d’animation.
