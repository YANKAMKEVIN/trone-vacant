# Soin de Tamo — contact réel, pouce et relevé

Les repères IK étaient verts mais la géométrie des paumes restait à environ **5 cm** du vêtement. La macro sans lueur confirme ce défaut, puis sa correction. Aucun GLB, os, proportion ou identité remplacé. Les cinq chaînes de doigts du vrai corps jouable de Sika sont utilisées ; aucun doigt inventé.

Les paumes sont calibrées dans Hand à partir de la géométrie déformée du modèle. La reconstruction est vérifiée contre le maillage au repos (moins de 0,1 mm). Les contacts suivent les côtes réelles, avec une normale différente pour chaque main et une direction de doigts explicite le long du tissu. Épaules préparées sans allonger les bras ; buste plus droit, appuis arrêtés avant la descente. Le pouce droit quitte sa flexion de repos selon un axe mesuré sur son propre rig. Une simple ouverture autour de l’axe générique laissait encore environ 2 cm dans le vêtement : rejetée.

La nouvelle régression vérifie les sommets après les modificateurs, pas seulement les poignets. Deux corps échantillonnés sur la même image ; pouce inclus ; plusieurs points distincts de paume près du vêtement. Tolérances conservées : proximité de paume 12 mm, pénétration maximale 3 mm. Résultat final, lecture automatique / mouvements réduits : paume gauche **0,77 / 0,16 mm**, droite **3,46 / 3,54 mm** ; minima signés **−2,00 / −2,14 mm** à gauche et **−1,87 / −1,95 mm** à droite. Ces valeurs bornent une discrétisation de maillage, pas une simulation de tissu souple. Détail dans `controle.json`.

La première application globale du repère de soin perturbait le serment et le couronnement : **deux tests rouges sur 442**. Cette version est rejetée. Les nouveaux repères sont maintenant limités aux contacts `paume_surface` du corps jouable concerné ; les prises main dans la main gardent leurs réglages établis. La vérification inclut à nouveau les scènes du palais.

Le premier placement rapprochait aussi trop les silhouettes des têtes au relevé : **34,3 cm sur 9a4 → 31,8 cm dans notre prototype**. Les inclinaisons du retrait et de l’appui ont été corrigées, sans faire glisser les pieds ni retimer la scène : **40,1 cm** au minimum dans la fenêtre 1–3 s du relevé. La caméra jouée confirme la séparation à six secondes du film.

La lueur accompagne le vrai contact. L’appoint était derrière la plaie (test rouge **47/48**), puis le premier essai visible à 0,35 surexposait le tissu : rejeté. Ancrage autour des mains et appoint du côté visible, réduit à **0,10**. Le déblocage de la voie de soin et les comportements des autres soins sont conservés.

## Reproduction et preuves

```sh
python3 tools/qa/calibrate_healing_palms.py docs/qa/captures/campagne-2026-12-24/reference-tamo-peau/source-surface.json
```

La proposition reproduit exactement les deux entrées de paume livrées. Elle ne modifie aucun fichier et ne remplace ni les tests, ni l’ajustement des points sur le vêtement, ni la revue native. Source du GLB et empreinte conservées dans `source-surface.json`.

`macro-diagnostic-*` : **caméra de diagnostic distincte**, œil / cible / champ identiques avant-après, effet de soin masqué. Aucun recadrage ou retouche ; la présence du joystick appartient à ce banc et ne valide pas l’UI jouée. `diagnostic-lumiere-*` : comparaison d’éclairage sur une posture intermédiaire, pas le film final.

`camera-jeu-*` et le film final emploient la vraie caméra et le vrai panneau. Séquence construite depuis le checkpoint QA de fin C9 : **529 images / 22,04 s à 24 i/s**, scène terminée. Revue de chaque seconde 0–7 puis 8 / 10 / 12 / 14 / 16 / 18 / 20 s. Approche, contact, retrait, relevé, paroles et retour au contrôle examinés. Fenêtres minimisées dès leur création, Dummy, MP4 sans audio ; aucun volume système modifié. La capture fixe ne valide pas la fluidité humaine ou le téléphone.

