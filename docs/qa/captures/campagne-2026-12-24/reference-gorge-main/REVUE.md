# Main d’appui de Ndèye — la peau, pas seulement le repère

Le contact mathématique de la paume passait les anciens tests, tandis que des doigts traversaient le terrain de près de 5 cm. La mesure indépendante reconstruit les sommets skinnés après les modificateurs ; son repère est vérifié au repos (erreur maximale 0,095 mm).

Repère d’appui mesuré sur le GLB existant, sans changer le modèle : paume et quatre doigts étendus, puis ouverture modérée du pouce pondérée par le contact. Le plan ajusté sur la paume seule, puis celui des seules jointures, ont été rejetés. Le pouce n’est pas utilisé dans l’ajustement des quatre doigts ; il reste inclus dans le contrôle de toute la peau. Aucun os ou doigt inventé.

La main se pose plus à plat au lieu de terminer en griffe dans le sol. Le gros plan est **une caméra de diagnostic distincte du jeu**, avec œil et cible identiques avant/après ; il ne valide pas la composition jouée. `camera-jeu-*` et le film du Soin emploient la vraie caméra. Premier diagnostic mal placé dans le corps écarté ; aucune retouche d’image. Fenêtres minimisées, Dummy, MP4 sans audio.

Reproduction de la proposition :

```sh
python3 tools/qa/calibrate_ndeye_support.py docs/qa/captures/campagne-2026-12-24/reference-gorge-main/source-surface.json --pouce-deg 35
```

Cette sortie ne valide pas à elle seule une main : contrôle de toute la peau, relevé, mouvements réduits, libération et revue du mouvement restent nécessaires. Matières, rigidité du vêtement, tête et talons de Ndèye ne sont pas déclarés finis. Les ressources d’Akissi et du châle de Ngono restent ouvertes.
