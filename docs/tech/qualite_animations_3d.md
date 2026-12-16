# Qualité des attaques 3D

Cette passe reste sur la branche Codex et conserve les règles du combat. Elle améliore les
225 fiches avec 35 profils corporels et 19 formes d'armes originales. Il ne s'agit pas de
225 animations indépendantes capturées en studio.

## Corps et rythme

La préparation charge le geste, la frappe accélère jusqu'au marqueur existant et le suivi
prolonge l'effort avant le retour. Ces phases sont des courbes distinctes dans
`mouvements.json` [D] ; le temps du contact, les trois vitesses du jeu et les saisies restent
cohérents. Les poses sont échantillonnées à 30 Hz puis interpolées par le moteur.

Les tirs et les voies gardent leurs hanches et leurs jambes stables. Le corps ne flotte
plus et ne grossit plus pour incanter. L'arc et l'arbalète utilisent des poses à deux bras,
résolues par cinématique inverse analytique lors de la fabrication du clip. Aucune IK des
bras ne tourne par image. Les dagues et les poings alternent les vraies pistes gauche/droite
sur les temps concernés.

Le placement au contact dépend de la portée de l'arme. Un coup suivant repart de la position
atteinte, sans retour instantané à la place initiale. Un pas accompagne l'élan et un retrait
animé rend la garde. Les créatures utilisent leur encombrement réel ; leur petit déplacement
ne reprend plus le grand saut générique. Le poteau d'entraînement fléchit sur sa base.

Tous les clips d'une action sont préparés avant son annonce et avant l'horloge d'un duo.
Cela évite qu'une fabrication synchrone fasse avancer une horloge alors que le corps du
partenaire n'a pas encore pu être évalué. Le cache reste borné à 24 variantes par modèle.

## Prises et projectiles

Les armes sont des maillages originaux à arêtes, manches, ligatures et ferrures, liés aux
mains du squelette. Les formes sont partagées entre les porteurs, adaptées à leur taille,
et regroupées par matière. Les tests plafonnent chaque forme à 2 000 triangles ; les dagues
possèdent une prise par main et certains gardes portent aussi leur bouclier.

L'arc est tenu devant le corps. Une flèche est encochée ; la corde relie les poupées à la
main qui tire et revient au lâcher réel. Le projectile utilise un vrai fût et une pointe.
L'arbalète possède une prise et une trajectoire propres ; le harpon projette sa géométrie,
masque l'exemplaire tenu pendant le vol puis le retrouve au retour. La fronde conserve la
pierre. Aucune nouvelle texture, source externe ou génération payante.

## Silhouettes des tirs et des boucliers (14 décembre)

Les volées ont une visée haute, Tir précis une pose tendue et prolongée. La main de corde
recule au lâcher tandis que la main d’arc garde la cible. Les prises décrivent des positions
de préparation, contact et suivi en données [D] ; elles sont résolues à la cuisson du clip.
Les marqueurs des techniques existantes restent inchangés. Un véritable arc est équipé pour
ces techniques, y compris si le combattant ne renseigne pas d’arme logique.

La frappe du bouclier part près du torse et pousse avec la main gauche ; la face est orientée
vers la cible, le grand axe vertical. Les gardes lèvent le bouclier devant le torse. L’arme
principale reste dans la main droite et les prises secondaires ne sont pas dupliquées.
L’équipement de toute l’action est préparé avant son horloge, comme les clips.

Les pistes de bras résolues sont reconstruites avec une interpolation linéaire et des clés
exactes aux phases. Cela corrige les retournements provoqués par deux clés source/IK presque
confondues ; les tests échantillonnent aussi entre les clés sur les vrais modèles.

## Lance : estoc, balayage et garde (14 décembre)

Les variantes de lance utilisent deux mains sur un seul axe de manche : la cible de la main
avant est calculée depuis la prise arrière réellement résolue, et non depuis une deuxième
trajectoire indépendante. Les positions et directions des trois phases sont dans les données
[D]. Estoc horizontal vers la cible, balayage transversal et garde de récupération ont leurs
poses propres. Ces variantes ne remplacent pas le balayage d’une autre arme.

Le retour joue une variante de garde, préparée avant l’action et comptée dans le même cache
borné, plutôt qu’une esquive accroupie générique. Le déplacement conserve une faible levée
[D] ; ce n’est pas encore une locomotion à pieds verrouillés au sol. Les prises sont validées
sur les squelettes de Kamé enfant et adulte pendant tout le clip, et l’axe de l’estoc est
contrôlé dans le repère réel de l’arène. Les marqueurs restent inchangés.
Le rendu CI inclut un film séparé de Kamé enfant (`lance-enfant.mp4`), en plus du
film adulte. La passe de lance est reprise sur `main` (`92502f15`) dans
`codex/lance-kame-deux-mains` ; la PR #202 décrit le lot précédent.

