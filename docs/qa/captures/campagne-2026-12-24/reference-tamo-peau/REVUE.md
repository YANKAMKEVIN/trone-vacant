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

Le bandeau d’objectif domine le début du geste. L’approche et les doigts restent perfectibles, les vêtements se déforment mal aux genoux et certains accessoires restent grossiers en macro. Pendant les paroles suivantes, l’attention de Sika paraît parfois se détourner : à mesurer et corriger, pas à déclarer terminée. Les expressions et l’éclairage général demandent encore du travail. Le parcours continu du nouveau commit est à vérifier après livraison. Aucune conclusion de 18/20 et aucune déclaration que la référence complète est achevée.
