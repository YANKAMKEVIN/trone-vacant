# C6 → C7 — continuité sans réinitialisation

Source `e0e0df08b3fabe16feb74f9121116bf0ca97031f`, 12 348 sources non documentaires figées, aucune dérive. Reprise de la vraie sauvegarde QA de fin C5, puis C6 et C7 enchaînés sans état de debug ni remise à zéro entre les chapitres. Profil isolé, **headless / Dummy : aucun rendu et aucune validation artistique**.

[Exécution](execution.json) : **254,531 s réelles / 7 993,35 s simulées**, code moteur zéro. [Session](session.json) : C6 réussi comme phase précédente, C7 réussi comme phase finale, aucune suite restante, 189 repères, vitesse 1, aucun passage de cinématique. [Journal](controle.log) sans erreur ni avertissement. Sauvegardes de [fin C6](chapitre6_region-save.json) et [fin C7](chapitre7_region-save.json) jointes. Le C6 termine à 3 480,083333 s simulées ; la phase C7 et son raccord occupent les 4 513,266667 s suivantes.

La sauvegarde C6 est identique à `60c24efe` hors `play_time` +0,033333 s : [différence](differences-c6-vs-60c.json). Cela couvre l'état métier complet de cette branche de choix, pas toutes les fins possibles.

Le lanceur avait appelé par erreur `check_session.check`, qui exige `film.log` et refuse explicitement les contrôles headless. Son post-traitement Python a échoué après la sortie propre de Godot : **défaut du conducteur, aucun film ne doit être admis par cet appel**. Les propriétés de progression ci-dessus et le journal ont été revérifiés séparément ; [lanceur corrigé](controle.py.txt), non relancé uniquement pour changer ce post-traitement. Le contrôle ne mesure ni beauté, ni fluidité, ni émotion. Le parcours C7 natif séparé reprend cette vraie fin C6 pour sa revue visuelle.
