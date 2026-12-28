# Raccords du soin de Tamo et du dernier silence d’Essomba

Les films précédents montraient les gestes, puis affichaient une description rétrospective. Deux événements existants portent désormais `didascalie_montree` : `tamo_soin` et `essomba_yeux_fermes`. Aucun mot canonique, index, embranchement, gain ni règle d’équipe changé. Le mécanisme partagé existant ne retire le panneau que pour une prise entièrement vue ; historique conservé. Passage rapide, mouvements réduits et hôte sans mise en scène 3D conservent les descriptions complètes. Les paroles suivantes restent intactes.

## Régressions

- Tamo avant correction : 4 tests, 3 réussis, 14/17 assertions ; trois assertions rouges sur le même raccord naturel. Premier lancement restreint signalait un accès au profil QA refusé : relancement avec droits du profil isolé pour la validation exploitable.
- Essomba avant correction : 8 tests sur les deux scènes, 7 réussis, 28/31 assertions ; trois assertions rouges sur le raccord naturel d’Essomba.
- Après correction : 8 tests, 31 assertions, 4,993 s. Les avertissements d’inserts du premier banc sans 3D provenaient d’une caméra 3D encore connectée au faux hôte ; conducteur corrigé pour la suite élargie, sans changement du jeu.
- Suite élargie : **408 tests / 10 947 assertions, 60 scripts**, réussis en 163,94 s. Quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture restent signalés, comme au lot précédent.
- Tests livrés : `test_tamo_narration.gd` et `test_essomba_narration.gd`. GUT, headless, pilote audio Dummy, profil QA isolé.

## Captures natives construites

Les deux bancs rejouent les vraies scènes avec personnages, décor et panneau réels, mais démarrent d’un état QA construit. Ils ne constituent pas une traversée de campagne. Résolution 1170 × 540, cadence imposée 24 images/s, fenêtre minimisée dès sa création, audio Dummy ; MP4 sans piste audio. Aucune conclusion de fluidité humaine tirée de cette cadence.

Tamo : 529 images / 22,042 s ; soin, retrait et relevé sans panneau intercalé. Première parole à l’image 193, environ 8 s, après le relevé. Revue échantillonnée 0/2/4/6/8/10/14/18/22 s. Contacts lisibles, soin calme ; le blanc du vêtement reste trop lumineux et l’arrière-plan encore peu composé. Aucun 18/20.

Essomba : 429 images / 17,875 s ; fenêtre critique 12–17 s relue chaque seconde et natif 400 examiné. Le roi ne reçoit plus une réplique parenthétique après le geste. Retrait silencieux avant la transition. Une mesure de contact à l’image 375 est conservée ; ce point isolé ne démontre pas à lui seul la qualité du mouvement. Sept textures GPU signalées à la fermeture, défaut non résolu. La main d’Akissi reste trop fermée visuellement malgré sa bonne position ; demande artistique dans `art/animation/akissi_mains/`. Les témoins restent passifs : prochaine correction de mise en scène.

Les images ici sont des copies natives. `controle.json` identifie les fichiers runtime modifiés au tournage et les limites ; les continuités nouvelles sur commit identifié restent à exécuter.
