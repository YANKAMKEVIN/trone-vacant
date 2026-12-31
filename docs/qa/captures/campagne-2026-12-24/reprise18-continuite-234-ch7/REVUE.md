# C7 après correction des raccords — vrai parcours continu

Source `2342311f9122af3b2b6897886934d90b0f74d5d8`, **12 349 sources non documentaires** figées sans dérive. Vraie reprise de fin QA C6 sur e0e ; profil isolé, natif minimisé dès création, pilote audio Dummy, aucun changement du volume système.

**483,205 s réelles / 4 496,4 s simulées**, **81 repères / 35 976 images**, moteur à 24 Hz, images enregistrées à 8 Hz, vitesse 1. Code zéro et journal propre. [Exécution](execution.json), [session](session.json), [journal](film.log), [recorder](capture.json). Admission fonctionnelle réussie par `check_session.py`, pas une note artistique.

La sauvegarde finale est **strictement identique au fichier du témoin e0e, temps compris** : [sauvegarde](chapitre7_region-save.json), [différence vide](differences-vs-e0e.json). L'enveloppe v8 est relue et l'état reconstruit dans Godot : [résultat](reconstruction.json), [journal](reconstruction.log). C7 terminé, lame fêlée, serment juré, gibet décroché, main finie, soufflet rendu, lame de Seydou acquise et équipe Sika conservée. Le probe avait d'abord une erreur de typage interceptée par la compilation isolée ; seul le probe corrigé est exécuté et livré comme contrôle.

## Revue des raccords dans le vrai parcours

Les images natives 2480 / 2780 / 3040 sont relues directement : [Abena](abena.jpg) n'est plus introduite par le large sur Kamé et le foyer ; [l'apprenti](apprenti.jpg) a son propre visage à sa réplique ; [Kalla](kalla.jpg) n'est plus marginal derrière le wagon. Les [captures ciblées 1170/960](../reprise18-abena-raccord/REVUE.md) conservent le film, le conducteur et les mesures de position.

La vraie formation montre encore des compagnons trop proches dans le contrechamp de l'apprenti. Son expression reste trop souriante sur cette source : correction `3bce94b5` traitée dans un lot distinct, non validée rétroactivement par ce film. Les mains, lame / soufflet, registre et décrochage du gibet restent les prochaines priorités ; [revue du témoin et limites](../reprise18-continuite-e0e-ch7/REVUE.md). Aucun 18/20. La cadence 8 Hz sert à observer cadre / poses / progression ; elle ne permet pas de déduire la fluidité réelle.

## Revue plus dense du coup de Bilé

[Extrait continu de 14 s](bile-coup-234.mp4), absolu 268–282 s. Fenêtre locale 3,5–7,5 s relue toutes les 0,25 s, et 4,25 / 4,375 / 4,5 / 4,625 s à la cadence native enregistrée de 8 Hz. L'armé est tenu, la paume atteint visiblement la joue à 4,375 s, puis l'apprenti recule et rejoint son visage avec la main. [Contact](bile-contact.jpg), [réaction](apprenti-reaction.jpg). **Préserver cette action existante** : elle ne se réduit pas à sa didascalie. Le visage du blessé reste trop serein entre contact et repli ; une amélioration d'humeur ne doit pas dégrader les appuis ni la fenêtre de contact déjà visibles. La cadence ne permet pas de juger la fluidité réelle de la frappe.
