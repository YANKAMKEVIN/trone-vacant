# Châle de Ngono — dérivé dédié, pas un remplacement partagé

Le châle original des autres personnages reste intact. Le dérivé garde les 300 sommets, 444 triangles, couleurs, matériaux et la forme de la broche. Il épouse le thorax debout ; un seul correctif de forme le suit une fois couchée. Pas de simulation ni de nouveau squelette.

`capture_probe.gd`, attaché après `JeuCorps` dans Godot, relève les corps réellement déformés et le repère du châle dans les tableaux `antichambre_entree` et `antichambre_fils`. Il recalcule ce repère depuis la pose du même squelette pour éviter le retard d’une image du BoneAttachment. Le châle original, pas le dérivé, doit être porté pendant cette mesure ; le corps et les textures restent ceux de Ngono. Les captures d’atelier exactes, compressées sans date variable, leurs SHA256 et le manifeste sont conservés dans `art/animation/ngono_chale/`. Elles ont été relevées avant la correction des appuis ; les tests indépendants vérifient ensuite que le thorax corrigé garde le même ajustement du tissu.

```sh
gzip -dc art/animation/ngono_chale/mesure-debout.json.gz > /tmp/ngono-chale-antichambre_entree.json
gzip -dc art/animation/ngono_chale/mesure-couche.json.gz > /tmp/ngono-chale-antichambre_fils.json
/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/animation/ngono_chale/build.py -- --project "$PWD" --standing /tmp/ngono-chale-antichambre_entree.json --fallen /tmp/ngono-chale-antichambre_fils.json --target /tmp/acc_chale_ngono.glb --report /tmp/ngono-chale-manifeste.json
/Applications/Blender.app/Contents/MacOS/Blender -b --python tools/animation/ngono_chale/validate.py -- --project "$PWD" --report /tmp/ngono-chale-integrite.json
```

La projection se fait sur les vrais triangles du thorax, avec 7 à 8,5 mm d’écart local. Un réancrage pose le revers de la broche à 1 mm du tissu sans déformer sa géométrie. Deux faces confondues par la première projection ont été corrigées par un décalage tangent de 1,5 mm, soudé aux coutures d’origine. La validation refuse les faces nulles et protège indices, couleurs, nœuds et matériaux.

Après réimport : mesurer le vrai corps et la pièce avec `test_ngono_contact_reference.gd`, debout et couchée, dans les deux niveaux graphiques ; vérifier les reprises / mouvements réduits et revoir le mouvement natif avec le vrai panneau. Le réglage final du dos et du crâne est indépendant de l’auteur du châle : les distances au thorax doivent rester valides après toute retouche de posture. Le coût ajouté reste un petit accessoire et un seul correctif de forme ; les corps d’Ahou et les prises d’armes ne changent pas.


## Appuis et prise de main

`support_capture_probe.gd` prépare des points osseux pondérés pour la tête, les deux pieds et les jambes. Le profil `ahou` est opt-in par les poses de Ngono ; 67 points uniques couvrent neuf instants de la chute, plus le tableau couché. Les mesures de toutes les jambes et de toute la tête restent indépendantes du petit sous-ensemble utilisé en jeu. Les deux pieds sont contrôlés séparément : une cuisse qui touche le sol ne valide pas les talons.

`palms.py` mesure la paume droite de Ngono depuis le GLB d’Ahou. Le résultat est conservé dans `art/animation/ngono_chale/paume-ngono.json`. La normale de contact est orientée vers l’intérieur de la main ; celle de la paume droite d’Essomba a été remise dans cette convention. Les autres paramètres de sa prise d’arme ne changent pas. Une paume liée respecte désormais `_offset_contact_Right`, comme les autres contacts ; la valeur zéro conserve le calcul précédent.

Essomba pose une main détendue : doigts préparés, coude près du corps, passage au-dessus de la paume puis descente. Le décalage final est mesuré sur les peaux, pas sur les seuls os. Les contrôles portent sur plusieurs points réels de contact, les arêtes des doigts, le sens du poignet et les instants de l’approche et de la lecture. Une variante à doigts parallèles a été rejetée malgré l’absence de traversées car elle retournait le poignet.