## Couverture et limites

Le passage automatique exécute les 225 fiches. **202 disposent d'un porteur réel ou d'un
objet articulé ; 23 sont éprouvées sur un banc de squelette explicitement identifié.**
Ces 23 cas ont encore une figure ou une affectation à fournir : l'outil ne les présente pas
comme des personnages achevés. Le rapport `build/qualite_catalogue.json` les énumère.
Les poses peintes de l'application 2D ne sont pas remplacées par ces armes.

La qualité artistique reste jugée sur des images en mouvement : silhouettes, prise, contact,
retour et lisibilité dans le plan. Une couverture de données et un test vert ne constituent
pas, à eux seuls, une validation esthétique de toutes les combinaisons.

## Actualisation du routage après raccord des figures (16 décembre)

Recalcul `tools/audit/catalogue_mouvements.py` sur les profils corrigés : **213 fiches
affectées à un personnage/objet réel, 12 encore sur banc**, total 225. Le relevé précédent
202/23 ci-dessus décrit la passe du 14 décembre. Les onze fiches qui quittent le banc
concernent Ndèye, Tano, leurs exercices et Coumba. Il s'agit d'une affectation statique,
pas de onze nouvelles animations originales ni d'une revue native de toutes ces actions.
Les vrais modèles et leur squelette sont couverts par la régression des profils ; la
qualité artistique des gestes reste à revoir en mouvement.

## Validation sans gêner le poste

Les tests locaux utilisent `--headless --audio-driver Dummy` : aucune fenêtre et aucun audio
matériel. `tools/capture_catalogue.sh` joue le catalogue de la même façon, sans prétendre
produire d'images. Le mode `--images` exige Xvfb et ne bascule jamais sur une fenêtre native.

