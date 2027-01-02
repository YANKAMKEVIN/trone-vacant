# C8 — soin de l’enfant d’Ekok

Jeu intégré dans `93e6323d`, caméra corrigée dans `1ed4967f`, couverture des quatre arrivées dans `94cffce4`. Même branche et PR #431, sans fusion. [Contrat technique](../../../../tech/soin-ekok.md).

Sika contourne l’enfant et la mère, se baisse par les jambes, présente les mains au-dessus du front puis établit un appui léger avant la lueur de Source. Les mains remontent avant leur relâchement ; le relevé précède la réponse de l’enfant. La mère regarde son enfant puis Sika. Coumba recule si elle occupe la caméra ; les témoins restent tenus jusqu’à la fin des répliques. Aucun double ni changement de texte, choix, récompense ou identité. Le corps existant de l’enfant porte une robe alors que le texte dit « mon fils » : incohérence artistique préexistante à traiter séparément, sans réécriture silencieuse.

## Validation ciblée

**15 tests / 2 007 assertions / quatre scripts**, 44,739 s moteur / 51,824 s réelles, tous réussis, journal sans erreur ni avertissement : [rapport](regressions.json), [journal](regressions.log). Les six empreintes exécutées sur la copie 1ed avec le test étendu sont vérifiées contre `94cffce4` dans le rapport. Passage normal, saut, mouvements réduits, 2D, ancienne reprise, nouveau checkpoint, quatre arrivées, attente de quatre secondes avant le geste, dégagement des caméras et libération finale des témoins. Le cycle échantillonné vérifie la peau réellement affichée, les croisements de mains / tête et les appuis ; cela ne prouve pas une absence universelle de collision à toute cadence.

Deux natifs canoniques **1170×540 / 960×540**, 648 images / 27 s à 24 Hz, **20,667 / 16,136 s réelles**, journaux propres, 12 355 sources 1ed figées sans dérive. Même reprise QA réelle avant le soin ; départ de la scène rejoué en mémoire, pas une traversée depuis le chapitre 7. [Film complet muet](soin-complet.mp4), [1170](execution-1170.json), [960](execution-960.json), [contact étroit](contact-960.jpg), [enfant et vrai panneau](enfant-960.jpg). Film relu aux secondes 0 / 4 / 8 / 12 / 16 / 20 / 24 puis 9,5–13,5 ; images critiques des deux formats examinées. Profils QA isolés avant lancement, fenêtres minimisées dès création, pilote Dummy ; volume système inchangé.

[Comparaison au témoin c3b](differences-effets-vs-c3b.json) : seules position, orientation et durée diffèrent. Équipe, effets et flags canoniques inchangés. Le temps du témoin à avance immédiate n’est pas comparable à quatre secondes de lecture par réplique. La sauvegarde ciblée 1ed est strictement identique à 93e après correction de la caméra : [comparaison](comparaison-1ed-vs-93e.json).

## Une capture refusée, puis corrigée

Le premier natif sur 93e filme à travers Coumba pendant le contact, malgré un prototype et les contrôles fonctionnels verts. [Essai refusé](essai-93e-refuse/NOTE.md), film conservé. Le prototype avançait la demande plus tôt que le conducteur canonique : les compagnons avaient moins de temps pour se rapprocher. Le contrôle ajouté échoue bien sur les anciennes données puis passe après correction : [rouge / vert](temoin-rouge-vert.json). Le parcours natif continu 93e a été volontairement interrompu après ce constat (code −15, 383,093 s) ; il ne vaut aucune validation. Il est remplacé par le parcours 94 ci-dessous.

## Parcours continu final

Source **94cffce4adbdb7fcd79c560ad9a4ecdf650dede9**, vraie sauvegarde QA de fin C7 native c3b, empreinte d’origine dans [l’exécution](continuite-94/execution.json). **214,236 s réelles / 3 303,300 s simulées**, 75 repères, fin C8 route bois et arrivée C9 ; journal propre, 12 355 sources sans dérive. [Session](continuite-94/session.json), [journal](continuite-94/film.log), [état reconstruit dans Godot](continuite-94/reconstruction.json). Sauvegarde finale strictement identique au contrôle headless 93e, enveloppe et temps compris : [comparaison](continuite-94/comparaison-headless.json).

Le parcours entier est rendu à 8 Hz ; seuls `ch8_03_soir`, `ch8_05_blesses` et leurs brefs raccords sont enregistrés : **629 images / 78,625 s**, [film](continuite-94/scenes-en-contexte.mp4), [segments exacts](continuite-94/capture.json). Ce n’est pas un film de tous les déplacements. Revue 0 / 10 / 20 / 30 / 40 / 50 / 60 / 70 s, puis chaque seconde 6–14 : approche, contact visible à 11–12, retrait / relevé, mère, lendemain puis messager et souvenir de Sika. L’enfant et la mère restent lisibles ; Coumba sort du gros plan. La cadence enregistrée ne démontre ni fluidité réelle ni performance mobile.

## Critique et suite

L’action et la relation deviennent compréhensibles sans lire le texte ; les expressions restent limitées et la flexion procédurale est perfectible. La lueur est discrète et se mêle au ruban turquoise. La mère est partiellement coupée au bord du plan de soin, avec visage visible ; un enfant traverse l’arrière-plan. Le plan de la dernière didascalie vise encore Sika au lieu des jarres gardées. Le camp annoncé nocturne garde un éclairage diurne ; les autres blessés ne sont encore soignés qu’en texte. Ces chantiers restent ouverts. Aucun 18/20 déclaré.
