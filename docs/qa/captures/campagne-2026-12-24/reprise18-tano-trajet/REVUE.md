# Tano — contourner Sika au lieu de traverser son corps

Correctif **1185cb7b**, à la suite des appuis de Ndèye (`1de4c75c`). Même branche et PR, aucune fusion. Uniquement le trajet et le tempo d’arrivée de Tano dans `gorge_dernier_chien` ; durée totale, positions finales, contacts, texte, choix et conséquences préservés.

## Reproduction et correction

La revue native du lot précédent révèle le passage de Tano dans Sika vers l’image 98. Le contrôle indépendant confirme le défaut sur le runtime de `1de4c75c` / `a4aecc9b` : distance entre racines jusqu’à **11,2 cm**, **409 traversées d’arêtes** des vrais maillages à 4 s. Le test rouge est conservé dans `avant.log`.

Le témoin rejoint un point de passage extérieur, puis contourne l’enfant avant de se tourner vers Ndèye et de s’agenouiller. Course répartie entre 3 et 4,7 s ; rotation terminée à 5 s, agenouillement à 5,8 s, position tenue jusqu’à la fin inchangée de 8,4 s. Douze instants de 3,4 à 5,1 s vérifient les corps complets skinnés : **zéro traversée**, distance minimale échantillonnée **63,8 cm**. Ce sont des mesures spatiales, pas une note artistique.

## Validation

- Régression rouge sur le même contrôle avant correction ; **1 test / 49 assertions** verts après, 3,646 s.
- Sélection : **13 scripts / 56 tests / 1 469 assertions**, 69,107 s, tous verts. Contacts, narration, choix, sauvegardes/reprises, mouvements réduits, cadrages, Tano, moteur et scènes émotionnelles/Aya compris. `regressions.log`.
- Ensuite, quatre instants supplémentaires autour de sa rotation (4,7 / 4,85 / 5 / 5,15 s) ont densifié le contrôle de main sans changer le runtime : **4 tests / 386 assertions**, 14,427 s, verts. `main-instants-denses.log`. Marge minimale échantillonnée entre main et Tano : environ **17 cm** ; aucune traversée. Assertions recoupées, ne pas additionner ces résultats comme des tests indépendants.
- Données : 2 131 valides ; code : 1 899 fichiers ≤ 400 lignes ; traductions : 5 035 complètes ; `git diff --check` propre.

Capture native construite : 1170 × 540, 260 images à 24 images/s imposées, sources figées sur `a4aecc9b` + candidat de trajet. **13 782 fichiers sans dérive** ; SHA-256 du fichier de production identique à `1185cb7b`. Les images 88, 98, 106, 120, 132, 180 et 210 sont relues : passage derrière l’enfant, arrivée, appuis, agenouillement et vrai panneau. Des silhouettes se superposent encore par perspective, mais les corps ne se traversent plus aux instants mesurés. Pas de preuve de fluidité humaine ou mobile déduite d’un rendu à cadence imposée.

Profil QA isolé, fenêtre minimisée dès création, pilote Dummy, volume système et sauvegarde personnelle préservés. Journal natif propre. Capture interrompue volontairement après la réplique de chute ; pas une fin de chapitre. Le parcours continu C3 → C4 depuis la vraie sauvegarde QA de fin C2 est lancé séparément sur **1185cb7b** figé ; résultat encore en attente.

Limites : chute encore raide et chevilles/expressions à affiner, comme dans le brief du lot précédent. La didascalie de chute reste affichée après le geste ; synchronisation narrative à reprendre séparément. Aucun 18/20 automatique et aucun défaut ancien déclaré corrigé sans preuve.
