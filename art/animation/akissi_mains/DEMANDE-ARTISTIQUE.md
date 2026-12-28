# Akissi — main délicate et lisible pour fermer les yeux d’Essomba

## Objectif prioritaire

Améliorer la ressource de la **main gauche d’Akissi** dans `essomba_yeux_fermes`, puis son retrait dans `essomba_recueillement`. Sans texte, on doit voir un geste doux sur les paupières ; la main ne doit pas évoquer un poing posé sur le nez. Le contact atteint déjà le visage et se retire correctement : ne pas déplacer les corps ou changer la caméra pour cacher la main.

## Sources et constat vérifié

- Branche de référence : `codex/kelenga-arrivee-tribut`, code du regard `3f9c22e5`. Dernier main examiné : `c1c889a6` ; le GLB d’Akissi est identique sur les deux, blob `3dbb19ff8a177aa27ad2caec03233d575af29edc`.
- Modèle : `assets/personnages/akissi/akissi.glb`, entrée `akissi` de `data/personnages/modeles.json`, taille finale **1,72 m**, `yaw_offset_deg:180`, clips `repos`, `marche`, `parler`.
- Robe rouge et noire, coiffure, visage, âge, peau, bijoux et identité actuels à conserver. Ne pas remplacer Akissi par un autre personnage ou une nouvelle interprétation.
- Inventaire réel après import Godot : chaînes gauches **Thumb et Index seulement**. Middle / Ring / Pinky ne sont pas disponibles pour diriger séparément ces doigts. Voir `mesures-actuelles.json`.
- Hypothèse d’une erreur de rotation au repos examinée et non reproduite : 1 test / 12 assertions passent sur Akissi, Alma et Essomba. Ne pas « corriger » les rotations de contact qui fonctionnent déjà. Ce contrôle mathématique ne prouve pas qu’une main est artistiquement aboutie.
- `main-contact-actuelle.jpg` et `main-retrait-actuelle.jpg` sont des natifs du jeu, avec le vrai panneau, sans retouche. Le banc est construit ; ce ne sont pas des images promotionnelles.

## Travail demandé dans Blender

1. Produire un modèle dérivé dédié, dans ce dossier ou un sous-dossier de livraison. **Ne pas écraser le GLB partagé avant revue et intégration.** Garder le squelette du corps, les noms d’os existants et les clips compatibles.
2. Examiner le maillage, la topologie et les poids actuels de la main gauche. Séparer / retopologiser les doigts si nécessaire : ajouter des os sans déformation réelle du maillage ne suffit pas.
3. Donner aux quatre doigts et au pouce une silhouette adulte fine, une paume légèrement creuse et une attache de pouce crédible. Préserver les proportions du personnage ; mesurer le maillage à la taille Godot finale, pas seulement la distance entre deux os dont l’origine peut être dans la paume.
4. Fournir des chaînes Mixamo compatibles `LeftHandThumb1..3`, `LeftHandIndex1..3`, `LeftHandMiddle1..3`, `LeftHandRing1..3`, `LeftHandPinky1..3`, avec de vraies longueurs et des poids contrôlés par doigt. Les terminaisons supplémentaires peuvent rester. Éviter les articulations confondues ou un Index1 placé exactement au même point que Hand.
5. Vérifier la déformation de la commissure du pouce, des phalanges, du poignet et du raccord avec l’avant-bras. Pas de doigts soudés qui se séparent en déchirant la texture, de pointes, de peau étirée ou de manche qui pénètre la paume.
6. Conserver les couleurs / UV / matériaux du reste du corps. Toute texture nouvelle est propre à ce dérivé. Ne pas rendre la paume orange, blanche ou brillante pour la détacher artificiellement du visage.
7. Restituer les repères de surface de paume : centre, normale et direction des doigts dans le repère de Hand. Signaler toute variation de géométrie qui exige une recalibration de `data/personnages/mains.json`. Ne pas retoucher les données de contact pour masquer un défaut de skinning.
8. Première livraison : main gauche dans les scènes ci-dessous. La main droite peut suivre ensuite ; ne pas étendre le chantier aux autres personnages sans livrer ce prototype.

## Épreuve obligatoire dans le vrai Godot

Scènes dans `data/recit/interpretation_3d.json` : `essomba_dernier_souffle`, `essomba_yeux_fermes`, `essomba_recueillement`. Utiliser les vrais personnages, la vraie caméra et le panneau ; une main isolée dans un éclairage de studio ne valide pas ce travail.

Le contact actuel est `contacts.akissi.Left` : acteur `essomba`, os `Head`, décalage `[0.12,0,-0.025]`, `paume_surface:true`, normale `[0,1,0]`, `doigts_etendus:true`. Passer par le runtime pour interpréter les repères ; ne pas les convertir au hasard en coordonnées Blender.

Vérifier approche, paume au visage, fermeture des paupières, maintien sous la réplique, retrait et immobilité. Contrôler aussi passage rapide, mouvements réduits et reprise d’un tableau sauvegardé. Le geste doit rester intelligible sans lire le texte. Les doigts ne pénètrent pas le visage et la paume ne flotte pas ; conserver les tolérances de contact des tests existants.

Après réimport : niveaux haut et bas, mains ouvertes et poses de repos / marche / parole. Respecter le budget de la classe `principal` dans `data/personnages/budget.json` ; fournir le bilan avant / après des triangles, textures et mémoire.

## Livrables et critère de revue

- GLB dérivé, textures propres éventuelles, script reproductible ou fichier Blender, manifeste des os / poids / matériaux / dimensions / clips.
- Natifs avant / après avec même caméra et lumière ; courte vidéo **muette** du geste complet, plus une version dont seul le texte du panneau est masqué dans le jeu.
- Rapport de réimport et des tests réellement exécutés. `GODOT_QA_BIN=/chemin/vers/godot python3 art/animation/akissi_mains/verifier.py` lance le contrôle de repos en headless / Dummy et profil isolé ; il ne remplace ni les tests de scène ni la revue visuelle.
- Branche et PR distinctes, sans fusion ; aucune modification d’histoire, de choix, de récompenses, de statistiques ou du son. Aucun appel de génération payant sans accord explicite de Kevin.

Critère d’acceptation : un spectateur comprend un geste de fermeture des yeux, la main se lit comme une main détendue, le contact reste crédible jusqu’au retrait. Une animation exportée ou des tests verts seuls ne suffisent pas.
