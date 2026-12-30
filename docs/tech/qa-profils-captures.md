# QA locale — profils, compilation et admission des films

Tout démarrage Godot du banc, y compris une compilation de script, doit utiliser `campaign_audit.isolated_profile(root)` **avant** de créer le processus. Un script `SceneTree` démarre les autoloads : `Saves._ready` ouvre l’emplacement par défaut même si aucune scène de jeu n’est instanciée. Ne pas confondre « compiler sans jouer » avec « ne pas ouvrir de profil ».

Pour compiler un probe avec les autoloads sans exécuter son constructeur ni sa scène :

```sh
python3 tools/qa/compile_probe.py --root /chemin/vers/copie-qa res://build/probe_impl.gd
```

Le lanceur crée une entrée temporaire, ouvre le profil QA avant Godot, impose `--headless` et `--audio-driver Dummy`, charge le script puis vérifie `can_instantiate`. Il refuse erreur de script / moteur même avec code de sortie 0, nettoie ses fichiers et n’écrase jamais un `override.cfg` préexistant. Une vérification `--check-only` directe n’est pas un remplacement fiable pour les probes qui dépendent des autoloads.

Les captures natives restent minimisées dès création, muettes, avec profils dédiés. Après un timeout du pilote Metal, exécuter les captures natives une à la fois ; ne pas supposer que la concurrence explique l’erreur sans preuve. Ne jamais fermer une application du joueur ni changer le volume système. Une fenêtre vide à la suite d’une erreur de probe doit être arrêtée par son PID et son chemin exacts, pas par le nom générique de Godot.

`check_session.py` refuse maintenant toutes les erreurs moteur / QA de la liste partagée `reference_audit.ERRORS`, notamment `ERROR: timeout waiting for fence`. Le succès du bot peut démontrer la progression, mais ne valide pas un film dont le rendu a échoué. Les avertissements de textures à la fermeture restent documentés ; leur simple présence n’annule pas une progression fonctionnelle et ne doit pas être déclarée résolue par un test vert.

## Incident de cette reprise

Un contrôle de compilation du prototype facial a été lancé sans l’override QA. Les autoloads ont pu lire l’emplacement personnel par défaut ; le contrôle n’a lancé aucune scène, installé aucun callback `Saves.capture` ni demandé d’écriture. L’absence de chemin d’écriture est établie par le code exécuté, pas par une comparaison du fichier personnel, qui n’a pas été relu pour cet audit. Ce contrôle est exclu des validations livrées. Le défaut a été signalé à Kevin ; le lanceur isolé ci-dessus remplace ce démarrage direct.

Le parcours C5 sur `fdc42833` a atteint sa fin malgré un timeout Metal. Son admission comme film propre est refusée ; le résultat fonctionnel et la sauvegarde reconstruite sont documentés séparément. La première sortie de `check_session` antérieure à ce garde-fou ne doit pas être utilisée comme validation du rendu.
