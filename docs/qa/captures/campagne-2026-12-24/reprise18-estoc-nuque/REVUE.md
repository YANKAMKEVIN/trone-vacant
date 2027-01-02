# Estoc sur la rive et soutien de nuque

Source finale du lot : **93b6460b16b3c433bb17db204a0afcdb5aaf5351**, même branche et PR #431, sans fusion. `f52b4f18` traite l’estoc ; `49a5e1d3` introduit les contrôles de nuque et `93b6460b` corrige son intégration. Le premier patch avait touché deux blocs voisins identiques au lieu du tableau de soin testé. La validation sur source figée l’a détecté : prise et contrôle intermédiaires refusés, blocs voisins rétablis. Un contrôle du JSON complet confirme que seuls `rive_perche` et `gorge_soin_contact` diffèrent d’af0e5a85.

## Résultat contrôlé

| Mesure sur le commit final | Haut | Moyen |
| --- | ---: | ---: |
| Pointe au vêtement, temps d’impact 2,15 s | 4,53 mm | 2,08 mm |
| Pointe avant le coup, 1,8 s | 55,2 cm | 55,4 cm |
| Pointe après retrait, 2,5 s | 42,5 cm | 42,4 cm |
| Déplacement maximal de peau du torse au raccord de 20 ms | 10,97 mm | 8,90 mm |
| Déplacement maximal de peau de la tête au même raccord | 9,59 mm | 7,65 mm |
| Plus grand écart main–nuque sur 29 phases respiratoires | 3,16 mm | 5,81 mm |
| Croisements main / crâne sur ces phases | 0 | 0 |

Les paumes tiennent une hampe de rayon 23 mm, avec tolérance de mesure 3 mm ; les longueurs des bras et l’échelle de l’arme sont conservées. Les mesures de nuque portent sur les vraies surfaces bilatérales près de l’appui, avec seuil inchangé de 8 mm, contrôle de hauteur et intersections d’arêtes. Le seul sommet le plus bas du crâne ne représente pas toujours le contact sur une surface courbe : le contrôle précédent pouvait refuser un vrai appui situé à côté. La suite renforcée a aussi trouvé un décollement réel en profil moyen, corrigé en liant la main à la tête plutôt qu’au décor.

**61 tests / 2 330 assertions par profil**, 12 scripts, réussis sur le commit final. Temps moteur haut **78,994 s**, moyen **83,363 s** ; temps réel **83,788 / 88,615 s**. Quatre avertissements GUT Float/Int connus, aucune erreur moteur ni fuite. Rapports et journaux `tests-93-*`, mesures `nape-*`, `stab-measures-*` et `stab-seam-*`. Tests headless, audio Dummy, profils isolés ; aucune sauvegarde personnelle utilisée.

## Revue visuelle et refus

Le prototype F montre préparation horizontale, contact, retrait axial, puis chute. Vue d’ensemble 0/4/8/12/16/20 s ; contact et raccord relus de 13,5 à 15,75 s par pas de 0,25 s, puis 21/22 s. Captures 960 relues aux images 341, 353, 357 et 540. Le prototype précédent ramenait brutalement la tête de près de 47 cm au départ du clip ; réduire seulement la douleur ne suffisait pas. Les films nommés `prototype-*` restent explicitement des prototypes, pas des parcours du commit final.

Le soin final est filmé sur le commit 93 en **960 × 540, 653 images / 27,208 s, 24 i/s**, minimisé dès la création, sans son. Scène construite, arrêt volontaire au choix : `finie:false` est attendu, ce film ne vaut pas traversée complète du chapitre. Revue 0/4/8/12/16/20/24 s et 6/7/8/9 s : appui, retrait et relevé raccordés ; le dialogue réel demeure visible ensuite. La première fermeture du conducteur laissait des ressources ; libération des nœuds et drainage audio du banc corrigés, capture finale propre. Aucune correction de fuite du jeu revendiquée.

![Appui pendant le soin](soin-93-180.jpg)

## Limites artistiques

La perche se téléporte encore vers l’eau dans ce lot ; son prototype de chute est distinct. La garde de Modou reste haute après le coup. Les réactions fines, l’aveu et les funérailles C9 ne sont pas déclarés finis. Dans le soin C3, Sika termine derrière du feuillage : visible sur `soin-93-576.jpg`, à reprendre séparément. Vêtements rigides, expressions limitées et éclairage des peaux restent perceptibles. Aucun 18/20 automatique et aucune déduction de fluidité réelle depuis le film continu à faible cadence.

## Parcours continus du commit final

C9 repart de la vraie fin C8 paix a897, empreinte `f8159ab805c9e8dc0d995e22c7c64ac404ac9ba2513c379ae800854cdda572e8`. **267,232 s réelles / 5 880,817 s moteur / 87 repères**, Grand Silure effectivement vaincu, bot réussi, aucune dérive des **12 377 sources**, fermeture propre. La sauvegarde finale est **strictement identique octet pour octet à baace323**, checksum et temps de jeu compris. Le film intégral C9, référencé dans `films.json`, enregistre 572 images / 143 s à 4 i/s : rive, aveu et funérailles ; le reste du chapitre est joué et rendu sans être enregistré. Revue 0/20/40/60/80/100/120/140 s, puis 17/18/19 s et 18,25/18,5/18,75 s : préparation, contact et raccord demeurent présents en continuité. Les funérailles montrent encore le manque de pirogue jouée, explicitement ouvert.

C3 repart de la vraie fin C2 du parcours QA 1fae, empreinte `dc46df6c75c0da397deaaf5107e6cf72c653febe0a3eb4d3f04ccf3de1d343c8`. Headless **71,490 s**, natif minimisé **106,985 s / 1 806,667 s moteur / 78 repères**, bots réussis, sources sans dérive. Sauvegardes finales **strictement identiques entre headless et natif**. Le film intégral C3, référencé dans `films.json` : 1 043 images / 260,75 s à 4 i/s, séquence complète du soin avec les deux combats et le retour au dialogue. Revue 0/40/80/120/160/200/240 s, puis 110/112/114/116/118/120 s et images 500/584/600/1030 : appui, relevé, réaction, pardon et reprise du parcours. Le film cible à 24 i/s reste distinct.

Réserve de fermeture C3 : **sept textures GPU non libérées**, avertissement déjà présent dans le témoin natif 6b4. Le moteur et le bot terminent avec code 0 et une sauvegarde valide ; l’assertion stricte « aucun WARNING » du wrapper est néanmoins refusée. Ce point reste ouvert et n’est pas transformé en succès propre. Le premier lancement headless du conducteur avait oublié `--controle` : refus immédiat du banc, puis relance corrigée ; aucun échec narratif du jeu revendiqué. Les films n’ont aucune piste audio, tous les profils sont isolés et le volume système n’a pas été modifié.

Les deux films continus complets sont conservés localement et dans les références vidéo de `films.json`, avec leurs empreintes. Le dépôt contient les extraits 16–25 s du C9 et 110–128 s du C3, sans audio, pour éviter de lui ajouter 96 Mo de films intégraux. Les deux films ciblés à 24 i/s et les captures natives sont distincts.
