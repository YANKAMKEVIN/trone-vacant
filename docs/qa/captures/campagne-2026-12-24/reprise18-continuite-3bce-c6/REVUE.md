# C6 final — Mbanda et Owona dans le parcours continu

Source `3bce94b55aeac4fe92d4d9d62914966f63d85a3e`, **12 349 sources non documentaires** figées sans dérive. Reprise de la véritable fin QA C5 sur fdc42833 ; le film C5 avait été refusé, son état a été reconstruit. Profil isolé, natif minimisé dès création, pilote audio Dummy ; volume système inchangé.

**427,265 s réelles / 3 480,05 s simulées**, **108 repères / 27 845 images**. Moteur à 24 Hz, capture à 8 Hz. Code zéro, journal propre ; admission fonctionnelle par `check_session.py`. [Exécution](execution.json), [session](session.json), [journal](film.log), [capture](capture.json), [sources](sources.json), [conducteur](conducteur.py).

La sauvegarde finale est **strictement identique au fichier de la traversée 60c, temps compris** : [sauvegarde](chapitre6_region-save.json), [différence vide](differences-vs-60c.json). L'enveloppe v8 et l'état sont reconstruits dans Godot : [résultat](reconstruction.json), [journal](reconstruction.log). C6 terminé, Owona repêché, serment juré, Brume et justice du C5 conservés, équipe Kamé.

## Revue en contexte

[Extrait continu de Mbanda et du combat suivant](mbanda-contexte.mp4), absolu 300–440 s : vue générale toutes les 20 s ; soin relu à chaque seconde entre 22 et 29 s, linge entre 32 et 36 s. Les poses critiques sont contrôlées dans le parcours réel, en complément des [captures ciblées 1170/960](../reprise18-mbanda/REVUE.md).

Sika rejoint l'avant-bras, pose les mains et produit une lueur contenue ; elle se relève tandis que le patient demeure couché. Bintou apporte le linge, les mains se rejoignent puis Sika conserve le même objet après leur séparation. Ndèye regarde ses interlocuteurs à hauteur du visage dans les échanges suivants. Le combat suivant garde sa caméra au lieu de reprendre l'ancien plan de dialogue. Le vrai combat d'Owona utilise son long manteau brun, cohérent avec son apparition narrative : [image native](owona.jpg).

La préhension reste schématique et les doigts peu expressifs. Le visage du patient est partiellement couvert par le panneau lors de la réplique après le geste ; le soin lui-même est montré sans panneau. Un passant vert attire l'œil à droite du linge, les visages restent statiques et le village très lumineux. Un poteau gêne encore certains cadres de combat. Ces limites restent ouvertes ; aucun 18/20. Les images à 8 Hz permettent de vérifier contacts, composition et progression, **pas de conclure à la fluidité réelle**.

## Compatibilité 2D

Parcours complet C6 en 2D sur `28ab55e4` (runtime identique à 3bce ; 12 349 sources sans dérive), natif minimisé / Dummy : **35,588 s**, bot réussi, code zéro, aucune erreur ni avertissement. [Exécution](2d-execution.json), [journal](2d-moteur.log), [échantillonneur](2d-capture.json), [conducteur](conducteur-2d.py). 29 045 images moteur à 60 Hz, 968 rendus forcés ; échantillonnage visuel clairsemé, aucune revendication de fluidité ou de nouvelle note artistique 2D.
