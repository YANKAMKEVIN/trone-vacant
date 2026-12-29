# Akissi — adieu à deux doigts

Dérivé livré dans `assets/personnages/akissi/soin/akissi.glb`, affecté à Akissi seule. La source partagée, Assiatou et la forgeronne restent sur leur modèle d’origine. Sources et empreintes : `livraison-manifeste.json`. Réemploi de la main gauche du modèle de Sika déjà présent au projet ; aucune texture, musique ou ressource tierce nouvelle.

## Fabrication reproductible

Depuis la racine du dépôt, avec Blender 5.3.1 en arrière-plan :

```sh
/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/animation/akissi_mains/graft.py -- --project . --target assets/personnages/akissi/soin/akissi.glb --report /private/tmp/akissi-manifeste.json
/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/animation/akissi_mains/pads.py -- --project . --model assets/personnages/akissi/soin/akissi.glb --output /private/tmp/akissi-paume.json
/Applications/Blender.app/Contents/MacOS/Blender --background --python tools/animation/akissi_mains/verify.py -- --project . --model assets/personnages/akissi/soin/akissi.glb --report /private/tmp/akissi-integrite.json
```

Vérifier les marqueurs `GRAFT_COMPLETE`, `HAND_PADS_COMPLETE`, `AKISSI_ASSET_VERIFIED` : le code de sortie Blender seul ne suffit pas. Réimporter ensuite dans un profil Godot QA isolé, headless / Dummy. Le script de points de pulpe produit l’entrée `mains.akissi.paumes.Left` ; ne pas confondre coordonnées de peau et origines d’os.

Le modèle conserve 19 546 triangles de corps hors main, leurs normales et UV, 87 canaux d’animation hors doigts, les matrices de liaison hors doigts et les octets de la texture originale. Il porte 43 os et 21 024 triangles, dans le budget `principal`. Le raccord utilise les anneaux de 13 et 12 points, 25 triangles de pont et trois triangles fermant deux petites boucles du donneur. Le vérificateur indépendant trouve zéro bord ouvert au poignet après soudure numérique à 2 µm. Aucun déplacement de corps pour cacher une déchirure.

Les UV de la main restent dans un seul îlot de peau de l’atlas original. Le transfert naïf au sommet le plus proche a été rejeté : les arêtes traversaient des îlots de robe. Le raffinement local porte sur 328 faces ; aucune morphose expérimentale de main n’est nécessaire au runtime. Les 18 anciens canaux d’animation des doigts gauches sont retirés pour laisser la nouvelle anatomie au geste procédural.

## Interprétation et contrôle

Akissi s’approche, s’agenouille avec la main dégagée, approche deux doigts, puis ferme les paupières. Index et majeur utilisent leurs vraies pulpes skinnées ; annulaire et auriculaire restent repliés. Le talon de paume reste volontairement à distance du visage. Le CCD optionnel limite les deux dernières phalanges à des charnières ; aucun os n’est allongé.

Le geste dure 3,6 s au lieu de 2,8 s : +0,8 s, sans changement de texte, choix, conséquence, récompense ou identité. Le retrait monte d’abord toute la main de 6 cm, puis libère le contact avant de ramener les doigts. L’animation de repos est figée au temps zéro pendant ces deux prises : son ancienne variation d’épaule faisait flotter le contact dans le mode joué, malgré un tableau restauré correct. Les appuis opt-in utilisent 16 vrais points de chaussure ; aucune correction globale de la marche.

Le contrôle physique lit les vrais triangles de chaque phalange distale et les centres UV des paupières, au même traitement du squelette. Il complète les repères d’os ; ceux-ci ne suffisent pas à certifier le contact. Les tests de trajectoire lisent indépendamment les surfaces complètes, avec 81 instants d’approche / retrait. La tolérance de traversée du visage reste de 3 mm, celle des chaussures de 8 mm pendant le mouvement.

## Limites artistiques

La nouvelle anatomie et le retrait améliorent nettement la lecture ; les visages, la peau des avant-bras et la raideur du coude restent stylisés. Une vidéo construite à 24 images/s sert à examiner poses, contacts et raccords, sans prouver la fluidité réelle sur téléphone. Aucun jugement 18/20 automatique et aucune validation sonore. Rapport et preuves : `docs/qa/captures/campagne-2026-12-24/reference-essomba-doigts/REVUE.md`.
