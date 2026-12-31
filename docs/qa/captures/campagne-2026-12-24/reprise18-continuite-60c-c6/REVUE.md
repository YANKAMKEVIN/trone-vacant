# C6 continu — témoin Mbanda 60c24efe

Vraie reprise de fin QA C5 (`fdc42833`, film refusé pour timeout Metal mais état reconstruit), sauvegarde SHA-256 `cd2446cbf1019819875a504c2a05c8af44fcdc3abdd394c695f1069a9d62ed26`. Source `60c24efee1d92cefd91e632ef065e99ab227c5f4`, 12 345 fichiers non documentaires figés, aucune dérive. Profil isolé, natif minimisé dès création, audio Dummy.

**Succès fonctionnel :** 414,653 s réelles / 3 480,05 s simulées, 108 repères / 27 845 images enregistrées à 8 Hz, moteur à 24 Hz, code zéro, journal sans erreur ni avertissement. [Exécution](execution.json), [session](session.json), [journal](film.log). Le repère en moins correspond à la didascalie de soin désormais jouée, pas à une réplique métier supprimée.

[Sauvegarde](chapitre6_region-save.json) comparée au témoin `25d07221` : seul `play_time` change de +11,461667 s ; [différence](sauvegarde-differences.json). Équipes, statistiques, inventaire, récompenses, positions et drapeaux restent identiques. [Reconstruction Godot](reconstruction.json) et [journal](reconstruction.log) : enveloppe v8 valide, C6 fini, Brume, Owona repêché, serment juré, justice C5 et équipe Kamé conservés. Ne pas prétendre que le fichier binaire est identique : checksum et temps changent.

**2D complète sur la même source :** 40,840 s réelles / 462,7 s simulées, 57 sauvegardes relues, progression réussie, source sans dérive et journal propre. [Exécution 2D](2d-execution.json), [journal 2D](2d-moteur.log).

## Défauts découverts, témoin artistique refusé

Un extrait continu de 140 s, absolu 300–440 s, a été revu toutes les 20 s : approche du dispensaire, dialogue, départ puis combat. Ndèye gardait son regard baissé après le linge ; le combat suivant était filmé par la caméra d'exploration, falaise dominante et héros hors champ. Le témoin est donc **refusé pour la clôture artistique** malgré sa progression correcte. Le combat n'est pas une évaluation de fluidité à 8 Hz.

Les correctifs `70925804`, `375cf502`, `898cf2e4`, `e0e0df08` sont documentés et contrôlés dans la [livraison finale ciblée](../reprise18-mbanda/REVUE.md). Le nouveau contrôle C6→C7 est relancé sur cette source ; il ne rend pas rétroactivement ce film conforme. Les autres scènes du C6 restent partiellement revues, et aucun 18/20 n'est déduit.
