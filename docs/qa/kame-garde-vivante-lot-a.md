# Réception de la garde vivante — lot A

Source : branche [`claude/kame-garde-vivante`](https://github.com/YANKAMKEVIN/trone-vacant/tree/claude/kame-garde-vivante),
révision `7a5f44ae`, livraison `dc617376`. Premier clip seulement :
`kame_garde_frapper`, 3,20 s, prise poing. Gardes Percée/Balayage et transferts
d'avance/retrait attendent la revue de ce lot. **Aucune activation dans le jeu ici.**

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

Prochaine intégration : charger la bibliothèque de garde, activer sa boucle, adapter
les deux chemins qui figent actuellement l'image zéro, puis vérifier attente → approche
→ estoc → retour sans saut, sans perte de prise et sans glissement des pieds. Le candidat
est techniquement compatible ; sa qualité finale en combat n'est pas encore validée.
