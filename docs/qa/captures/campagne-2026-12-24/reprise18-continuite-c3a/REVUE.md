# C4 continu — tombeau livré sur c3a837ac

Source `c3a837acf347471a28b9cf55c07f339fad1787f2`, depuis la vraie sauvegarde QA de fin C3 `1cb6938d`, SHA-256 `56f1bc7a942981ebc13aeeb787ce309b4a084c72a6fc85bbbd03d00f8c52a06f`. Profil isolé, fenêtre minimisée dès création, Dummy ; aucun état personnel ou volume système modifié.

- **417,690 s réelles / 2 478,267 s simulées**, **90 repères**, **19 831 images**, **14 038 fichiers figés sans dérive**. [Exécution](execution.json), [session](session.json), [cadence réelle de capture](capture.json).
- État final identique à `954c766e` hors temps joué **+16,916667 s** : [comparaison](comparaison-954.json). Enveloppe valide / état reconstruit, clé et équipe de Sika conservées, niveau 13, Kamé actif aux Savanes : [contrôle](sauvegardes-reconstruites.json).
- La description du départ n’est plus répétée après son geste complet dans cette variante 3D ; elle reste en historique et pour les variantes non vues. Le parcours garde le choix du coffre et rejoint effectivement la région suivante.
- Sept textures GPU historiques signalées à la fermeture : [journal brut](film.log). Elles ne sont pas déclarées corrigées. Le temps réel n’est pas un benchmark.
- **C4 complet 2D natif minimisé** : **36,773 s réelles / 274,8 s simulées**, **40 sauvegardes relues**, aucune erreur de script / matériau, sources sans dérive. [Exécution](2d-execution.json), [journal](2d-moteur.log). Ce contrôle fonctionnel dessine périodiquement ; il ne s’agit pas d’un film 2D continu.

## Revue en contexte

[Extrait silencieux](tombeau-parcours-c3a.mp4), images 9830–10529 de la capture : **87,5 s à 8 images/s**, simulation à 24. Le tissu est bien visible [pendant sa description](c4-09980.jpg) ; [arrivée d’Aya](c4-10100.jpg), [dernière réplique](c4-10250.jpg), [départ](c4-10320.jpg) puis [entrée dans la chambre](c4-10450.jpg) enchaînent dans le vrai parcours. Le film construit de référence reste distinct de cet extrait. Revue échantillonnée toutes les dix secondes de 0 à 80 s, complétée par les images natives critiques. Un bandeau d’objectif précédent reste brièvement au-dessus de la Vision : défaut UI existant à reprendre. La cadence réduite ne permet pas de noter la fluidité humaine d’un mouvement rapide.

La perception de la terre / Vision reste trop littérale : des pavés et une pierre générique. Le prochain dialogue sur [le contenu du coffre](c4-10560.jpg) filme encore principalement Sika ; l’objet raconté devrait être montré. Cette lacune existante est notée, pas présentée comme corrigée par le lot du tombeau. Tissage, doigts et expressions restent à affiner ; aucun 18/20 automatique et aucun jugement sonore ou mobile.

## Conducteur exclu

Une première exécution écrivait dans le dossier temporaire historique `codex-reprise18-34be-films`, avec un ancien identifiant dans les métadonnées. Elle a été volontairement interrompue, code −15, avant tout bilan de réussite : [rapport](conducteur-interrompu.json). Les images temporaires de ce dossier historique sont désormais mixtes et ne doivent plus être utilisées comme preuve d’une source unique. Les preuves historiques déjà copiées dans Git restent distinctes. La relance dans un dossier neuf vérifie explicitement son chemin avant démarrage ; [conducteur](recorder.gd.txt), [lanceur](run-continuity.py.txt). Les sources du jeu n’ont pas dérivé dans l’exécution exclue non plus. Défaut du conducteur, pas panne du jeu.
