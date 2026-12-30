# Kossa — l’enfant existe, la fièvre est jouée

Code livré sur `ed1d15a8`, même branche / PR #431, sans fusion. [Film silencieux](soin-enfant.mp4) : **604 images, 25,167 s encodées à 24 images/s**. Capture construite de la scène réelle, avec son panneau, ses effets de quête et le retour au contrôle ; ce n’est pas encore la validation du parcours continu du chapitre.

## Défauts reproduits et résultat relu

Sur le parcours `7ccec2d7`, la mère parle d’un fils absent : [avant](avant-patient-absent-7c.jpg). Il repose maintenant sur une natte à son échelle avant la rencontre, pendant le soin et après celui-ci, y compris au rechargement. Distribution 3D distincte du frère adulte existant ; modèle générique `enfant_bleu`, sans transformer Mariam ni modifier l’équipe.

La première natte était trop grande et perpendiculaire au corps. Elle mesure maintenant environ **0,81 × 1,52 m**, rouleau côté tête. Le dégagement local des herbes évite qu’elles traversent le patient ; positions, rotations et tailles des plantes hors zone restent identiques. Générateur et lieu Source raccordés.

Le premier essai de toucher flottait à environ 25 cm. Ce geste a été abandonné : le texte décrit une fièvre repoussée par la magie. La version retenue est une **canalisation explicite, mains en suspension**, avec deux filaments fins depuis les vraies paumes vers le malade. Aucun contact peau / peau n’est revendiqué. La portée anatomique des bras est contrôlée ; les os ne sont pas allongés. Le déblocage canonique du soin commande l’effet, qui disparaît au retrait et au passage rapide.

La tête réelle passait jusqu’à **4,58 cm sous le terrain** malgré des os apparemment posés. L’appui de nuque est recalibré sur les vrais sommets : **26,12 mm au-dessus du terrain** pendant la fièvre, **22,31 mm** au repos, au niveau de la natte tissée. La rotation de réveil est conservée sans recréer la pénétration.

La mère garde des bras bas, une attention vers l’enfant puis un redressement sobre vers Sika ; pas de geste de célébration qui effacerait le souvenir douloureux suivant. [Préparation](scene-000100.jpg), [approche](scene-000185.jpg), [canalisation](scene-000340.jpg), [récupération](scene-000430.jpg).

La première coupe sur Ndèye cadrait un visage coupé à droite : [défaut](avant-cadrage-ndeye.jpg). Sa réplique utilise maintenant un plan rapproché explicite : [résultat](scene-000510.jpg), [960 × 540](cadre-960-000510.jpg). Le contrôle est rendu ensuite ; le patient continue de se reposer : [retour](scene-000580.jpg).

## Chaîne fonctionnelle conservée

- Vrais départs : arrivée de face, des deux côtés et depuis l’arrière, avec détour autour du lit et de la mère ; virages avant les pas et pic de marche contrôlé à **≤ 1,43 m/s** sur les échantillons.
- Écoute → réplique de la mère → geste → réponse / gain canoniques → exploration. La description reste dans l’historique ; elle est affichée quand le geste n’a pas été entièrement vu, en passage rapide, mouvements réduits et 2D.
- Compteur, drapeaux et récompense du troisième malade inchangés : **3 soignés, tous soignés, Ndèye +3**. Anciennes reprises par index et reprises après le geste contrôlées sans rejouer la récompense.
- Une seule pose et une seule natte au passage d’une prise à la suivante. L’ancienne prise ne détruit plus un accessoire qu’elle a transmis. Les tableaux de morts existants restent couverts par leurs régressions.
- Collisions du patient couchées ; rôle masqué à la fin de sa phase. Aucune sauvegarde personnelle utilisée.

## Vérifications réellement exécutées

| Contrôle | Résultat |
| --- | --- |
| Lot final figé `ed1d15a8` : récit, reprises, 2D, passage rapide, mouvements réduits, corps réels, marche, réveil, effets, cadre et régressions Adjo / premier soin | **7 scripts, 47 tests / 1 052 assertions**, **120,604 s GUT** ; journal final propre |
| Sources de ce lot pendant les tests | **13 925 fichiers**, aucune dérive ; **132,501 s réelles** avec les contrôles de sources |
| Corps, mode haut | Inclus : quatre arrivées × douze instants, arêtes des vraies peaux dans les deux sens ; **zéro traversée Sika / patient et Sika / mère** aux instants testés |
| Transmission des accessoires + couronnement + premier soin | **3 scripts, 22 tests / 481 assertions**, **31,056 s**, journal propre ; recoupement des régressions |
| Repos / reprises + palais / siège / autel | **4 scripts, 20 tests / 4 792 assertions**, **26,162 s**, journal propre ; avant les derniers ajustements visuels, recoupement |
| Dégagements d’herbes / mil et régions existantes | **3 scripts, 20 tests / 17 067 assertions**, **8,187 s** ; erreur de région vide explicitement attendue par un test négatif existant, non assimilée à une erreur de parcours |
| C4 complet en 2D native minimisée sur `ed1d15a8` | **95,501 s réelles**, progression réussie, **41 sauvegardes relues**, **13 925 fichiers sans dérive**, aucune erreur de matériau / script ; départ QA C4, distinct de la sauvegarde C3 du parcours 3D |
| Données / taille / traductions / droits | **2 131 données**, **1 915 fichiers de code ≤ 400 lignes**, **5 036 textes anglais**, **2 925 assets couverts par 394 motifs** |

