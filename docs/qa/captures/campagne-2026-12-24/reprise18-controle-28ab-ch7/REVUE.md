# C7 — contrôle sur les dernières sources et vrai point de reprise de forge

Source `28ab55e4` (runtime `3bce94b5`, puis documentation), **12 349 sources non documentaires** figées sans dérive. Vraie reprise de fin C6 QA sur e0e ; **headless / Dummy**, aucun rendu.

**117,084 s réelles**, code zéro, session terminée, journal propre. [Exécution](execution.json), [session](session.json), [journal](controle.log), [fin C7](chapitre7_region-save.json), [comparaison au témoin 234](differences-vs-234.json). Ce contrôle ne valide pas la beauté ou toutes les branches de choix. Les [natifs construits](../reprise18-apprenti-continuite/REVUE.md) donnent leur propre source et leurs limites.

Un observateur QA conserve aussi la [vraie entrée du soin de la forge](forge-entree-save.json), avant consommation de l'herbe et attribution de la récompense : Kamé / Tidiane / Nafi / Abena, herbe acquise dans le parcours, ancre de la réplique 2 de `ch7_07_forge`. Ce point sert aux prochaines mesures de main sur le vrai contexte ; aucun état personnel n'est lu.

Le premier observateur utilisait des fonctions anonymes capturant le conducteur ; progression réussie mais ressources retenues à la fermeture. Essai exclu. La relance emploie un nœud observateur séparé, des références faibles aux scènes et une connexion de ready à usage unique ; elle se ferme proprement. [Conducteur](controle_impl.gd.txt), [observateur](observateur.gd.txt), [lanceur](controle.py.txt). Aucun changement de runtime n'est attribué à ce correctif de banc.
