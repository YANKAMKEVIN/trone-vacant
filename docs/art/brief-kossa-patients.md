# Kossa — intentions et ressources pour affiner les soins

Référence de code : `ed1d15a8`, scène `ch4_03_malade_1`, prises `kossa_mere_ecoute` / `kossa_soin_enfant`. [Film et limites](../qa/captures/campagne-2026-12-24/reprise18-enfant/REVUE.md). Proposition de ressources complémentaires ; aucune modification du canon, de l’équipe, des gains ou de l’âge des jumeaux.

## Sources à conserver

| Rôle | Ressource / taille |
| --- | --- |
| Sika adulte | `assets/personnages/alma_adulte/soin/alma_adulte.glb`, 1,68 m |
| Mère de Kossa | `mere_kossa` : corps Awa, 1,66 m ; peau et UV de sa tenue compatibles |
| Patient | `fils_kossa` : variante générique `enfant_bleu`, 1,10 m, rig Mariam ; ce rôle n’est pas Mariam |
| Support | `assets/decor/interieurs/natte_tissee.glb`, facteur 0,65 ; surface environ 0,81 × 1,52 m, rouleau côté tête |

Une ressource spécifique de patient doit être livrée sous un nouvel identifiant. Ne pas remplacer le modèle canonique de Mariam ni agrandir / rapetisser un adulte pour simuler un enfant.

## Plateau Godot à reproduire

Sol local à 1,30 m. Coordonnées X/Z : enfant `[83.5,70.15]`, yaw 0° ; mère `[82.8,71.2]`, yaw −90° ; Sika à l’issue de l’approche `[84.05,70.55]`, yaw 90°. Natte `[83.5,0,70.1]`, yaw 180° ; la hauteur est relative au sol. Zone de détour : X 82,35–83,95 / Z 69,40–71,70. Le vrai point de départ de Sika varie ; aucune animation ne doit supposer un téléportage au début.

La version actuelle canalise à distance : les mains sont clairement suspendues et des filaments rejoignent le malade. Ce n’est pas un toucher physique raté à dissimuler. Une proposition de soin plus proche peut abaisser les mains vers 20–30 cm du patient par un véritable appui, si les proportions des bras le permettent ; aucun allongement d’os ni pied flottant.

## Intention et livrables d’animation

1. Sika reçoit l’appel, regarde la mère puis le patient ; approche calme, décélération et pieds réellement plantés avant le pouvoir.
2. Bras souples, coudes fléchis, mains ouvertes sans doigts en éventail rigide ; les deux canaux restent distincts et ne masquent ni le visage ni le torse du malade.
3. L’enfant respire faiblement, puis les paupières s’ouvrent et le souffle se calme. Il reste au repos ; pas de redressement brutal ni de retour au clip debout.
4. La mère se penche, attend, puis relâche les épaules et relève les yeux vers Sika. Bras proches du corps, pas de célébration expansive avant la mémoire douloureuse de Ndèye.
5. Sika éteint le pouvoir, retire ses mains et retrouve une garde / station naturelle. Aucun claquement de pose au retour du panneau ou du contrôle.

Livrer des clips séparés ou des marqueurs explicites : `arrivee`, `appuis`, `mains_levees`, `flux_debut`, `patient_reagit`, `flux_fin`, `retrait`, `repos`. Les durées d’approche s’adaptent au parcours : conserver les repères sémantiques pour le raccord, pas une heure absolue unique. Conserver noms d’os, unités, axes, rest pose et UV ; si le rig change, fournir un manifeste et une comparaison avant / après réimport Godot.

## Acceptation visuelle et technique

- Contrôle dans le vrai lieu avec le vrai panneau, aux formats 1170 × 540 et 960 × 540. Préparer une comparaison silencieuse, de l’appel au retour au contrôle, pas seulement un rendu Blender isolé.
- Vérifier les quatre arrivées du test `test_kossa_child_geometry.gd` : pas de traversée du patient ou de sa mère. Appuis stables : glissement du pied planté ≤ 15 mm, pénétration de chaussure ≤ 3 mm, aucun appui flottant de plus de 10 mm.
- La peau / coiffure de l’arrière de la tête doit être soutenue par la natte, sans passer sous le terrain. Référence mesurée actuelle : 26,12 mm au-dessus du sol en fièvre, 22,31 mm au repos ; la surface tissée est proche de ce niveau. Ajuster le support visible si nécessaire, sans cacher un défaut de squelette.
- Visages et mains lisibles sans lumière brûlée. Vérifier l’intention une fois le texte masqué ; un test vert seul ne valide pas le jeu d’acteur.
- `.blend` de travail, `.glb` réimportable, manifeste des changements / droits, captures des contacts / appuis et vidéo native muette. Pas de musique ajoutée au livrable QA.

La sœur malade et le souvenir de Ndèye demandent ensuite leurs propres intentions : ne pas recycler automatiquement la canalisation du fils ni le soin des mains d’Adjo.