Régressions finales identiques sur les sources figées **9a4c8d67** : **12 tests, deux rouges, 153/163 assertions**, 8,936 s. Candidat ciblé : **33 tests / 535 assertions**, 17,533 s. Suite finale à cadence libre : **70 scripts / 443 tests / 11 387 assertions**, 194,897 s, tous réussis ; quatre avertissements GUT, quatre dépréciations et 14 ObjectDB connus. Données, taille et droits contrôlés. Aucun verdict de CI distante.

L’avertissement de cadrage du collecteur appartient au tribut précédant la capture. Aucun ObjectDB / ressource signalé à la fermeture du film construit final ; macros : avant quatre ObjectDB / une ressource, après 24 / six. Ces avertissements de fermeture restent consignés ; aucune mesure de fuite pendant une session n’est déduite de ces seuls nombres.

## Limites encore visibles

Le bandeau d’objectif domine le début du geste. L’approche et les doigts restent perfectibles, les vêtements se déforment mal aux genoux et certains accessoires restent grossiers en macro. Pendant les paroles suivantes, l’attention de Sika paraît parfois se détourner : à mesurer et corriger, pas à déclarer terminée. Les expressions et l’éclairage général demandent encore du travail. Les parcours continus du commit 1404 sont maintenant vérifiés ci-dessous. Aucune conclusion de 18/20 et aucune déclaration que la référence complète est achevée.


## Continuité du commit 1404aa50

Deux copies indépendantes correspondent aux **13 264 fichiers suivis** du commit livré, assets compris ; zéro dérive après les parcours. Reprise des vraies sauvegardes QA de fin C9 et de sortie du siège, aucune sauvegarde personnelle. C10 : **5 227,68 s bot / 211,33 s réelles** ; palais : **1 293,89 / 84,30 s**. Les deux sessions passent `check_session.py`, sans problème du conducteur. Les contenus des sauvegardes finales sont strictement identiques aux références 9a4 et 432, durée de jeu incluse ; quatre enveloppes valides et reconstructions sans écart. Détail et empreintes dans `continuite-1404.json`.

Film Tamo : **971 images / 40,46 s**, revue 0 / 2 / 4 / 6 / 8 / 16 / 24 / 32 / 40 s. Le soin est visible dans son vrai contexte du soir. Le bandeau d’objectif vu sur le banc construit n’y domine pas le geste ; un coach et le bouton d’interaction apparaissent brièvement à l’entrée. À 40 s, il s’agit déjà du dialogue de Bilong, avec son propre bandeau : ne pas attribuer ce plan au soin. Le reste de C10 se poursuit hors de la fenêtre enregistrée.

Film palais : **2 798 images / 116,58 s** pour Ngono et le serment, puis **498 / 20,75 s** pour Essomba. Revue Ngono 38 / 42 / 46 s, serment 110 / 112 / 114 / 116 s, Essomba chaque seconde 14–20. Le châle de Ngono reste une plaque très visible ; les mains du serment restent grossières malgré le contact et la lueur lisibles. Essomba : la descente d’Akissi, le gros plan et le raccord vers la porte sont conservés, mais la prise du visage paraît rigide et l’éclairage chaud écrase certains détails. Ces défauts artistiques ne sont pas déclarés résolus. Aucun avertissement ObjectDB / ressource / texture GPU signalé à la fermeture de ces deux parcours.

Les séquences sont rendues à cadence fixe, sans piste audio ; ces inspections échantillonnées ne prouvent ni la fluidité humaine, ni une traversée visuelle exhaustive de la campagne. Le correctif ultérieur des iris de Sika n’appartient pas à ces sources 1404.