La CI produit les 675 images du catalogue sous écran virtuel, plus un film natif sans piste
audio. Les cas du banc sont identifiés dans le manifeste. La suite globale, les contrôles du
dépôt, l'APK et les résultats CI sont consignés dans la
[PR #202](https://github.com/YANKAMKEVIN/trone-vacant/pull/202).
Aucune fusion ni validation téléphone n'est effectuée.

## Prochain lot du plan qualité — brief précis du garde (16 décembre)

**Brief prêt pour Claude/Blender, pas envoyé et pas encore produit.** Après le pilote de
Kamé, le garde doit rendre une attaque ennemie, une défense et un impact convaincants.
L'estoc et la Taillade du garde doivent aussi être distinguables sans particules ni son.

### Source technique vérifiée

- Modèle : `assets/personnages/garde_essomba/garde_essomba.glb`, SHA256
  `b3f11e15f7d826f0c471a21f636a62c0060b066f0b699e32363602dc0df36a47`.
- GLB actuel : **52 articulations**, un maillage, clips `course`, `marche`, `parler`, `repos`.
  Conserver noms, parents, matrices de repos et liaison de peau de toutes les articulations.
- Os des prises : `mixamorig_RightHand`, `mixamorig_LeftHand`. Le rig comprend les trois
  phalanges des pouces, index, majeurs, annulaires et auriculaires des deux mains : les
  animer réellement ; ne pas reproduire la limite de doigts rigides du pilote Kamé.
- Référence Godot : `data/personnages/modeles.json`, fiche `garde_essomba`, taille 1,75 m,
  `yaw_offset_deg=180`. Conserver l'orientation native du GLB ; ne pas appliquer une seconde
  rotation pour « corriger » ce décalage d'import.
- Arme réelle : lance du jeu, longueur 1,85 m, rayon du manche 0,021 m, fer 0,32 m ;
  `data/personnages/armes_combat.json`, `armes.lance`. Monter un accessoire de référence
  identique dans Blender, distinct du corps ; ne pas le souder au personnage.

### Quatre clips à livrer

| Nom d'export demandé | Usage existant | Repère à conserver à vitesse ×1 | Résultat visible recherché |
|---|---|---|---|
| `garde_lance_estoc` | `frapper_garde`, profil lance à deux mains | contact à **0,60 s** | Préparation identifiable, poussée du pied arrière, pointe vers le torse, extension puis reprise de garde |
| `garde_lance_taillade` | `taillade`, arme toujours la lance du garde | contact à **0,70 s** | Taille oblique avec le fer de la lance ; trajectoire et silhouette distinctes de l'estoc, pas un sabre imaginaire |
| `garde_lance_parade` | `parade` | maximum de protection à **0,20 s** | Manche interposé, coudes souples, poids reçu dans les appuis, dégagement du visage avant récupération |
| `garde_impact_torse` | `coup_recu` | réponse visible à **0,10 s** après départ du clip | Torse et épaules reçoivent le coup ; pied amortit si nécessaire ; tête suit avec retard, sans grand mouvement de racine |

Ces repères sont ceux des données présentes, pas des durées totales imposées. Proposer
une durée totale et une récupération justifiées pour chaque clip, suffisamment longues
pour rendre le poids ; les consigner avant intégration. Codex garde les règles, timings de
saisie et dégâts. Ne pas produire un nouveau signal de défense incompatible avec le contact.

### Consignes de mouvement et d'identité

1. Garder visage, proportions, tenue, textures et identité du garde existant. Ce lot porte
   sur le mouvement ; aucun remplacement esthétique du personnage sans avant/après séparé.
2. Donner une garde sobre de soldat entraîné. Le geste doit paraître plus lourd et discipliné
   que celui de Kamé enfant, sans le transformer en colosse ni ajouter une acrobatie.
3. Montrer anticipation, accélération, contact, suivi et récupération comme des phases
   continues. Le buste ne se déplace pas seul devant des jambes immobiles ; les appuis
   transmettent l'effort. Pas de pieds qui pivotent à plat en glissant sur le sol.
4. Pendant les actions à deux mains, centres de prise sur le même manche. Pouces en opposition,
   phalanges autour du bois, poignets qui prolongent les avant-bras. Mesurer les distances
   main/manche en plus de regarder les gros plans : deux points proches ne prouvent pas une
   bonne prise si le bois traverse la paume ou les doigts.
5. Racine fixe pendant le clip. L'approche et le retrait dans l'arène restent gérés par Godot ;
   le déplacement du bassin et les pas internes au geste sont conservés et mesurés. Pas de
   remise à zéro instantanée du corps en fin d'animation.
6. Pour l'impact, ne pas rejouer le clip d'attaque à l'envers. Prévoir un retour court et crédible
   vers la garde ; ne pas déplacer la cible au point qu'elle traverse son voisin de rang.
7. Évaluer sans effets, sans son, à vitesse normale puis au ralenti, avec le même sol et la
   même caméra. Les particules de Godot seront réintroduites après validation du corps.

### Livraison attendue et partage des responsabilités

- Nouveau fichier d'animation proposé :
  `assets/personnages/garde_essomba/garde_combat.glb`. Le modèle actif original reste intact.
  Les quatre noms de clip ci-dessus sont un contrat de livraison proposé, pas des ressources
  déjà chargées par le jeu. Ne pas modifier le `garde_essomba.glb` de départ pour les intégrer.
- Sources `.blend` et scripts d'export reproductibles ; manifeste dans
  `art/animation/garde_reference/` avec version source, squelette, noms/durées, repères,
  prises droite/gauche, distance de la pointe au contact, déplacements des pieds et racine.
  Distinguer distance à la **pointe** et distance au milieu du fer, erreur de mesure du pilote.
- Planches : garde, préparation, contact, suivi, récupération en face/profil/trois-quarts ;
  gros plans des deux mains et des deux pieds aux moments critiques. Comparatif avant/après
  muet, même cadrage, mêmes vitesses. Indiquer clairement les poses ou contacts non résolus.
- Contrôle après réimport Godot : 52 articulations, mêmes noms/parents/repos, pas de piste
  cassée, contacts aux temps convenus, maillage et matériaux de départ inchangés. Un export
  Blender réussi seul ne suffit pas.
- **Codex doit encore étendre l'intégration.** Le pilote original est actuellement centré
  sur `KameModel` ; le garde utilise `CharacterModel`. Il faudra raccorder les bibliothèques,
  prises, garde et réactions sans superposer les corrections procédurales, puis vérifier
  rang arrière, interruption, chute, vitesses ×1/×1,5/×2 et mouvements réduits. Ne pas prétendre
  que déposer le GLB suffira à l'activer. Aucun coût de dégâts ni règle de sélection changé.

Le lot est validé lorsque les deux attaques se reconnaissent en silhouette, la parade protège
réellement, l'impact paraît reçu et les transitions restent crédibles dans la caméra du jeu.
Les seuils techniques sont nécessaires ; ils ne remplacent pas la revue artistique du film.
