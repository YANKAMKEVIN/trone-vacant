# Kossa — la mère est une adulte

Runtime livré : `c6be6809`. Avant : `1cb6938d`, même première réplique, même caméra, même état QA, Sika adulte. Captures natives construites de 144 images à 24 Hz, fenêtre minimisée dès le démarrage, audio Dummy. Arrêt volontaire avant le soin : ce comparatif ne prouve pas une scène de soin jouée.

![Avant : corps enfant, regard opposé](avant.jpg)
![Après : corps adulte, regard vers Sika](apres.jpg)

Le modèle enfant de Mariam agrandi à 1,66 m est remplacé par le rig adulte existant d’Awa. Texture rizicultrice réutilisée octet pour octet, masque de peau et recette de tenue compatibles ; identité `mere_kossa` et peau acajou conservées. Orientation du personnage raccordée au point d’appel, source et générateur cohérents. Mariam et tous les autres modèles restent inchangés. Limite artistique : tenue partagée avec une figurante, pas encore une mère au visage et au costume uniques. Le fils malade manque toujours à l’image.

## Validation réellement exécutée

- 8 scripts, **54 tests / 4 576 assertions**, 7,468 s, verts : âge indépendant de l’ellipse des héros, clips chargés, UV et tenue cohérents, orientation, protections 2D et autres modèles. [Journal](tests.log).
- Réimport dans une copie isolée : code 0, aucune erreur Godot, 13 839 fichiers sans dérive. Le diagnostic ADB final signale un démon absent, pas une validation Android. [Source](source-import.json), [import](import.log).
- C4 headless complet depuis la vraie sauvegarde QA de fin C3 : **84,367 s**, 94 repères, sans saut, sans erreur moteur, sans dérive des 13 839 fichiers. [Exécution](continuite-execution.json), [validation fonctionnelle](continuite-validation-fonctionnelle.json). Aucun film revendiqué.
- Sauvegarde reconstruite : demi-clé conservée, Sika niveau 13 dans son équipe, Kamé actif dans les Savanes. État identique à la continuité 1185 hors temps de jeu ; le départ possède déjà un delta de temps. [Reconstruction](continuite-sauvegardes-reconstruites.json).
- **2D : ne pas confondre progression et journal propre.** Le contrôle sans rendu atteint la fin et relit 40 sauvegardes mais produit 94 erreurs de matériau ; les mêmes 94 se reproduisent avant cette correction sur 1cb. Le parcours natif avec rendu réel, minimisé et audio Dummy, termine en 36,662 s, sans erreur de matériau ni de script, 13 839 fichiers sans dérive. [Comparaison](2d-comparaison.json), [contrôle natif](2d-natif.json). Rendus rares : aucune conclusion de fluidité humaine.

## Défaut du banc QA découvert

`reference_audit.py` ignorait les lignes génériques `ERROR:` et pouvait donner un résultat vert avec ces erreurs. Elles deviennent bloquantes, tout en conservant le champ distinct de progression réussie. Test de régression : un faux moteur annonçant le succès et une erreur de matériau doit être refusé. **11 tests Python**, 3,651 s, verts. Les rapports historiques ne sont pas réécrits en succès propre.

Le contraste 2D isole un comportement du moteur Dummy sans rendu ; il ne suffit pas à affirmer que son origine interne est corrigée. Les fermetures ObjectDB restent visibles dans les journaux. Aucun 18/20 acquis. Étape suivante : donner à Adjo un véritable geste de soin et une réaction, puis contrôler le raccord et les variantes de lecture.
