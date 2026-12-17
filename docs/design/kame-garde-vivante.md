# Demande à transmettre à Claude — garde vivante de Kamé

17 décembre 2026. Brief de production et contrat proposé d'intégration ; aucun nouveau
clip n'est encore livré ou activé. Les valeurs [D] sont des réglages de départ artistiques.

## Mission et point de départ

Produis dans Blender une garde vivante de **Kamé enfant, 12 ans, 1,35 m**, pour le duel
à la lance contre un garde. Il doit respirer, soutenir son arme et transférer son poids
avec intention. Les mains doivent rester liées à la lance ; le personnage ne doit ni
piétiner ni osciller comme un pantin. Garde son identité, son costume et ses proportions.

Pars de `codex/kame-garde-approche`, code de référence `d14c6212`, PR #339 non fusionnée.
Travaille sur une branche candidate `claude/kame-garde-vivante`, sans fusion. Note ton
commit de départ dans la livraison. Le `main` de référence est `9fc7ec4c`, mais il ne
contient pas encore les correctifs d'approche de cette PR.

À ouvrir avant d'animer :

- `assets/personnages/kame/kame.glb` : maillage réellement affiché par le jeu.
- `assets/personnages/kame/kame_lance.glb` : trois attaques de référence.
- `art/animation/kame_lance/kame_lance_travail.blend` : atelier existant et contrôleurs.
- `tools/animation/kame_lance/{rig.py,poses.py,cuisson.py,controle.py,prises.json}`.
- `tools/animation/kame_estoc/README.md` : limites du rig et de l'estoc.
- `art/animation/kame_lance/retours_codex.md` : revue native et limites restantes.

Empreintes SHA-256 des sources à préserver pour ce lot :

| Source | SHA-256 |
|---|---|
| `kame.glb` | `79c2b0d252409057727aa9f8eafbd806d8adb0f2c834a13c2ede6410774934b9` |
| `kame_lance.glb` | `39817126be439d018a763d7c6b0f5462497ce2a15c945c1f141184c2c5467192` |

## Ordre de fabrication

**A — Référence d'abord.** Livre une seule boucle `kame_garde_frapper`, avec ses mesures
et ses preuves. Codex la contrôlera sur le personnage du jeu avant d'étendre le lot.
Une boucle mathématiquement correcte mais visuellement figée n'est pas acceptée.

**B — Gardes suivantes.** Décline la qualité obtenue pour Percée et Balayage, en gardant
leurs prises et leurs poses d'entrée propres. Ne remplace pas simplement le nom de l'action.

**C — Transferts pendant les pas.** Livre les cycles d'avance et de retrait suivants.
Ils apporteront le travail du bassin, du buste et des épaules pendant les appuis Godot.
Chaque lot se livre séparément avec un état explicite ; un lot A ne vaut pas livraison des neuf clips.

| Lot | Clip proposé | Durée source [D] | Prise | Usage |
|---|---|---:|---|---|
| A | `kame_garde_frapper` | 3,20 s | poing | Attente armée |
| B | `kame_garde_percee` | 3,20 s | creux | Attente armée |
| B | `kame_garde_balayage` | 3,20 s | creux | Attente armée |
| C | `kame_avance_frapper` | 1,00 s | poing | Un cycle de deux appuis |
| C | `kame_retrait_frapper` | 1,00 s | poing | Un cycle de deux appuis |
| C | `kame_avance_percee` | 1,00 s | creux | Un cycle de deux appuis |
| C | `kame_retrait_percee` | 1,00 s | creux | Un cycle de deux appuis |
| C | `kame_avance_balayage` | 1,00 s | creux | Un cycle de deux appuis |
| C | `kame_retrait_balayage` | 1,00 s | creux | Un cycle de deux appuis |

## Direction artistique de la garde

Commence par la pose à t=0 de l'attaque correspondante, puis construis le mouvement autour
d'elle. Première et dernière poses rejoignent cette référence pour permettre l'entrée en
attaque. Les durées et contacts des attaques restent : Frapper 1,55/0,60 s ; Percée
1,55/0,60 s ; Balayage 1,40/0,67 s. Leurs pistes ne sont pas modifiées dans ce lot.

Pour la garde de 3,20 s, pose des intentions à 0 / 0,80 / 1,60 / 2,40 / 3,20 s [D] :
préparation neutre, inspiration discrète, installation du poids, expiration, raccord.
Travaille les décalages entre bassin, sternum et épaules ; évite de donner la même sinusoïde
à tout le squelette. Regard vers le garde, nuque disponible, coudes souples, arme soutenue.

Enveloppes de départ [D], mesurées autour de la garde de référence :

- Bassin : excursion verticale totale ≤ 8 mm, latérale ≤ 12 mm ; pas de translation de racine.
- Sternum : excursion verticale totale ≤ 6 mm ; épaules, variation de rotation ≤ 2°.
- Pointe de lance : écart transversal à la position neutre ≤ 20 mm. Elle suit les mains.
- Pieds immobiles dans la garde ; pas de petit pas ajouté pour donner artificiellement de la vie.
- Au moins respiration et transfert d'équilibre doivent se distinguer à vitesse réelle.

