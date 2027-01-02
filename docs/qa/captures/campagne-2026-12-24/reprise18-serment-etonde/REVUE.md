# Serment d’Étondè — gestes, appuis et véritable arrivée

`6beec8f0` / `572d081b` introduisent les deux gestes ; leur premier parcours continu est **refusé visuellement**, malgré les tests verts. `6de7bfdd` coupe le voile de course resté actif et `f58b2928` corrige cadrage, orientation, tibias, pieds et robe. Le continu f58b révèle encore un premier plan tronqué dans le portrait ; `19274e21` rapproche la caméra et protège les deux branches dans le format 16:9. Même branche, PR #431, sans fusion. Les deux gestes précèdent les paroles canoniques ; choix, recrutement, récompenses et conséquences restent conservés.

## Différence visible

Kamé écoute pendant que les compagnons réellement présents dégagent la place. Étondè se tourne vers sa position réelle, puis s’agenouille si le serment est accepté. Le refus reste debout, tête baissée. La parole vient après le geste ; la caméra de dialogue reprend ensuite le tableau. La position X/Z de Kamé est conservée.

![Préparation — contenu identique à 19274e21](jure-1170-20.jpg)
![Tableau agenouillé — contenu identique à 19274e21](jure-1170-130.jpg)
![Parole après le geste — contenu identique à 19274e21](jure-1170-240.jpg)
![Refus debout — contenu identique à 19274e21](refus-1170-240.jpg)

## Pourquoi les premiers verts étaient insuffisants

Le film continu `572d081b` montre le dos de Kamé devant Étondè et des traits blancs persistants. Ces traits sont le voile `SouffleAlma` de sa course : les clips s’arrêtaient, mais pas leur émetteur. Une contre-épreuve sur le runtime ancien échoue ; le nouveau contrôle vérifie sa disparition à la coupe et sa recréation à la course suivante.

Le premier test de caméra à six arrivées ne reproduisait pas l’occlusion. Une septième position alignée, avec les deux faces des vrais triangles du héros, la reproduit. Le nouvel axe est composé entre les deux interlocuteurs ; ce contrôle n’assimile plus un rayon entre deux os à une preuve d’absence d’occlusion par le corps.

La vue latérale révèle aussi les tibias relevés : vérifier le seul minimum global ne garantissait pas les appuis des deux pieds. Les jambes sont repliées à 96°, les chevilles à 80° et 78°. Peau de chaque pied, genoux et leur hauteur relative sont mesurés séparément. La terrasse visuelle est au-dessus du terrain logique et présente un relief différent selon le niveau graphique. Les semelles d’Étondè prennent donc appui sur ses vrais triangles, construits une seule fois ; aucun décor global n’est déplacé.

Les essais A–H, le premier continu et les contre-exemples signés restent conservés. Les prototypes I puis K ne sont pas présentés comme une traversée de campagne : leur patch exact figure dans leurs métadonnées. K passe **8 tests / 1 267 assertions** par profil, puis deux captures natives minimisées. Sa descente est revue de 3,4 à 5,5 s à quatre images/s, pages épuisées. Le film cible f58b accepté est ensuite revu de 0 à 12 s à une image/s, pages épuisées.

## Robe et identité

Trois formes correctives du tissu remplacent les neuf premières ; deux sont actives au plus. Les seize relevés compressés et le générateur sont conservés. La régénération réellement exécutée produit le même GLB : SHA-256 `9043b6917dac619b194da89e8ca5caf2df24cf2dbb4eca7f556646dad44817a5`. Repos, dix tableaux d’attributs, 25 528 triangles, 68 nœuds, trois clips et textures restent identiques. Les 1 655 occurrences de coutures dupliquées par Godot sont contrôlées, pas ignorées.

Les relevés du prototype I précèdent le dernier réglage de cheville et la prise d’appui sur la terrasse ; ils ne sont pas faussement présentés comme les relevés du commit final. La peau et les formes correctives sont ensuite remesurées pendant toute la pose finale. Voir [atelier reproductible](../../../../../tools/animation/etonde_serment/README.md).

## Validation commune sur source f58b

- Profil haut : **122 tests / 5 495 assertions**, 22 scripts, **166,978 s moteur / 172,684 s réelles**. Quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. **12 415 sources non documentaires**, sans patch ni dérive.
- Profil moyen : **122 tests / 5 495 assertions**, **208,525 s moteur / 214,058 s réelles**, mêmes quatre avertissements numériques, aucune erreur moteur ni fuite, sources sans dérive.
- Natifs ciblés sans patch : accepté aligné **1170×540 / 11,288 s**, accepté **960×540 / 11,789 s**, refus **1170×540 / 11,741 s**. Respectivement 288 / 288 / 250 images à 24 i/s ; zéro image avec voile de course persistant, zéro image avec caméra interprétée non courante. Arrivées, résultat du serment et phase reconstruits explicitement depuis un vrai checkpoint post-combat C9 a36. `capture_terminee=true`, `scene_terminee=false` : arrêt après la première parole, sans prétendre terminer toute la scène.
- 2D C9 native : **57,366 s**, 74 sauvegardes relues, progression réussie, sources sans dérive, aucune erreur ni avertissement moteur. Profil QA isolé, sans utilisation de sauvegarde personnelle.
- Traversée C9 f58b depuis la vraie fin QA C8 paix a897 : **286,859 s réelles**, sources sans dérive, journal propre. Sauvegarde strictement identique à celle du parcours 572d, temps compris. Premier état du serment observé à X/Z **−4,41233 / 1,67155** ; la coupe a déjà orienté et posé Kamé. Le geste est dégagé, mais son buste entre dans le portrait : **ce cadre reste refusé**, voir `source-f58b-portrait-refuse/`.

