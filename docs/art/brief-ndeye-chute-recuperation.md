# Ndèye — chute et récupération du premier soin

## But et périmètre

Remplacer la raideur encore visible de la chute et du relevé par une animation corporelle crédible. La correction procédurale des appuis est livrée séparément ; elle ne constitue pas une animation de cascade aboutie. Aucun changement de récit, d’identité, de combat, de durée de prise, de récompense ou de choix n’est demandé.

Référence de travail : `data/recit/interpretation_3d.json`, prises `gorge_dernier_chien` (8,4 s), `gorge_soin_contact` (8 s), `gorge_premier_soin` (4,8 s). Modèle canonique : `assets/personnages/ndeye/ndeye.glb`, réglages `data/personnages/corps_ndeye.json`. Utiliser son vrai squelette importé, ses dimensions et son équipement dorsal ; ne pas substituer un mannequin adulte générique. Sika a 12 ans et utilise `assets/personnages/alma/alma.glb`. Préserver sa taille.

Les preuves et défauts observés sont dans `docs/qa/captures/campagne-2026-12-24/reprise18-ndeye-appuis/`. Les films complets QA sont des captures construites, pas une traversée de campagne.

## Intention et chronologie à respecter

1. Ndèye protège Sika ; à 2,25–2,85 s, le chien mord l’avant-bras **droit**. Cet avant-bras reste celui que Sika soigne. Ne pas inverser les côtés au retargeting.
2. À 3,30 s, les jambes cèdent. À 3,62 s, le bassin descend et le torse bascule ; éviter le dos rectiligne qui pivote en bloc sur des pieds plantés. Répartir le mouvement entre bassin, colonne, épaules et genoux. Une rotation globale du root ne suffit pas.
3. À 3,80–3,95 s, réception : un appui précède le relâchement. Le fourreau/rouleau dorsal ne traverse pas le terrain. Éviter la disparition du poids, le rebond vertical et le coup de tête contre le sol. La main gauche est libre et peut amortir ; le bras droit blessé reste protégé.
4. Jusqu’à 5,25 s, la main gauche contourne la tête et soutient la nuque ; le coude se dépose hors du crâne. Ne pas faire traverser le visage par l’avant-bras. À 8,4 s, le corps est stabilisé, conscient mais sonné ; les jambes restent détendues. Contrôler les chevilles : aucun pied étiré artificiellement pour gagner un test d’appui.
5. Pendant le soin, tenir cette pose sans animation de repos debout. La respiration reste discrète. Conserver l’accès au bras droit et les contacts des deux mains de Sika ; ne pas déplacer la patiente pour faciliter la caméra.
6. Récupération : 0–0,6 s, libérer la nuque et ramener la paume gauche vers le terrain ; à 1,2 s, le bras gauche supporte réellement la remontée. À 2,4 s, le poids se transfère ; à 3 s, l’assise est établie ; après 3,3 s seulement, la main se libère et le personnage pivote vers Sika. Pas de redressement abdominal rigide accompagné de pieds suspendus.

## Caméra et lisibilité

Vérifier depuis les plans réels des trois prises, avec Tano et Sika, puis avec le panneau du dialogue « Sika… Qu’est-ce que… Tes mains… ». Ne pas livrer uniquement une vue d’atelier. L’action doit se comprendre sans le texte. Ne pas masquer les contacts ratés par un recadrage serré. Un plan de témoin peut servir la narration ; il ne remplace pas la vérification du corps complet.

## Contraintes techniques et livraison

- Fournir un `.blend` de travail, les clips exportés séparément et un manifeste : fichiers, SHA-256, cadence, plages d’images, unités, root motion et repères des contacts.
- Conserver les noms et la hiérarchie du rig ; pas de nouvelle échelle sur le squelette. Vérifier la réimportation dans Godot avant de déclarer la tâche terminée.
- Séparer clairement ce que le clip anime et ce que les correcteurs Godot doivent garder : éviter de superposer deux solutions de bras ou deux déplacements du bassin. Documenter les modificateurs à suspendre pendant chaque segment.
- Livrer une vidéo latérale du corps complet, une vidéo depuis la caméra du jeu, puis des gros plans des appuis à la réception, du contact main/nuque et du relevé. Cadence d’au moins 24 images/s ; indiquer si le rendu est hors temps réel.
- Comparer au candidat avant remplacement. Vérifier aussi les liaisons et surfaces sur les qualités basse et haute. Une distance entre deux os ne prouve pas un contact de peau.
- Tolérance géométrique de contrôle : aucune pénétration durable supérieure à 3 mm dans le terrain ou le crâne ; contact de soutien de la nuque à moins de 8 mm. Ne pas déformer les proportions ou forcer les chevilles pour satisfaire ces seuils.
- Début et fin raccordés aux prises voisines ; passage rapide, sauvegarde/reprise et mouvements réduits doivent conserver leur résultat narratif.

Ce brief n’autorise pas à modifier les scènes canoniques ou à fusionner la branche. La validation finale se fait dans le jeu, après réimport, avec les corps, accessoires, éclairages et interface réels.
