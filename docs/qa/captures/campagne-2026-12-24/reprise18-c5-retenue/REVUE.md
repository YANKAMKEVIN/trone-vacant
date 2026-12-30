# C5 — écoute d’Assiatou et retenue de Koffi

Jeu `fdc42833483fbf04002ff234bf7936dd7b3e70bd` ; cadrage étroit final `1b6f914a`. Même branche et PR #431, sans fusion. [Sources principales](source-fdc.json), [cadrage final](source-coiffe.json). Les films ont été capturés sur les candidats avant leur commit, puis leurs octets vérifiés contre les commits identifiés ; 14 038 fichiers figés, aucune dérive pendant chaque exécution. Le grand format garde le cadrage 0,1 de fdc ; le format étroit final utilise 0 de 1b6. Ne pas les présenter comme un même rendu d’un seul commit.

## Défauts reproduits et résultat

Le film actuel sur `c3a837ac`, pas une ancienne critique, montre Kamé très incliné face à Assiatou et Koffi levant les mains / le menton dans un geste expansif au milieu d’un avertissement confidentiel. Le jeu est rendu plus retenu par réplique : regard vers l’interlocuteur explicite, attitude droite pour la réponse de Kamé, suppression des grands clips de parole dans ces deux échanges, plans intermédiaires au lieu du très gros plan automatique.

La coiffe d’Assiatou était coupée. Le cadrage 0,1 rendait le grand format acceptable mais gardait une coupe dans le format étroit ; le cadrage final 0 a été vérifié séparément en 960×540. Visage / bouche restent au-dessus du vrai panneau.

Comparaisons : [Kamé avant](avant-002480.jpg) / [après](1170-002480.jpg) ; [Koffi avant](avant-002920.jpg) / [après](1170-002920.jpg) ; [coiffe finale 960](960-002550.jpg). [Film silencieux 1170 sur fdc](assiatou-koffi-fdc42833.mp4), extrait des images 2400–3111 du vrai parcours ciblé : **89 s à 8 images/s**, simulation à 24. Revue échantillonnée toutes les dix secondes de 0 à 80 s, complétée par les images natives avant / après ; aucun jugement de fluidité humaine ou sur téléphone.

## Vérifications réellement exécutées

- **33 tests / 197 assertions**, quatre scripts, **15,130 s**, headless / Dummy : [journal](tests.log). Ouvertures / passage rapide / mouvements réduits, dialogue et retour au contrôle, eau / récompenses et progression du climax. Un orphelin `Personnages` au test de retour de lumière reste signalé ; avertissement d’insert volontairement absent dans son test négatif. Ces avertissements ne sont pas déclarés corrigés.
- Parcours 3D ciblé **col → Tribut → Assiatou → Koffi** : 22 repères, **3 112 images**, **388,450 s simulées**, **61,451 s réelles** en 1170×540 ; même parcours en 960×540 sur le cadrage final : **80,457 s réelles**, mêmes repères / images. Fenêtres minimisées dès création, profils isolés, Dummy. Ce parcours part de l’état debug dédié ; ce n’est pas toute la campagne ni le C5 complet.
- Sauvegardes des deux formats **strictement identiques au témoin c3a**, temps joué compris. Textes, choix, effets et déplacements canoniques identiques ; seules les métadonnées de mise en scène changent.
- **C5 2D complet, voie justice** sur le candidat fdc : **52,982 s réelles / 461,4 s simulées**, **55 sauvegardes relues**, aucune erreur de script / matériau, sources sans dérive. [Exécution](2d-execution.json), [journal](2d-moteur.log). Le dernier cadrage, ignoré par la 2D, ne change pas ces textes ou effets.
- Données / traduction : **2 131 données valides**, **5 037 textes anglais complets**. Le cadrage final a aussi été vérifié dans le parcours natif, sans changement de code partagé.
- La traversée 3D de tout le C5 depuis la vraie fin C4 est terminée sur `fdc42833` : progression réussie / sauvegarde reconstruite, **film global refusé à cause du timeout Metal**. [Bilan distinct](../reprise18-continuite-fdc/REVUE.md).

## Contrôle QA exclu

La première configuration appelait un nom de script inexistant : GUT annonçait 26 tests verts avec une erreur de chargement, et renvoyait malgré cela 0. [Journal exclu](configuration-tests-invalide.log). Cette exécution ne compte pas comme validation du lot. Les quatre scripts existants ont ensuite été exécutés ; le lanceur vérifie leurs chemins et refuse désormais aussi `[GUT ERROR]`, au-delà des erreurs de script et du message « All tests passed ». Défaut du conducteur, pas panne du jeu.

## Limites et suite

Koffi garde un sourire de base trop présent et les visages restent très stylisés. Une image d’entrée montre encore les bras de Kamé en réception de freinage pendant le début de l’avertissement : la suppression du geste du PNJ ne résout pas la locomotion du héros. L’éclairage / la peau, la tenue des yeux et certains cadrages d’épaule restent perfectibles. Les figurants et le décor géométrique ne deviennent pas une scène de référence par cette seule passe.

La réplique de la capuche est conservée mais le modèle adulte n’en porte pas : [brief précis](../../../../art/brief-kame-capuche-kelenga.md), ressource à produire / intégrer avant de prétendre résoudre ce raccord. Aucune identité ni révélation narrative modifiée. Les choix ordinaires de mise en scène ne requièrent pas une validation narrative ; une réécriture de cette réplique reste séparée.

Prochaine priorité : conclure la revue continue, puis traiter les défauts de visage / entrée et les scènes suivantes du chapitre par gravité visible. Aucun 18/20 automatique et aucun son écouté.
