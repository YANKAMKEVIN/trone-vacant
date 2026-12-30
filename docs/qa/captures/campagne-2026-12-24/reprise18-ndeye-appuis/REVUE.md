# Ndèye — vrais appuis et soutien de la nuque

Contrôles de contact : `8c056175`. Poses, appuis et tests : **`1de4c75c`**. Les captures ont été réalisées sur le candidat issu de `8c056175` ; les six fichiers de production correspondent exactement au runtime livré dans `1de4c75c`, vérification conservée dans `equivalence-commit.json`. Six fichiers de production sont identifiés par SHA-256 dans `sources-verifiees.json` ; ils correspondent exactement aux deux captures natives. 13 746 fichiers figés, aucune dérive pendant les captures. La correction concerne six prises de la Gorge et les points d’appui de Ndèye ; trois prises supplémentaires ne changent que le placement continu de Tano. Aucun texte, choix, gain, combat, identité ou prise extérieure à ce périmètre n’a changé.

## Défaut reproduit et correction

La mesure indépendante de tous les sommets skinnés confirme, avant correction, un fourreau/rouleau enfoncé de 7,6 cm et la tunique dorsale de 2,5 cm ; les pieds restent 3,2 et 5,2 cm au-dessus du terrain. Les prises correspondantes sont identiques de `93ea335f` à `717bca31` ; les résultats historiques détaillés sont conservés dans `mesures-avant.json`.

La nouvelle posture repose sur le dos équipé et les pieds ; la main gauche soutient la nuque puis revient au sol pour le relevé. Le contact droit du chien est désactivé après la morsure, indépendamment de la main gauche. Quatre nouveaux points d’enveloppe sont des sommets réellement skinnés, pas des offsets visuels ajoutés au modèle. Aucune modification du GLB.

Le contrôle ne se limite pas aux poses finales : 17 instants de chute et 14 de récupération mesurent le torse, le bras, l’avant-bras et la main gauche contre le terrain, et les arêtes de la main contre la tête. Les premières variantes ont traversé le sol pendant le changement de pôle ; la variante avec coude levé était aussi moins naturelle et traversait le bord du crâne. Elles ont été rejetées. Le trajet retenu contourne la tête, dépose le coude avant le contact et effectue le parcours inverse au relevé.

La revue native a ensuite révélé un contact pied de Tano / main de Ndèye, absent des premiers tests. Tano rejoint désormais `[-98.9, 97.45]`, reste à moins de 1,3 m du bassin de Ndèye et conserve ce placement pendant la fuite et les deux retours. Onze instants contrôlent la peau de la main contre tous les triangles de Tano, avec une marge minimale de 25 mm exigée ; le candidat retenu dépasse 19 cm. Ce contrôle s’ajoute à celui de ses propres paumes sur les jambes.

Les anciennes assertions de main/tête exclusivement au sol ont été remplacées par une mesure réelle du nouveau soutien : point bas du crâne proche des triangles de la main (< 8 mm), main sous la tête et absence de traversées pendant le trajet. Le contrôle de paume au sol demeure à 1,2 et 2,4 s du relevé. Le test osseux historique ne décide plus à lui seul de l’appui du dos : le nouveau test contrôle sa surface réelle.

## Validations exécutées

- 12 scripts, **55 tests / 1 420 assertions**, 67,353 s : soin, chute, narration, choix/récompenses, reprises, mouvements réduits, raccords, cadrages 16:9 / 19,5:9, contacts de Tano, scènes émotionnelles, moteur de prises et demi-clé d’Aya. `tests-regression.log`.
- Nouveau contrôle géométrique : **4 tests / 370 assertions** en qualité basse (24,612 s) puis haute (35,795 s), profils QA isolés et pilotes Dummy. Les deux journaux finaux sont propres. Ces assertions recouvrent celles de la sélection, elles ne sont pas un total indépendant à additionner.
- Données : 2 131 fichiers valides. Code : 1 898 fichiers, tous ≤ 400 lignes. Traductions : 5 035 textes anglais complets. `git diff --check` propre.
- Les essais intermédiaires ne sont pas présentés comme des preuves finales. Un premier conducteur réutilisait une prise de chien déjà consommée : références d’accessoires libérées et mesure du mauvais corps. Un premier contrôle d’intersections sélectionnait aussi les triangles du corps entier au lieu de ceux de la main. Ces erreurs de conducteur ont été corrigées ; ce ne sont pas des régressions du jeu.
- Des essais intermédiaires ont signalé 14 objets / 2 ressources dans une ancienne copie QA, puis 4 objets / 1 ressource à la fermeture d’une capture. Ne pas les confondre avec une erreur en cours de scène ; aucune correction de fuite globale n’est revendiquée. Les journaux finaux sont conservés sans supprimer leurs éventuels avertissements.

## Captures et examen critique

1170 × 540, simulation/rendu forcé à 24 images/s, fenêtre minimisée dès sa création, pilote Dummy, aucun changement de volume système. `capture-chute.json` : 260 images, reprise QA construite après le premier combat, arrêt après la première réplique de chute. `capture-soin.json` : 653 images, reprise QA à l’activation du Soin, arrêt volontaire au choix après la fuite. `finie:false` est attendu : aucun de ces conducteurs ne prétend terminer le chapitre ou le second combat.

Les images conservées couvrent réception, contournement de la tête, appui final, retrait de Sika, paume au sol, assise, dialogue réel et fuite. Les séquences complètes restent dans `/private/tmp/codex-ndeye-fall-final-v5/` et `/private/tmp/codex-ndeye-support-final-v4/`. Ces captures sont construites ; la continuité réelle de campagne doit encore être revue sur le commit livré.

**Autre défaut révélé par cette revue** : la trajectoire d’arrivée de Tano passe trop près de Sika et son corps se superpose à l’enfant vers l’image 98. Ce lot corrige l’appui de Ndèye et le pied sur sa main ; la trajectoire du témoin a ensuite reçu une correction distincte dans `1185cb7b`, avec régression rouge puis verte et preuve native : voir `../reprise18-tano-trajet/REVUE.md`.

**Limites visibles conservées** : chute encore trop raide par moments (notamment le basculement avant réception), jambes/chevilles à affiner artistiquement, expressions stylisées et blancs trop présents dans l’image. Le contrôle de contact ne suffit pas à valider l’anatomie ou le poids du mouvement. Aucun 18/20 n’est attribué. La demande précise de ressource se trouve dans `docs/art/brief-ndeye-chute-recuperation.md`.