Ces plafonds limitent l'agitation, ils ne constituent pas une recette d'animation. Si le
geste reste invisible ou mécanique dans la caméra de combat, reprends la mise en pose.
N'aggrave pas la flexion des poignets de la pose source pour obtenir du mouvement. Signale
une mauvaise pose d'entrée plutôt que de déclarer les poignets corrigés par cette respiration.

## Prise réelle, rig et maillage

Le rig de jeu a 34 os. Conserve noms, parentage, pose de repos, proportions, UV et matériaux.
Seuls pouce et index sont articulés ; les autres doigts sont sculptés. N'annonce pas un
serrage animé des cinq doigts avec ce rig. Une extension de rig est une livraison distincte.

Contrains les **deux mains à un même contrôleur de lance**, puis cuis les os. Le buste et
le bassin bougent sous cette contrainte : animer les mains indépendamment ne convient pas.
Les pôles de coude doivent éviter les inversions et les mains ne doivent pas entrer dans le torse.

Attaches Godot actuelles, repère local de RightHand, mètres / degrés YXZ :

| Prise | Position de la maille | Rotation |
|---|---|---|
| poing, Frapper | `[-0.2141, -0.0198, -0.2763]` | `[0, -52.8958, 102.1187]` |
| creux, Percée/Balayage | `[0.018, 0.052, 0]` | `[0, -90, 90]` |

Référence : `data/personnages/animations_originales.json` et manifeste existant. Les points
de paume sont ceux de `prises.json` : poing `[0.01, 0.06, 0.02]`, creux `[0.018, 0.052, 0]`,
miroir en X pour la main gauche. Ne confonds pas point de paume et transformation de la maille.

Mesure l'écart de chaque point de paume à l'axe du **manche réellement équipé après réimport**,
pas seulement l'écart os/cible IK. Limite de sortie : < 5 mm sur chaque échantillon.
Vérifie aussi visuellement le contact avec les doigts : un point sur un axe ne prouve pas
que la hampe ne traverse pas la chair. Conserve ces deux prises pour ce premier lot.

Rends la référence sur le maillage actif `kame.glb`. L'exporteur existant appelle
`jupe.corriger`, mais le jeu ne prend pas le maillage de `kame_lance.glb` : une amélioration
du pagne dans le seul GLB d'animation serait une preuve trompeuse pour le jeu. Une proposition
de poids de pagne peut être isolée et mesurée séparément ; elle ne remplace pas le corps actif ici.

Mixamo peut servir de référence de rythme si les sources sont disponibles. La banque
versionnée comprend `assets/animations/mixamo/clips_combat.scn` et `clips_exploration.scn`.
Le reciblage direct adulte en T-pose vers cet enfant en A-pose a déjà tordu les articulations :
utilise les contrôleurs de Kamé, conserve la provenance des mouvements et vérifie le résultat réimporté.

## Phases des transferts pendant le déplacement

La durée de 1 s est une unité source ; le moteur la pilotera par la progression des pieds,
pas par une lecture indépendante à une seconde par cycle. Un cycle contient deux appuis :

| Phase | Pied mobile | Pied porteur | Intention du haut du corps |
|---:|---|---|---|
| 0 | Départ du meneur | Suiveur | Préparer la poussée sans verrouiller les bras |
| 0,25 | Meneur en trajet | Suiveur | Accompagner le déplacement du bassin |
| 0,50 | Meneur posé, départ du suiveur | Meneur | Recevoir le poids, garder la pointe maîtrisée |
| 0,75 | Suiveur en trajet | Meneur | Rassembler sans redresser brusquement le torse |
| 1 | Deux appuis retrouvés | Pose raccord | Rejoindre la phase 0 sans saut |

En avance le pied avant mène ; en retrait le pied arrière mène. Livrer leurs identifiants
réels d'os dans le manifeste : le moteur choisit le meneur selon le sens, sans supposer
que LeftFoot mène toujours. Le retrait reste face à l'adversaire et ne se fabrique pas
en lisant l'avance à l'envers.

Le rig de travail peut montrer un déplacement complet pour juger le poids. L'export reste
sur place : racine fixe, aucune translation nette X/Z de Hips sur un cycle. Le manifeste
sépare déplacement de démonstration et petites excursions de bassin exportées.
Le moteur garde la distance réelle, la longueur de pas et les trajectoires des pieds.

## Export et preuves demandées

Livre sous `art/animation/kame_garde_vivante/` : `.blend` avec contrôleurs et actions cuites,
`kame_gardes.glb` candidat, `manifeste.json`, mesures par image, planches et films muets.
Le candidat ne remplace aucun GLB actif. Codex préparera sa destination dans `assets/`
et sa traçabilité dans le registre des droits lors de l'intégration.

