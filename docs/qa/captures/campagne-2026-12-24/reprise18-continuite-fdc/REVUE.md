# C5 depuis la vraie fin C4 — progression réussie, film refusé

Source `fdc42833483fbf04002ff234bf7936dd7b3e70bd`, depuis la vraie sauvegarde QA de fin C4 `c3a837ac`, SHA-256 `7580cbe0f0499f3bdd2a6757db9b63ef107352ec60f1a35bde3f1cdcfb7444e8`. Profil isolé, Dummy, fenêtre minimisée dès création. Aucun état de départ debug substitué à la partie continue.

## Résultat fonctionnel

**841,093 s réelles / 3 767,700 s simulées**, **74 repères**, **30 146 images**, 14 038 fichiers figés sans dérive. [Exécution](execution.json), [session](session.json), [cadence](capture.json).

La progression atteint `chapitre5.fini`, voie justice, province des Hautes Savanes et Vent débloqués, Nafi dans l’équipe. L’enveloppe est valide, l’état reconstruit, la moitié de clé et l’équipe de Sika niveau 13 conservées : [contrôle](sauvegarde-reconstruite.json). La fin reste aux Savanes, au foyer : la transition C6 prévue par le conducteur passe ensuite par l’action réelle `dormir`, sans réinitialiser la partie.

## Admission du film : refusée

Le [journal](film.log) contient **un `ERROR: timeout waiting for fence`** du pilote Metal dans le rendu forcé du recorder, puis sept textures GPU à la fermeture. Le bot a poursuivi et atteint son but, mais cela ne valide pas le rendu global : [admission explicite](admission-film.json). La première sortie du vérificateur, qui ignorait cette classe d’erreur, est invalidée ; le garde-fou corrigé `3e8c8d0c` refuse ce vrai journal et continue d’accepter le C4 sans erreur moteur.

L’incident est survenu alors qu’un autre prototype natif démarrait ; ce dernier avait aussi une erreur de script de conducteur et a été arrêté par son PID exact. Aucun lien causal avec le timeout Metal n’est établi. Les captures suivantes sont séquentielles, aucune application du joueur n’a été fermée. Ne pas transformer cet incident de capture en défaut de scénario ni en score artistique.

## Revue ciblée conservée

Les images restent utiles pour examiner les défauts visibles hors de l’incident. [Extérieur nocturne](c5-20400.jpg) et [intérieur du Grenier](c5-24700.jpg) : contraste des ennemis / visages à affiner ; l’UI du bot ne démontre pas l’ergonomie du menu de combat. [Toit](c5-28700.jpg) : identité lumineuse plus nette, sol très géométrique.

[Extrait silencieux de fin](serment-fin-fdc42833.mp4), images 29500–30145 : **80,75 s à 8 images/s**, simulation à 24. Revue échantillonnée toutes les dix secondes de 0 à 80 s ; elle ne remplace ni une admission du film complet, ni un essai humain de fluidité. Les visages / le serment nocturne restent petits et Koffi garde un sourire trop présent sur cette source. La caméra montre correctement les interlocuteurs et le village rallumé, mais l’émotion demeure surtout portée par les répliques.

Les preuves des dialogues d’arrivée corrigés restent distinctes, sur les versions `fdc42833` et `1b6f914a` : [lot ciblé](../reprise18-c5-retenue/REVUE.md). Aucun 18/20 automatique et aucun son écouté.
