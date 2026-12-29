# Soin de Tamo — stabilité en lecture continue

Le test historique sautait directement à des instants de pose. Une lecture réelle révèle un autre défaut : les repos sous-jacents font varier la portée des bras. Nouvelle régression à 60 i/s : gauche jusqu’à 43,5 mm et droite 182,2 mm du repère, **109/113 assertions sur 6b4a7e1d**, rouge.

La prise peut maintenant tenir la base de repos du héros, comme celle des acteurs. L’arbre continue de fonctionner ; seule la branche de repos est tenue, y compris pendant le tableau final. Sa vitesse est rétablie à la libération. Option limitée aux deux prises de Tamo. La respiration procédurale demeure. Appui rapproché de 2 cm, buste moins penché : aucune longueur d’os modifiée. Une première position rapprochée sans correction du buste a été rejetée (fronts à 274,9 mm, sous le seuil de 280 mm).

Régression finale : **9 tests / 113 assertions dans la suite finale**, tous réussis. Lecture continue, maintien après la prise, sauvegarde / reprise, mouvements réduits, retrait avant relevé, libération et recrutement en actif / réserve. Contrôle du contact de repère à moins de 4 cm conservé ; **ce seuil ne prouve pas que la peau touche le vêtement**.

Capture native construite depuis le checkpoint QA, scène terminée : 529 images, 24 i/s, 22,04 s, fenêtre minimisée dès sa création, audio Dummy et MP4 sans piste audio. Caméra et panneau de dialogue réels. Revue : chaque seconde de 0 à 7 s, puis 8 / 10 / 12 / 14 / 16 / 18 / 20 s ; images natives jointes. Ni validation humaine de fluidité, ni parcours continu complet du chapitre. Source candidate identifiée par les empreintes des fichiers dans `capture-source.json`.

Le geste est plus stable mais **la scène n’est pas déclarée aboutie** : impression de mains en suspension devant le torse, doigts encore génériques, rapprochement des vêtements au relevé, bandeau d’objectif présent pendant le début du geste, éclairage chaud et expressions encore peu nuancées. La mesure indépendante précédente place les repères à environ 7,7–7,8 cm du vrai vêtement ; il faut calibrer surface et paumes, pas seulement faire passer l’IK. Ces mesures antérieures ne sont pas présentées comme celles de la posture finale.

Avertissement de cadrage `tribut_corde` avant l’enregistrement du soin. Fermeture du banc : 24 ObjectDB et six ressources encore en usage ; à distinguer du défaut de contact visible. Aucune sauvegarde personnelle utilisée. Histoire, choix, gains, statistiques, identités et durée du soin conservés.


## Validation élargie et limite mesurée

**69 scripts / 440 tests / 11 337 assertions, 86,59 s**, tous réussis en headless / Dummy à cadence déterministe de 60 i/s. Quatre avertissements GUT, quatre dépréciations et 18 ObjectDB à la fermeture. Données : 2 127 JSON valides ; 1 833 fichiers de code sous 400 lignes ; droits de 2 922 assets couverts par 391 motifs. La première suite à cadence libre a dépassé 300 s pendant les sorties de combat ; test de sortie isolé vert (5 tests / 50 assertions). Interaction du conducteur non attribuée automatiquement au jeu. Attente du nouveau test ensuite bornée sur les images physiques.

Mesure finale à 3,42 s, après lecture automatique : sondes des deux corps sur **la même image 94**. Distance minimale de la paume au vêtement : **51,5 mm gauche / 51,4 mm droite** ; repères à **77,4 / 78,4 mm** du vêtement. Erreur de contact IK : **29,4 / 38,8 mm**. Les coordonnées de skinning sont vérifiées au repos. Cette distance réelle explique l’impression de suspension et constitue le prochain défaut à corriger, malgré la régression IK verte. `mesure-surface-finale.json` conserve les relevés. Il ne faut pas écrire que les mains sont déjà posées sur le corps.

Après correction du conducteur (attente bornée sur les images physiques), l’enchaînement soin → sorties de combat à cadence libre réussit : **14 tests / 163 assertions, 17,362 s**. Les premiers délais dépassés restent consignés ; ils ne sont pas assimilés à une régression visuelle ni effacés des résultats.


## Confirmation du commit livré

Sur **9a4c8d67**, nouvelle suite complète à cadence libre : **69 scripts / 440 tests / 11 337 assertions, 187,61 s**, tous réussis ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Le conducteur borné ne bloque plus cet enchaînement. Les deux premiers essais interrompus ne sont pas effacés.

Parcours C10 depuis la même vraie sauvegarde QA de fin C9 que 00ff655a : **5 227,68 s bot / 206,88 s réelles**, session valide, aucune erreur du bot. Copie indépendante de **13 238 fichiers**, tous identiques aux blobs Git avant exécution, zéro dérive après. Seul `play_time` varie de **+0,060000000012 s** ; tous les autres champs sont identiques. Deux enveloppes et reconstructions GameState valides sans différence.

Film continu : **971 images / 40,46 s à 24 i/s**, sans audio ; revue à 2 / 4 / 6 / 8 / 16 / 24 / 32 / 40 s. Soin, relevé, paroles et raccord à Bilong visibles. L’ambiance est celle du soir réellement joué, différente du banc construit de jour. Les paumes restent visiblement en suspension ; le contrôle de continuité ne résout pas ce défaut. Le dernier plan appartient déjà au dialogue de Bilong, pas au soin. Le reste du chapitre est parcouru sans enregistrement. Fermeture native : **34 ObjectDB et douze ressources** encore en usage ; limite consignée, pas une preuve de fuite pendant le jeu. Détail dans `continuite-9a4.json`.
