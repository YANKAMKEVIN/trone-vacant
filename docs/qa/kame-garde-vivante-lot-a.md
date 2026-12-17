# Réception de la garde vivante — lot A

Source : branche [`claude/kame-garde-vivante`](https://github.com/YANKAMKEVIN/trone-vacant/tree/claude/kame-garde-vivante),
révision `7a5f44ae`, livraison `dc617376`. Premier clip seulement :
`kame_garde_frapper`, 3,20 s, prise poing. Gardes Percée/Balayage et transferts
d'avance/retrait attendent la revue de ce lot. **Lot A intégré dans le jeu sur la branche Codex, sans fusion.**

Relecture Codex du GLB livré avec le vérificateur de Claude dans un projet Godot
4.7.2 isolé, `--headless --audio-driver Dummy`, sans Blender ouvert :

- 34 os contre 34, aucun écart de squelette ; 193 échantillons, avant +Z confirmé.
- Aucune piste d'échelle ou hors squelette ; déplacement net horizontal du bassin nul.
- Boucle : écart de position et d'angle nul. Raccord à l'estoc : 0 m /0,0002°.
- Écart maximal paume–axe du manche : droite 0 m, gauche **0,000023 m**.
- `loop_mode=0` après réimport : mode cyclique à fixer explicitement à l'intégration,
  comme indiqué par la livraison ; sinon le clip finit après 3,20 s.

Résultats bruts dans [`mesures/kame-garde-vivante-lot-a.json`](mesures/kame-garde-vivante-lot-a.json).
Cette exécution réutilise le vérificateur livré, pas une seconde méthode de mesure.
Elle ne revalide pas les mesures de semelles ou d'intrusion calculées dans Blender.

Film Blender livré : 19,20 s, sans piste audio, vues entière et rapprochée relues
par échantillonnage. La variation de bassin est de quelques millimètres verticalement,
1,83 cm vers l'avant ; le mouvement reste très discret dans ces vues. Il faut une
preuve native depuis la caméra de combat pour décider si cette respiration se lit assez.
Le pagne et la géométrie des mains restent ceux du maillage actif ; ce lot ne les corrige pas.
Le manifeste déclare une pénétration de hampe de 4,5 et 5,0 mm déjà présente dans la prise source.

Intégration : bibliothèque séparée, corps actif conservé. La boucle native de 3,20 s
remplace les deux chemins qui figeaient l'image zéro. Les 193 échantillons sont conservés
à l'import ; les gardes Percée/Balayage conservent leur prise propre en attendant B/C.
Le retrait ne rejoue plus cette respiration en OneShot accéléré.

Régression reproduite dans le vrai directeur : fondre l'entrée de l'estoc pendant 80 ms
avec une autre phase de respiration écartait la main gauche de 7,3 mm du manche.
Le clip original contient déjà sa garde et son anticipation : il entre désormais sans
ce fondu supplémentaire ; les animations procédurales gardent leur fondu de 80 ms.
À vitesse normale, un second écart apparaissait en sortie (5,03 mm). La garde masquée
attend maintenant sur la pose commune pendant le clip ; le fondu de sortie est limité
aux dernières 60 ms de récupération. La boucle reprend à vitesse normale ensuite.
Mesure sur la séquence réelle : **1,04 mm maximum à ×1 /0,39 mm à ×2**,
seuil de 5 mm conservé. Boucle encore animée après deux raccords, excursion de buste
≈17,9 mm, racine immobile. La même garde préparée deux fois ne redémarre pas la boucle.

Tests headless/Dummy : **12 tests /679 assertions réussis** (garde vivante, trois
attaques originales, raccord immédiat Frapper → Percée). Les trois attaques sont
maintenant échantillonnées sur toute leur longueur à 60 Hz pour contrôler la prise.
Régression étendue aux deux vitesses : un test /10 assertions réussis sur le vrai directeur.
Les 193 échantillons par piste sont désormais exigés par le test d'import.
Preuve native finale et revue du duel terminées : [bilan détaillé](duel-kame-garde-3d.md),
30 PNG et film brut muet de 36,60 s conservés. Le mouvement reste discret au plan large ;
les limites du maillage et les lots B/C restent ouverts.