Les anciens résultats `572d` restent associés à leur source refusée : 109 / 4 556 par profil, C9 continu 268,976 s / 85 repères, 2D 56,985 s / 74 lectures. La sauvegarde ne diffère de 66c3 que par +5,25 s et son checksum. Ces verts fonctionnels n’effacent pas le défaut visuel.

## Dernier portrait — contenu intégré dans 19274e21

Le nouveau contrôle 16:9 échoue sur f58b : **1 test / 893 assertions réussies sur 896**, trois arrivées avec fragments du héros, sans erreur moteur. Un premier conducteur héritait et redéclarait le même nom, ce qui l’exécutait deux fois : ce doublon du banc est corrigé avant le contre-exemple conservé. La grille de cadrage est une calibration sans assertion, signalée `Risky` par GUT ; elle n’est pas comptée parmi les tests verts.

La caméra finale est à 1,60 m d’Étondè, champ vertical 32°, dans les deux branches. Le contrôle final examine sept arrivées pour chacune : peau réelle du héros hors du portrait, visage visible au-dessus du panneau, maintien des appuis, reprises et libération du voile.

**8 tests / 2 177 assertions par profil** : haut **36,230 s moteur / 39,079 s réelles**, moyen **48,912 s moteur / 52,681 s réelles**, aucune erreur moteur ni fuite. Ces contrôles ont été exécutés avant le commit sur f58b avec deux fichiers modifiés explicitement. Les **12 415 sources** ont ensuite été comparées au commit 19274e21 : elles sont identiques octet pour octet. [Certificat d’équivalence](etonde-l-equivalence-19274.json). Ce n’est pas présenté comme une seconde exécution après commit, ni comme une nouvelle réexécution des 122 tests communs.

Trois natifs du même contenu : **960×540 / 16,379 s**, refus **1170×540 / 13,469 s**, puis **1170×540 / 15,715 s** depuis le premier état réellement observé du serment f58b, sans nouvelle arrivée imposée. Les deux premières cibles restent des reconstructions. Le film de la troisième est revu de 0 à 12 s à une image/s, pages épuisées ; une reprise depuis un vrai checkpoint n’est toujours pas une traversée continue. Les captures s’arrêtent après la première parole. Images de préparation, geste et dialogue ci-dessus issues de ces natifs ; source/patch réels conservés, équivalence au commit documentée.

Le nouveau parcours continu sur **19274e21** termine proprement : **364,864 s réelles / 5 896,283 s simulées / 85 repères**, **12 415 sources sans dérive**. Sauvegardes finales 572d, f58b et 19274e21 **strictement identiques**, temps compris ; [empreintes](continuite-19274e21/comparaison-sauvegardes.json). Reconstruction Godot finale : **1 test / 7 assertions**, 0,675 s moteur / 1,537 s réelles, journal propre. Les premiers contrôles utilisaient à tort un booléen pour un acte horodaté puis une égalité de représentation numérique ; ils sont conservés. Comparaison finale de tous les champs dans leur format JSON et stabilité d’un second aller-retour, sans correctif du jeu revendiqué.

Film de 849 images / 212,25 s à quatre images/s : vrai serment et raccord d’Ekwalla revus de 171 à 193 s à 0,5 image/s, rêve / cartons de 193 à 212,25 s à 0,25 image/s, pages épuisées. Le reste des séquences enregistrées n’est pas annoncé revu intégralement ; le reste du parcours est rendu sans enregistrement. **162 relevés du serment, aucun voile de course persistant**. Geste entier, enfants revenus, portrait dégagé et relais vers le vrai Ekwalla sont visibles. Le chargement de sa pagaie reste à jouer. Le fondu du rêve laisse brièvement réapparaître le village de jour vers 201 s : défaut de raccord confirmé, conservé pour le lot suivant.

## Défauts du banc et réserves

Le premier conducteur changeait la position de Kamé mais gardait le yaw de la berge : corrigé avant les nouvelles cibles. Les captures C–F nommaient à tort `scene_terminee` leur arrêt après une parole ; le conducteur distingue désormais l’achèvement de capture de celui de la scène et attend six secondes de lecture. Un premier lanceur visait un mauvais chemin `build/tests/…` : refus du banc, sans correctif du jeu revendiqué.

Le drapé reste un correctif mesuré, pas un vêtement sculpté ni une simulation ; poids du corps, mains au repos et expressions peuvent gagner en subtilité. Ekwalla charge encore sa pagaie uniquement dans le texte : prochain lot identifié. Aucun chant, son, plaisir humain, téléphone ou fluidité matérielle validé. La cadence imposée du film ne mesure pas les performances en temps réel ; aucun 18/20 automatique.

Tests headless / Dummy ; captures natives minimisées avant création / Dummy ; films muets, volume système inchangé. [Contrat technique](../../../../tech/serment-etonde.md) et [références des films](films.json).
