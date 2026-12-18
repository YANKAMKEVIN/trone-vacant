# Journée 3D — duel Kamé adulte–garde

Kevin autorise les dix objectifs dans l’ordre, priorité 1 à 8. Même branche,
commits distincts, sans fusion ; tests headless/Dummy et rendu Xvfb/Dummy distant.

| Objectif | Critère | État |
|---|---|---|
| 1 Référence | Film actuel et trois défauts visibles | Film natif relu, trois défauts ci-dessous |
| 2 Garde adulte | Deux mains, pieds ancrés, attente vivante | Intégré, tests et comparatif natif relus |
| 3 Approche | Poussée, bond bref, réception sans marche/glissement | Intégré, tests ×1/×2 et comparatif natif relus |
| 4 Estoc sans FX | Geste engagé, vraie pointe au bon contact | Trois clips testés, comparatif natif relu |
| 5 Récupération | Fin du clip puis retrait/retour fluide | Intégré, six actions testées et récupération filmée relue |
| 6 Garde touché | Frapper/Percée/Balayage distincts, appui proportionné | Intégré, recul/prise/chute testés et comparatif relu |
| 7 Échange | Riposte annoncée et défense réelle visible de Kamé | Jugement réel testé, banc complet conforme ; film attendu |
| 8 Lecture | Corps/contact/caméra lisibles, menu à droite | Cadrage standard/large et menu testés ; rendu natif attendu |
| 9 Serment | Couronne, éclair et réception plus travaillés | Passe testée et film natif relu, `native_v5` |
| 10 Livraison | Avant/après, captures relues, tests et bilan | À traiter |

## Banc de référence

`tools/capture/capture_duel_adulte.gd`, quatre actions réellement résolues dans la cour,
Kamé adulte (drapeaux après création du lieu), caméra/HUD du jeu, vitesse ×1. Cible à
900 PV dans ce banc pour lire les trois attaques ; ce n’est pas un parcours de campagne.
Sous-classe du banc sans FX ; aucun correctif de pose ou de déplacement appliqué par la
capture. La même référence sera rejouée après correction. Mode complet distinct prévu.
Données : `data/battle/banc_duel_adulte.json`.

Premier contrôle headless : 30,07 s, Frapper contact 3,47 s /cycle 6,43 s ; riposte 2,70 s
/cycle 5,47 s ; Percée 3,47 s /cycle 6,43 s ; Balayage 3,53 s /cycle 6,73 s.
Ce sont des durées de présentation, pas une mesure FPS. Film natif avant relu (run `50287493433`, source `ea5cf25f`, 30,13 s, sans piste audio).
Preuve archivée : `art/animation/duel_adulte/avant/`.

Trois défauts observés : main gauche ouverte hors de la hampe dès l’attente ; approche
étirée en grande fente basse (3–5 s) ; estocs proches et contact sans engagement lisible
de la pointe (5,7 s). La référence est conservée sans correction rétroactive.


## Échange défendable

Le mode complet joue six vraies actions : Frapper, riposte reçue, Percée, riposte esquivée,
Balayage, coup final. Cible 260 PV ; victoire issue de `Battle.perform`, aucun résultat imposé.
`DefenseTurn` ouvre et juge la vraie `DefenseWindow` ; le bot presse esquive à l’impact.
L’adaptateur du seul film recale les horloges de dessin sur MovieWriter pour que le cercle
ne finisse pas pendant le rendu logiciel. `press`, `resolve`, le toucher et son jugement
restent ceux du jeu, testés séparément. Ce film démonstratif ne mesure pas la difficulté humaine.

Le geste propre de parade conserve l’éclat et le ralenti de parade parfaite existants.
Régression dédiée : retour exact, appuis libérés et échelle du temps restaurée.

Les trois gestes passent aussi par `AttackTurn` et sa vraie fenêtre en ×1/×2 : toucher au
contact, un jugement parfait et une seule résolution, dégâts réels, retour exact. Les tests
des fenêtres, partitions et du cadrage/lisibilité 2D restent verts (complément de 28 tests).


## Revue native et correction du plan défensif

Comparatif relu, run `50292494537`, source `7152f82e` : 16,23 s contre 30,13 s ; mêmes dégâts,
19 PNG et film sans audio. Approche accélérée, deux mains et récupération mieux lisibles ;
les gestes restent procéduraux. Le premier complet (`50292537910`) est écarté pour un pied
coupé pendant l’esquive. Deux PNG et manifeste conservés dans `essai_defense/`.
La caméra défensive cadre désormais les pieds et la tête réels, leurs extrêmes de pas et
le FOV de la partition, au lieu de la racine seule. Quatre tests /827 assertions réussis ;
le contrat de preuve refuse désormais un pied hors cadre. Nouvelle capture complète attendue.


Comparatif accepté : `art/animation/duel_adulte/apres/` ; vidéo 16,23 s, run `50292494537`,
artifact `17225024225`, SHA256 vérifié. Revue du film entier, approche/estoc/récupération
Frapper à 5 images/s, contacts/réactions Percée et Balayage à 4 images/s ; 19 PNG relus.
Les grandes fentes et la finition des gestes procéduraux restent des limites artistiques.

Serment accepté dans son périmètre de prototype : `native_v5`, film 11,27 s, run
`50293184538`, source `b0c7f330`, artifact `17226110535`, SHA256 vérifié. Treize PNG,
aperçu entier et plongée/réception à 6 images/s relus ; aucun audio. Couronne plus lisible,
éclairs à halo et absorption plus vive ; mouvement aérien encore discret, finition artistique à poursuivre.

Le même essai montrait un cercle resté à l’ancienne position d’écran après le déplacement
de caméra. `DefenseWindow.current_anchors` recalcule les ancrages au dessin, via un fournisseur
local posé/restauré par `DefenseTurn` pour ce duel. Le contrat natif vérifie son alignement
sur la cible ; les horloges et le jugement ne changent pas. Suite liée : 43 tests /1 032
assertions réussis, avec fenêtres, murs et cadre/lisibilité 2D ; 11 tests Python de preuve.

Le profil d’impact est consommé après lecture : un effet ultérieur hors attaque ne réutilise
pas le pas de la Percée précédente. Régression dédiée avec les impacts et Foudre : 17 tests
/152 assertions réussis. Bilan dédoublonné : 117 tests /5 229 assertions ; 73 tests Python.

Planches `duel_adulte/comparaison.jpg` et `serment_du_ciel/comparaison_couronne.jpg` :
images natives entières, seulement réduites et légendées. Rapport JUnit dédoublonné
dans `duel_adulte/validation/`, avec les suites sources et les limites de validation.

Le rendu `50295922071` confirme les pieds mais révèle la seconde approximation : le cercle
suivait la hauteur nominale au lieu de la tête abaissée. Rejet archivé dans `essai_cercle_tete/`.
Ancrage désormais sur l’os Head réel +12 cm ; test indépendant et contrat comparant le cercle
à la vraie tête, pas à une copie de la hauteur nominale. 21 tests /928 assertions réussis.

La revue exhaustive du passage13,7–14,3s (18images à30i/s) a trouvé un retour caméra trop tôt
malgré l’instantané défensif conforme. Le plan reste maintenant large jusqu’au geste entier.
Chaque image active est observée dans la preuve : plan tour et vrais pieds cadrés (28mesures,
ymax0,792 au contrôle headless). Régressions sur raccord et pied tardif. Essai rejeté conservé
dans `essai_retour_camera/`. Les tests couvrent aussi le cas où l’attaquant tombe.
