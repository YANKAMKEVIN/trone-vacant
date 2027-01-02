# C8 — une vraie nuit après le carton du camp

Scène et raccord `8c1d5816`, protection des identifiants de traduction `223fe037`. Même branche et PR #431, sans fusion. [Contrat technique](../../../../tech/nuit-camp-ekok.md).

Le carton annonçait la nuit alors que le camp restait au soleil. Le moment change désormais sous le noir opaque, avant la première rumeur du piroguier. Le lieu physique, le héros, l’équipe, le récit et sa distribution restent les mêmes instances. Ciel, lumière, ambiance et milieu liés à l’heure sont renouvelés ; les halos suivent l’énergie enregistrée sans relancer une vague d’éveil. Une ancienne reprise après le carton retrouve également la nuit. Le voyage du matin déjà écrit dans le récit refait réellement le lieu au jour.

Aucune étape ajoutée dans cette scène, aucun texte, choix, récompense ou drapeau narratif modifié. La 2D conserve son carton et sa progression. Les clés techniques `moment_3d` et `regard_os` sont protégées de la traduction ; les trois caches de contacts / appuis / paumes sont explicitement inventoriés comme données techniques.

## Contrôles fonctionnels

- **30 tests / 726 assertions**, cinq scripts, **47,643 s moteur / 53,969 s réelles**, réussis : [rapport](regressions.json), [journal](regressions.log). Source 223fe037 figée, sans dérive. Nuit sous opacité, conservation des instances / équipe / flags, reprise, matin, énergie, soin de l’enfant, messager, réserves et raccord des deux routes.
- La première exécution de ces 30 tests était fonctionnellement verte mais signalait quatre objets et une ressource à la fermeture : [exécution refusée comme fermeture propre](fermeture-refusee.json), [journal](fermeture-refusee.log). Un hook **du banc QA uniquement** arrête et détache les lecteurs avant la sortie : [code](fermeture-banc.gd.txt), [observation](fermeture-banc.json). Deux flux Ogg étaient attachés avant, aucun après. La suite finale sans verbose ferme proprement. Aucune correction de fuite du jeu prétendue sur cette seule observation.
- **13 tests / 240 assertions de traduction**, **1,926 s moteur / 7,875 s réelles**, réussis : [rapport](i18n.json), [journal](i18n.log). [Rouge préalable conservé](i18n-rouge.log) : identifiant d’heure susceptible d’être traduit et trois caches non classés. L’ajout de `regard_os` supprime aussi l’exigence erronée d’une traduction de `LeftHand`.
- Données : **2 131 fichiers valides**, **1 958 fichiers de code ≤ 400 lignes** ; traductions complètes, **5 037 textes** anglais. WIP coiffure et onze imports audio hors commits.

## Captures ciblées

Sources 8c1, **12 360 fichiers figés sans dérive** : [empreintes](sources-8c1.json). Deux natifs 1170×540 / 960×540, **488 images / 20,333 s à 24 Hz**, **14,441 / 13,346 s réelles**, journaux propres : [large](natif-1170.json), [étroit](natif-960.json), [film muet](nuit-ciblee.mp4). Preset de camp construit avec une heure diurne, pas un parcours précédent revendiqué.

Revue du film aux secondes 0 / 4 / 8 / 12 / 16 / 20, puis 2,5 / 3,5 / 4,5 / 5,5 / 6,5 : changement entièrement sous le carton, nuit lisible, visages éclairés, répliques et retour au contrôle. Contrôle du format étroit sur [Kassoum](nuit-960-240.jpg) et [fin](nuit-960-487.jpg). Le preset garde deux témoins trop proches à droite ; ce défaut n’est pas attribué au changement d’heure et n’apparaît pas de la même façon dans le vrai parcours continu.

## Parcours réel

Route paix native complète depuis la vraie sauvegarde QA de fin C7, sans départ debug : **253,541 s réelles / 3 996,683 s simulées**, **104 repères**, journal propre et sources 8c1 sans dérive. [Session](continuite-paix/session.json), [exécution](continuite-paix/execution.json), [reconstruction Godot v8](continuite-paix/reconstruction.json). Sauvegarde finale **strictement identique** au témoin paix 3e78, enveloppe et temps compris : [comparaison](continuite-paix/comparaison-3e78.json).

Le parcours entier est rendu à 8 Hz ; seuls camp, raccord bref et indice des jarres sont enregistrés : **484 images / 60,5 s**, [film](continuite-paix/scenes.mp4), [segments exacts](continuite-paix/capture.json). Revue 0 / 10 / 20 / 30 / 40 / 50 / 60 puis 48 / 50 / 52 / 54 : rumeur nocturne, carton du matin, réserves et contrôle rendus au jour. Le camp réel n’a pas le chevauchement de témoins du preset d’ouverture. Le carton du matin apparaît dans le bref raccord ; le reste du déplacement jusqu’aux jarres est rendu mais non enregistré. Aucune fluidité humaine ni performance mobile déduite des 8 Hz.

Une première préparation avait un mauvais chemin de sauvegarde QA et s’est arrêtée avant toute capture native : [refus du conducteur](preparation-conducteur-refusee.json). Chemin et empreinte de la vraie fin C7 vérifiés avant relance. Défaut du conducteur, pas échec du jeu.

La progression **2D native** du chapitre 8 est réussie en **44,121 s**, sans erreurs de matériau ni script : [exécution](controle-2d/execution.json), [journal](controle-2d/moteur.log). Route 2D du Bois depuis son départ QA existant, pas une reprise 3D ni une revue artistique complète. Profil isolé, fenêtre minimisée dès sa création, pilote Dummy pour tous les natifs ; volume système inchangé.

La route Bois headless finale sur **223fe037** est propre : **119,118 s réelles**, sources sans dérive, sauvegarde strictement identique au natif c0d, enveloppe et temps compris. [Exécution](controle-bois/execution.json), [session](controle-bois/session.json), [comparaison](controle-bois/comparaison-c0d.json). Une première fermeture rapide laissait douze objets / trois ressources ; [refus conservé](controle-bois-fermeture-refusee/controle.log). Le conducteur isolé arrête désormais ses lecteurs avant de libérer le boot, attend douze images physiques puis arrête les lecteurs restants. Aucun code audio du jeu modifié et aucune fuite du jeu déclarée résolue.

## Critique et suite

La rumeur a enfin son atmosphère nocturne et le lendemain change réellement de lumière. Le batelier conserve une peinture irrégulière, les végétaux restent anguleux et le soin des blessés est encore seulement une didascalie. Le [point QA réel avant ce soin](blesses-entree-save.json) est conservé pour le prochain lot. Aucune conclusion 18/20 automatique et aucun chapitre déclaré parfait.