Cuisson à 60 images/s : 193 échantillons de 0 à 3,20 s pour une garde, 61 de 0 à 1 s pour
un transfert [D], dernière clé de fermeture comprise. Quaternions continus ; aucune piste
d'échelle, de caméra, de lumière ou de contrôleur de travail. Racine non animée, squelette
inchangé. Vérifie le repère du projet : Godot Y haut, avant du personnage +Z, plutôt que
d'ajouter une rotation corrective arbitraire. La boucle est déclarée dans le manifeste ;
Codex fixera son mode de lecture après réimport, sans compter sur un indicateur glTF implicite.

Le manifeste donne : commit de départ et de livraison, empreintes des sources et du candidat,
versions Blender/Godot, liste des os et comparaison des repos, clip/durée/FPS/prise/lot,
phases et os meneurs, maxima mesurés et image où chaque maximum apparaît.
Tout contrôle non fait doit être indiqué « non mesuré », jamais transformé en succès.

Preuves minimales par lot :

1. Face, profil et trois quarts, corps entier et pieds visibles, au moins trois boucles à ×1.
2. Gros plans paumes/manche, poignets et pieds à 0 / 0,25 / 0,50 / 0,75 du cycle.
3. Avant/après même cadrage et éclairage ; lecture ×1 puis ralenti identifié.
4. Réimport Godot du candidat : noms, durées, repos et prises relus. Un visualiseur isolé
   doit être légendé comme tel ; seule la future capture dans la cour prouvera l'intégration.

Boucle [D] : écart première/dernière pose ≤ 0,5 mm et ≤ 0,5° ; vérifier aussi la continuité
des vitesses pour éviter un arrêt au raccord. Pied porteur : dérive ≤ 2 mm dans le rendu
de référence immobile ; mesurer les semelles ou des marqueurs calibrés, pas une cheville à y=0.
Le corps ne sort pas de son équilibre pour atteindre les mains. Aucune inversion de coude
ou de genou, aucun passage du manche dans le torse, aucune correction masquée par les effets.

Commandes de travail silencieuses : Blender `-b --factory-startup --threads 2 -noaudio` ;
Godot `--headless --audio-driver Dummy` pour les contrôles. Les images natives sont faites
sur Xvfb distant, avec audio Dummy, puis vidéo sans piste audio. Pas de fenêtre sur le Mac,
pas de validation sur téléphone. Toute génération payante est chiffrée avant lancement.

## Contrat d'intégration — travail de Codex après livraison

**Le dépôt actuel ne lit pas encore ces boucles.** `BattleGuardPose.prepare` et la branche
garde de `AuthoredCombatClips.prepare` suppriment toutes les clés après la première.
Ajouter le GLB sans modifier ce chemin laisserait le personnage figé.

Codex ajoutera une source de gardes animées distincte des anciennes poses de retour :

- Mapping en données technique → prise → clip, avec repli actuel pour les clips absents,
  Kamé adulte et les cibles hors pilote. Aucun nom de clip neuf ne vaut activation implicite.
- En attente : boucle complète du lot A/B, respiration en temps réel [D], sans la faire
  accélérer avec la vitesse de combat. Un lot A seul ne change que cette garde disponible.
- En déplacement, quand C est livré : pose du haut du corps pilotée par la phase de
  `BattleFootwork.gait_phase()` et son meneur. Les bras, mains, spine et Hips doivent rester
  cohérents ; les rotations de jambes de Blender ne concurrencent pas les cibles monde IK.
  Le solveur garde la correction verticale du bassin et le placement des jambes avant les tissus.
- Même progression dans la même image pour pieds et transfert ; ne pas lire l'ancien
  `step_index` comme horloge. La cadence reste 4,5 appuis/s au pic à ×1, soit 2,25 cycles/s.
- L'ancienne animation de retour figée ne doit pas recouvrir la boucle vivante pendant tout
  le retrait. Le retrait, sa rotation finale et l'attente de ses appuis restent entièrement joués.
- L'attaque originale garde priorité et récupération entière. Préparer son entrée neutre
  sans superposer une respiration indépendante aux bras. Conserver l'annulation de l'ancienne
  garde et l'évaluation à temps nul lors d'un changement de prise ; ne pas remettre la phase
  de la boucle à zéro à chaque image.

Tests avant activation : mains sur le vrai manche sur toute la boucle et ses interpolations ;
entrée en frappe depuis 0 / 0,25 / 0,50 / 0,75 ; changement immédiat Frapper → Percée →
Balayage → Frapper ; immobilité des appuis, absence de saut de boucle, clips offensifs et
marqueurs inchangés ; ×1 / ×1,5 / ×2 et mouvements réduits. Un défaut de raccord se corrige
dans les clés ou leur pilotage, sans élargir les tolérances ni masquer la première image.

La preuve finale réutilisera le banc continu du duel sur le **même corps**, avec HUD visible
et une passe sans effets pour lire les mains. Les films de studio ne remplacent pas cette revue.
À la livraison, donne branche, commit, chemins, commandes et résultats réels ; ne fusionne pas.
