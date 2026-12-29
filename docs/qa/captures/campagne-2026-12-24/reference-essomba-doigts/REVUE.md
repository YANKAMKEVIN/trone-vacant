# Essomba — fermeture des yeux et retrait d’Akissi

## Défauts corrigés et contrôles

L’ancienne main ne permettait pas un contact indépendant de deux doigts. Régression avant dérivé : **1/5 tests, 137/157 assertions**, 19,029 s. Après dérivé, le mode joué conservait encore 31 / 40 mm de distance ; passage rapide, mouvements réduits et reprise étaient meilleurs. Cause réelle : phase variable du repos, corrigée avec `repos_fixe.akissi=0` sur les deux prises. Contrôle exhaustif : **5 tests / 157 assertions**, 64,116 s, vert ; pulpes à **4,08 / 3,35 mm**, talon de paume à **17,29 mm**, pénétration locale minimale **−2,913 mm** pour les quatre modes.

La recherche de plus proche triangle a été accélérée dans les outils QA seulement. Trois tests / 363 assertions la comparent à la recherche exhaustive sur 180 requêtes courbes / dégénérées, égalités et entrée vide. Ensemble geste + arbre : **8 tests / 520 assertions**, 7,532 s, mêmes mesures physiques. Les pulpes et os n’ont pas changé lors de la fermeture des deux petits trous du poignet.

La revue de mouvement a révélé des défauts que le tableau tenu ne montrait pas : chaussures à −32 mm pendant l’approche et main jusqu’à −26 mm dans le visage au retrait. La main est maintenant dégagée avant le relâchement des doigts ; une enveloppe verticale opt-in mesure 16 vrais points de chaussure. Contrôle final sur **81 instants / 877 assertions**, 22,744 s, vert, avec sonde indépendante du mesh complet. L’état hérité des yeux reste à 0,2 jusqu’au contact puis se ferme progressivement ; le premier test qui attendait zéro avait une mauvaise attente, ce n’était pas un défaut du jeu.

Le modèle livré et les outils sont documentés dans `art/animation/akissi_mains/LIVRAISON.md`. `integrite.json` vérifie le corps préservé, l’atlas et le raccord fermé ; aucune texture nouvelle. Les archives `avant.log`, `cible-exhaustive.log`, `cible-arbre.log`, `mouvement-81.log` identifient les contrôles réellement passés.

## Revue native

Film cible : **472 images / 19,667 s / 960 × 540**, pilote Dummy, fenêtre minimisée dès sa création, profil QA isolé. Vidéo muette : `/private/tmp/essomba-reference-final.mp4`. Revue à 0,5 s sur la totalité, plus images natives aux contacts et au retrait. Départ / témoins 0–5,4 s ; répliques réelles 5,4–12,8 s ; approche / agenouillement 12,8–14,8 s ; doigts / fermeture 14,8–16,4 s ; retrait / recueillement 16,4–19,667 s. Le geste se déroule sans texte : sa compréhension n’est pas portée par une phrase affichée.

Le plan latéral permet de distinguer les doigts et le visage, le retrait quitte le visage avant de revenir aux genoux ; le plan commun conserve Kamé, Akissi et le corps. Sept textures GPU sont signalées à la fermeture de cette capture, comme dans la référence précédente ; ce défaut de nettoyage n’est pas déclaré corrigé. Les silhouettes restent stylisées, le coude paraît encore anguleux et le grain de peau reste limité. Aucune conclusion de fluidité humaine tirée d’un enregistrement construit à cadence fixe. La capture cible seule ne remplace pas le parcours continu figé par commit, consigné séparément après son exécution.
