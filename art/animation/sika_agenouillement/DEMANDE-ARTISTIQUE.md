# Sika — vêtement crédible pendant le soin de Tamo

## Première livraison demandée

Corriger **la déformation de la robe et le raccord aux genoux / chevilles** du vrai corps jouable de Sika. Dans le soin, le tissu produit une masse tendue entre les jambes ; au relevé, la robe ne permet pas de lire clairement les appuis. Les sandales et certains bijoux restent grossiers en gros plan. Ce lot porte d’abord sur la robe : livrer un prototype limité, vérifié dans Godot, avant de retoucher tous les accessoires.

## Sources à conserver

`source.json` identifie le commit, le GLB et son empreinte. Corps utilisé : `assets/personnages/alma_adulte/alma_adulte.glb`, entrée `alma_adulte`, héroïne jouable `sika` (noms techniques historiques conservés), taille finale 1,68 m, yaw de modèle 180°. Clips `repos`, `marche`, `course`, `parler`. Tenue blanche et bleu clair, peau, silhouette adulte, coiffure, visage, foulard, ceinture et identité actuels à conserver. Ne pas remplacer le personnage par une autre femme ni modifier ses proportions pour faciliter le geste.

Les prises réelles sont `tamo_soin` et `tamo_relever`, au lieu `terres_region`, checkpoint QA de fin C9. La pose est produite dans Godot par-dessus le repos, pas par un clip Blender autonome. Utiliser les angles, positions et repères du commit de référence ; ne pas convertir au hasard leurs axes en angles d’os Blender. Les natifs à trois et six secondes dans le dossier de preuves montrent le vrai résultat. Les deux poses `soigne` partagent maintenant buste −6°, épaules −45° / +40°, pour dégager les fronts et conserver les paumes sur les côtes. Ne pas réintroduire le buste plus penché ou la marche pendant l’appui.

## Travail de géométrie et de poids

1. Produire un dérivé dans ce dossier ou un sous-dossier de livraison, sans écraser le GLB partagé avant revue. Conserver squelette, noms d’os, unités, axes, matériaux et clips compatibles.
2. Examiner la topologie de la jupe et ses poids autour du bassin, des cuisses, des genoux et du bas de robe. Ajouter des boucles utiles si nécessaire, sans densifier tout le corps. Éviter qu’un panneau entier reste tiré par un seul os.
3. En double agenouillement, donner au tissu une retombée et des plis plausibles autour des genoux et des jambes repliées. Garder une épaisseur visuelle discrète ; aucune pointe, déchirure de texture ou surface qui traverse durablement le sol. Les genoux et les pieds ne doivent pas être déplacés pour cacher le tissu.
4. À la descente et au relevé, préserver le volume de la robe sans gonflement soudain entre les jambes. Vérifier tout le mouvement, pas seulement la pose finale. Une correction de forme dédiée est acceptable si elle est exportée, nommée, documentée et effectivement pilotable dans Godot ; signaler l’intégration nécessaire. Ne pas introduire une simulation lourde en temps réel sans prototype et mesure.
5. Préserver la jonction peau / chaussure et la silhouette des chevilles. Identifier séparément tout problème de géométrie de sandale ; ne pas masquer les pieds par une robe artificiellement agrandie.
6. Ne pas modifier le visage ou les mains. Leurs repères sont calibrés sur la surface : toute modification de bras / paume / proportions doit être signalée et revalidée, jamais compensée silencieusement en déplaçant les cibles de soin.

## Épreuve et livraison

Dans le vrai Godot : debout, marche, course, rotation ; approche du patient ; arrêt avant la descente ; double agenouillement et contact tenu ; retrait ; appui puis relevé ; repos. Revoir aussi la première gorge et le serment pour éviter une tenue valable seulement chez Tamo. Haut et bas niveaux de modèles, caméra et panneau réels. Passage rapide, mouvements réduits et reprise doivent conserver une pose propre.

Fournir GLB dérivé, fichier Blender ou script reproductible, manifeste d’os / poids / matériaux / dimensions / clips et éventuelles corrections de forme. Respecter le budget `heros` dans `data/personnages/budget.json`. Comparatif natif avant / après à mêmes caméra, lumière et instants ; courte vidéo muette complète. Pas de rendu studio présenté comme résultat dans le jeu. Les tests de contact, d’appuis, de cadrage et de silhouette existants doivent rester verts avec leurs tolérances actuelles ; ne pas les assouplir pour faire passer l’asset.

Branche / PR séparée, sans fusion ; aucune modification d’histoire, de choix, de récompenses, de statistiques ou du son. Aucun envoi à un service payant sans autorisation explicite. Critère : le spectateur comprend l’agenouillement, les appuis et le relevé sans que le tissu détourne l’attention. Des exports réussis seuls ne suffisent pas.
