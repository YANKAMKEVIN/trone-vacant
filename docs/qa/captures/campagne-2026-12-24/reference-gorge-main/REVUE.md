# Main d’appui de Ndèye — la peau, pas seulement le repère

Le contact mathématique de la paume passait les anciens tests, tandis que des doigts traversaient le terrain de près de 5 cm. La mesure indépendante reconstruit les sommets skinnés après les modificateurs ; son repère est vérifié au repos (erreur maximale 0,095 mm).

Repère d’appui mesuré sur le GLB existant, sans changer le modèle : paume et quatre doigts étendus, puis ouverture modérée du pouce pondérée par le contact. Le plan ajusté sur la paume seule, puis celui des seules jointures, ont été rejetés. Le pouce n’est pas utilisé dans l’ajustement des quatre doigts ; il reste inclus dans le contrôle de toute la peau. Aucun os ou doigt inventé.

La main se pose plus à plat au lieu de terminer en griffe dans le sol. Le gros plan est **une caméra de diagnostic distincte du jeu**, avec œil et cible identiques avant/après ; il ne valide pas la composition jouée. `camera-jeu-*` et le film du Soin emploient la vraie caméra. Premier diagnostic mal placé dans le corps écarté ; aucune retouche d’image. Fenêtres minimisées, Dummy, MP4 sans audio.

Reproduction de la proposition :

```sh
python3 tools/qa/calibrate_ndeye_support.py docs/qa/captures/campagne-2026-12-24/reference-gorge-main/source-surface.json --pouce-deg 35
```

Cette sortie ne valide pas à elle seule une main : contrôle de toute la peau, relevé, mouvements réduits, libération et revue du mouvement restent nécessaires. Matières, rigidité du vêtement, tête et talons de Ndèye ne sont pas déclarés finis. Les ressources d’Akissi et du châle de Ngono restent ouvertes.

## Parcours continu du commit livré

Source figée **6b4a7e1d**, 13 227 fichiers contrôlés après le parcours, zéro dérive. Même vraie sauvegarde QA de fin C2 que 8439758c : **1 795,18 s bot / 117,62 s réelles**, session valide, sauvegarde finale strictement identique, play_time inclus. Enveloppes et reconstruction GameState valides sans différence. Sept textures GPU signalées à la fermeture native.

Film de 648 images à 24 i/s, sans audio, caméra du jeu ; enregistrement arrêté au premier choix, parcours C3 poursuivi jusqu’au bout sans capture. Revue supplémentaire de 7,5 / 8,5 / 9,5 / 10,5 s : appui conservé et relevé raccordé. La tête reste haute, le vêtement rigide et les mains de Tano restent en suspension : le contrôle de cette seule main ne clôt pas la scène. `continuite-6b4.json` détaille les mesures et leurs limites.
