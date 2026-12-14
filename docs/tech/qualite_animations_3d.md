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

## Validation sans gêner le poste

Les tests locaux utilisent `--headless --audio-driver Dummy` : aucune fenêtre et aucun audio
matériel. `tools/capture_catalogue.sh` joue le catalogue de la même façon, sans prétendre
produire d'images. Le mode `--images` exige Xvfb et ne bascule jamais sur une fenêtre native.

La CI produit les 675 images du catalogue sous écran virtuel, plus un film natif sans piste
audio. Les cas du banc sont identifiés dans le manifeste. La suite globale, les contrôles du
dépôt, l'APK et les résultats CI sont consignés dans la
[PR #202](https://github.com/YANKAMKEVIN/trone-vacant/pull/202).
Aucune fusion ni validation téléphone n'est effectuée.
