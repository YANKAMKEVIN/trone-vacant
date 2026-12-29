# Tamo — robe déformée sur le terrain réel

Base `38d7c5ec`, même branche, aucune fusion. Complète les appuis et la préparation déjà livrés.

## Correction artistique

La pose tenue laissait 165 sommets de robe sous le sol, jusqu’à 95 mm. Dérivé spécifique de Sika avec **15 correctifs géométriques**, au plus deux formes voisines actives ; les formes sans effet sont omises. Projection douce hors ligne sur le vrai terrain, marge 4 mm / transition 8 mm. Ce n’est pas une simulation de tissu. Les 52 points d’appui, les os, les cibles de paumes et le récit restent inchangés. Nouveau modèle de 3 212 788 octets environ (métadonnées de provenance susceptibles de varier), textures originales externes réutilisées.

Vérification indépendante du GLB : **25 tableaux d’attributs de base identiques**, **51 220 triangles inchangés**, **4 animations identiques**, nœuds et bind poses identiques ; cinq textures JPEG strictement identiques aux images sources. Mains / bras / visage protégés des deltas de tissu. Manifeste et outils de fabrication reproductibles dans `art/animation/sika_soin/` et `tools/animation/robe_tamo/`.

## Tests exécutés

- Avant : **5 tests rouges, 119/138 assertions**, 10,975 s.
- Candidat : **5/5 tests, 198 assertions**, 11,092 s. Lecture normale / passage rapide / mouvements réduits / reprise ; vraie peau et vrai tissu déformés, sans sélection de couleur ; formes libérées après la scène.
- Suite de référence élargie : **84 scripts / 495 tests / 12 657 assertions**, **293,373 s**, verte. Quatre avertissements GUT, quatre dépréciations et quatorze ObjectDB de fermeture connus demeurent. La texture 2D intermittente du lot précédent n’a pas échoué ici ; pas déclarée corrigée.
- Après actualisation de la seule provenance de l’asset : buffer géométrique binaire strictement identique, réimport vérifié ; nouvelle cible **11 scripts / 41 tests / 894 assertions**, **78,818 s**, verte, alignement marche / course compris.
- **11 tests Python i18n**, verts ; les noms de formes sont exclus seulement dans le fichier de données techniques. Aucun texte utilisateur ajouté. Contrôle : **5 035 textes anglais complets**, données / taille / droits vérifiés.

Relevé exploratoire indépendant de **47 instants**, −1,14 mm au pire, dans la tolérance de 3 mm ; les points d’échantillonnage diffèrent de ceux de fabrication. Enveloppe mesurée : tous les sommets dominés par jambes / pieds / orteils, morphs inclus. Le correcteur du jeu ne lit aucune image.

## Revue et limites

Film construit `tamo-robe-v4.mp4`, **529 images / 22,042 s**, 1170×540, 24 images/s fixes, sans audio. Approche, descente, contact, retrait et relevé relus de 0 à 8 s par pas de 0,5 s, toutes les pages ; images natives 1,5 / 2 / 6 s inspectées. La robe reste visible au-dessus du terrain et se déplie au relevé. La suite dialoguée / retour avait été relue sur le film d’appuis précédent ; nouvelle continuité sur commit figé à produire. Bandeau initial du départ artificiel du conducteur, pas preuve d’un défaut en parcours. La capture fixe ne valide pas les performances sur téléphone.

Les matrices ont été réexportées depuis le candidat réel avec l’outil livré et une empreinte de données explicite ; la régénération donne un buffer géométrique binaire identique. Un ancien export privé contenait un en-tête de commit obsolète : il n’est pas utilisé comme preuve de source exacte. Les anciennes formes moins denses et la sélection de tissu trop restrictive ont été rejetées avant livraison.

Headless / pilote Dummy ; fenêtres natives minimisées dès création, aucun changement de volume, aucune sauvegarde personnelle. Travail des autres intervenants préservé. Ce lot termine la correction de robe du soin ; la scène entière attend encore le parcours continu final. La main d’Akissi reste un chantier artistique distinct : aucun 18/20 automatique et aucun prototype de main livré dans ce commit.

## Continuité finale sur e3d9e29c

**13 416 fichiers / assets figés**, comparés aux objets Git avant lancement, puis SHA-256 sans dérive après. Vraie sauvegarde QA de fin du chapitre 9 ; chapitre 10 terminé en **5 227,68 s bot / 252,30 s réelles**. Session valide, bot sans problème. **Enveloppe finale strictement identique à 6cf**, checksum et temps de jeu compris ; deux enveloppes et reconstructions GameState valides, aucune différence. Aucun avertissement ou erreur détecté dans le journal de ce parcours.

Film continu : **971 images / 40,458 s**, muet et minimisé. Relu sur la gestuelle de 0 à 8 s par pas de 0,5 s, dialogues à 8 / 18 / 28 s, puis retour au contrôle, compagnons et dialogue suivant de 37 à 40,45 s par pas de 0,5 s, toutes les pages. Le bandeau d’objectif du banc construit n’apparaît pas pendant le soin réel. La robe est normale lors de la reprise de course ; Tamo reste présent et suit Sika. La lecture sans texte du soin reste compréhensible. Cadence fixe : pas de conclusion de fluidité humaine ou mobile. Détails et empreintes dans `continuite-e3d9.json`.

La chaîne du soin et de sa récupération est désormais vérifiée dans la campagne. Les matières / visages génériques restent une limite du jeu ; ce résultat n’est pas une attribution de 18/20. Le dernier geste d’Akissi reste à finaliser séparément.

## Confirmation commune avec Essomba — 415ff467

Parcours complet C10 repris depuis la même sauvegarde QA de fin C9 sur les **13 448 fichiers / assets figés** de 415ff467 ; zéro dérive après les deux parcours. **5 227,68 s bot / 251,73 s réelles**, bot réussi sans problème, session valide, aucune erreur / alerte détectée. La sauvegarde finale est **identique octet pour octet à e3d9**, temps / checksum compris ; les deux enveloppes et reconstructions sont valides. `continuite-415f.json` contient les empreintes.

Film de 971 images / 40,458 s, 1170 × 540, muet et minimisé dès création. Revue du soin / retrait / relevé de 0 à 8 s à 0,5 s, répliques à 8 / 18 / 28 s, puis retour avec Tamo visible et prochain dialogue de 37 à 40,458 s à 0,5 s. Aucune nouvelle dérive visible de contact ou de robe dans ce parcours. Les limites de visage / matières déjà notées demeurent ; cette confirmation n’attribue pas une note 18/20.
