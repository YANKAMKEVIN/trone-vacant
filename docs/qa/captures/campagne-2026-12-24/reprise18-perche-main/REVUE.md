# Vraie prise de perche, lâcher et raccord de chute

Source intégrée : **5651f1504ac1dee82aa075d6b6e107513c897e32**, même branche et PR #431, sans fusion. Les films nommés `prototype-*` proviennent de 93b6460b avec le patch QA dont les dix empreintes sont enregistrées dans leurs rapports ; le runtime est identique au correctif intégré. Ces films ne valent pas parcours continu du commit final.

## Correction et refus

La même perche est tenue sur la vraie main droite, puis se détache sans changement d’objet ni d’échelle. Sa chute dure 0,7 s ; elle rejoint le vrai niveau de l’eau, y = 0, plutôt que le sol immergé. Le passage rapide, les mouvements réduits et les reprises la posent directement à son point final.

Les premiers essais ont été refusés : perche traversant le corps ; prise à deux mains visuellement artificielle derrière le dos ; doigts dans le bois malgré un contrôle de centre de paume favorable. Le contrôle final porte sur la peau réelle et le maillage réel de la hampe dans la même image après les modificateurs du squelette. Trois instants de prise : écart peau–bois entre **0,90 et 1,49 mm**, aucune intersection d’arête ; 24 instants de lâcher / chute : aucune traversée du corps hors doigts.

Le départ du clip révélait aussi un saut de la main. Le test doit parcourir la préparation et attendre la fin de la pile des modificateurs : l’ancienne mesure sur la première image non stabilisée surestimait ce défaut. Un saut réel persistait néanmoins. Le fondu du seul poignet était refusé car le coude sautait encore. Le raccord final conserve aussi sa direction, avec des longueurs d’os contrôlées à chaque image. Mesures du prototype final haut sur 20 ms : main **17,47 mm**, avant-bras **15,63 mm**, tête **17,13 mm**, torse **15,85 mm**.

## Revue visuelle ciblée

Film 1170 × 540 : 559 images / 23,292 s, 24 i/s, sans piste audio. Vue d’ensemble à 0/4/8/12/16/20 s ; douze images de 14,5 à 15,5 s relues à 12 i/s : ouverture de la main, séparation, chute vers l’eau et continuité du bras. Les captures 960 × 540 sont relues aux images 330/353/357. Les deux créations sont minimisées avant le lancement, audio Dummy, profils isolés. Le volume système reste inchangé.

![Prise avant le coup, prototype final](prototype-1170-288.jpg)
![Séparation de la perche, prototype final](prototype-1170-353.jpg)
![Chute vers l’eau, prototype final](prototype-960-370.jpg)

## Limites artistiques

La posture de Modou après le coup reste trop haute. Les témoins manquent de réactions fines ; le texte du lâcher vient après son exécution. Le plan final conserve les vêtements rigides et une expression faciale limitée. Les funérailles et l’aveu ne sont pas déclarés finis. Aucune note 18/20 automatique et aucune déduction de fluidité réelle depuis les films continus à faible cadence.

## Validation sur le commit intégré

**65 tests / 2 826 assertions par profil haut et moyen**, 13 scripts, réussis sur le commit intégré. Temps moteur haut **93,547 s**, moyen **107,001 s** ; temps réel **98,759 / 112,403 s**. Quatre avertissements numériques GUT connus, aucune erreur moteur ni fuite. Rapports `tests-5651-*`, source figée sans patch et sans dérive. C9 continu depuis la vraie fin QA C8 paix a897 : **265,612 s réelles / 5 880,817 s moteur / 87 repères**, Grand Silure effectivement vaincu, bot réussi, **12 381 sources sans dérive**, fermeture propre. La sauvegarde finale est strictement identique octet pour octet à 93b6460b (empreinte `7b0b25bf3dd48c4e8972e61fb8e35c0137a81800af739b6aabf6209e1e8edc5f`). Le film continu de 572 images / 143 s à 4 i/s enregistre rive, aveu et funérailles ; le reste du chapitre est joué et rendu sans être enregistré. Revue à 0/20/40/60/80/100/120/140 s puis aux douze images de 18 à 21 s par pas de 0,25 s. La prise, le lâcher et la chute restent présents dans le parcours réel. L’aveu et les funérailles montrent les gestes encore absents, conservés dans le bilan.

Deux captures ciblées sur le commit intégré : **1170 × 540, 15,413 s réelles**, **960 × 540, 13,978 s**, 559 images / 23,292 s chacune à 24 i/s, aucun patch QA, aucune dérive ni erreur. Séquence reconstruite depuis le vrai checkpoint post-combat du parcours a36 ; elle ne remplace pas la traversée. Raccord final 1170 relu de 14,5 à 15,5 s à 6 i/s ; format 960 aux images 353/370/480. Film ciblé complet et extrait continu 17–24 s dans ce dossier ; film continu complet référencé avec son empreinte dans `films.json`.

C9 **2D natif minimisé : 57,797 s**, Grand Silure requis et gagné, progression réussie, **12 381 sources sans dérive**, aucun défaut de matériau, erreur de script ni avertissement moteur. Profil QA isolé, audio Dummy. Ce contrôle vérifie la progression 2D ; il ne constitue pas une appréciation artistique de toute la 2D.