[Journal final](tests-fines.log), [sources des tests](tests-sources.json), [équivalence des fichiers candidats avec le commit](equivalence-commit.json). Les séries se recoupent : ne pas additionner leurs totaux comme une couverture unique.

Les deux formats natifs **1170 × 540 et 960 × 540** vont de la préparation au retour au contrôle : **604 images chacun**, 13 925 fichiers figés, aucune dérive, journaux propres sur ces deux bancs. Le large part de `1865304e` + fichiers candidats comparés identiques à `ed1d15a8` ; le 960 part directement de `ed1d15a8`. [Large](capture-large-source.json), [960](capture-960-source.json).

Les projections du conducteur et les pixels du JPEG sont des unités différentes avec l’étirement `canvas_items`. Le format 960 utilise un canevas virtuel **1920 × 1080** : le visage de Ndèye projeté à **964,54 / 372,71** correspond à **482,27 / 186,36 pixels** dans la capture. Ce décalage d’un facteur deux ne représente pas un visage hors champ. Le test utilise la vraie boîte du panneau, et les images natives ont été relues.

Fenêtres minimisées dès la création, audio Dummy, film sans piste audio. Volume système inchangé. Les vues critiques sont relues et la version précédente a été parcourue toutes les deux secondes, révélant notamment les bras trop suspendus de la mère ; la version finale corrige ce défaut et l’appui de tête, puis est relue à 4 images/s entre 13 et 16 s sur les filaments et le début du retrait. Une capture à cadence fixée ne prouve ni la fluidité humaine ni celle d’un téléphone.

### Erreurs du conducteur corrigées et conservées

- Lecture GPU de positions en headless qui renvoyait des zéros : contrôle remplacé par les transformations réellement semées, avant envoi au rendu.
- Réassignation typée d’un objet déjà libéré : test de disparition par identifiant, pas modification du jeu. [Rouge](conducteur-reference-liberee-rouge.log).
- Le héros utilise `KameModel`, et non `CharacterModel` : type du conducteur géométrique corrigé. [Rouge](conducteur-type-modele-rouge.log).
- Le panneau racine couvre tout l’écran pour le toucher ; le test comparait son origine, pas la boîte visible. Test corrigé, puis **47 / 1 052** rejoués sur la copie figée. [Rouge conservé](conducteur-panneau-rouge.log).

## Critique restante et suite

La relation mère / enfant et le pouvoir de Sika sont enfin visibles. Le soin se lit sans la parenthèse, mais ce résultat n’est pas une référence artistique à 18/20 : enfant générique, visage / mains et tissu encore simples, marche / pivots génériques, réveil discret et cadrage assez haut. La réaction fine de Ndèye, notamment le regard réellement détourné, reste à harmoniser entre les trois ordres de soins. [Demande artistique précise](../../../../art/brief-kossa-patients.md).

Le parcours continu C4 depuis la vraie sauvegarde QA de fin C3 est terminé sur `ed1d15a8` : **446,972 s**, **92 repères**, **19 620 images**, **13 925 fichiers sans dérive**, état final identique hors temps **+10,416667 s**, enveloppe / GameState relus. La revue a révélé une découpe de Sika dans le plan d’entrée depuis son vrai départ, corrigée ensuite par le [recentrage a21f0423](../reprise18-cadrage-kossa/REVUE.md) ; [preuves et limites de ce parcours](../reprise18-continuite-ed1/REVUE.md). Prochains défauts reproduits sur le précédent film : sœur invisible / tisane seulement décrite, puis tissu et départ d’Aya au tombeau. Le rempart possède déjà son enfant couché : ne pas le reconstruire sur l’hypothèse erronée d’une absence. Les alertes GPU historiques des parcours continus ne sont pas déclarées corrigées par les deux bancs propres de ce lot.
