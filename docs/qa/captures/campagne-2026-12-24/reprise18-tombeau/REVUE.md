# C4 — découverte du tombeau et transmission du tissu

Source jeu `c3a837acf347471a28b9cf55c07f339fad1787f2`, branche `codex/kelenga-arrivee-tribut`, PR #431, sans fusion. [Candidats vérifiés dans le commit](validation-source.json). Les 14 038 fichiers figés proviennent de la base `954c766e` et des candidats identifiés ; les autres différences du commit sont documentaires. Les modifications de coiffure et les onze imports audio d’un autre intervenant sont préservés.

## Résultat visible

Le lambeau indigo brodé est présent pendant sa description. Sika s’en approche, s’agenouille, touche l’étoffe, la relève et la regarde. Aya arrive depuis sa position réelle, s’adresse à Sika puis reprend un autre coin du même objet ; Sika retire sa main et recule avant le départ vers le Bassin. Les plans de dialogue gardent les visages et le haut du tissu au-dessus du vrai panneau et écartent le brasero de la silhouette d’Aya. Le texte ne révèle jamais le nom de la pèlerine. Choix, gains, statistiques, drapeaux et destination sont conservés.

La didascalie du départ reste dans l’historique, la 2D, les mouvements réduits et les gestes passés. La première parenthèse d’Aya n’est masquée que lorsque son arrivée a réellement été montrée. Les anciennes reprises sur la première réplique d’Aya ou sur son départ retrouvent leur tableau sans rejouer les conséquences.

## Vérifications

- **25 tests / 459 assertions**, quatre scripts, **44,774 s**, headless / Dummy : [journal](tests-cibles.log). Contacts de peau à ≤12 mm lors de la double prise, contrôles des deux corps et de l’étoffe, terrain, propriété unique, PackedScene partagé inchangé, 2D et anciennes reprises. Ces seuils ne certifient pas la beauté des doigts.
- Deux scènes natives construites, **1 288 images chacune**, 1170×540 et 960×540, 24 images/s, **53,667 s**. Profils isolés, fenêtres minimisées dès création, Dummy, MP4 sans audio. [Sources et conducteurs](captures-source.json), [grand format](1170-scene.json), [format étroit](960-scene.json). Journaux sans erreur de script ni fuite signalée : [1170](natif-1170.log), [960](natif-960.log). Le banc s’arrête au voyage émis ; il ne démontre pas seul le retour dans le contrôleur global.
- [Film silencieux](tombeau-c3a837ac.mp4). Revue de l’ensemble toutes les 6,667 s de 0 à 53,333 s, complétée par les fenêtres des candidats précédents et les images natives consécutives du transfert ; images de ramassage / regard / dialogue et images consécutives 1065–1070 conservées. Les films v24–v27 étaient des candidats rejetés, pas des livraisons.
- Python i18n : **12 tests verts**, 5 037 textes anglais complets. Données / taille / droits : **2 131 données valides**, **1 928 fichiers de code ≤400 lignes**, **2 928 assets couverts par 397 motifs**.
- Régression élargie sur ce commit : **81 tests / 3 926 assertions**, 14 scripts, **255,165 s**, tous verts, 14 038 fichiers sans dérive : [journal](tests-elargis.log). Le parcours continu C4 et le contrôle 2D complet sont terminés : [preuve distincte](../reprise18-continuite-c3a/REVUE.md), sauvegarde finale identique à 954 hors temps joué.

## Défaut découvert par le film et correction

Le transfert exposait pendant une image la pose brute de la nouvelle attache : [avant](avant-transfert-1066.jpg). Le contrôle immédiat reproduit d’abord un saut de repère de **43,9 cm** : [test rouge](test-transfert-avant.log). Préserver seulement la transformation côté script rendait ce test vert mais laissait une image mal orientée dans le rendu natif. Le portage mondial, la préservation de la pose pendant la réattache et la publication des transformations des maillages suppriment ce défaut dans les deux formats : [avant transfert](1170-001065.jpg), [transfert](1170-001066.jpg), [image suivante](1170-001067.jpg), [retrait](1170-001070.jpg). Ce résultat n’est pas assimilé à une correction des autres avertissements de fermeture de la campagne.

## Critique restante

Le tissu est encore trop lisse et sa déformation est dirigée, sans véritable simulation. Le passage par un angle étroit lors du relevé réduit momentanément sa lisibilité. Les doigts et les expressions demeurent stylisés ; la marche d’Aya est générique. La Vision montre encore les pavés du lieu : le tombeau ancien et sa terre sont davantage racontés que matérialisés. Une prochaine passe de décor / lumière doit rendre cette perception distincte sans changer le mystère ou les appuis calibrés. Le ramassage coupe volontairement la tête pour montrer la main, avec encore beaucoup de cheveux dans le plan. Aucun 18/20 n’est déclaré acquis. Aucun jugement sonore ou essai sur téléphone.
