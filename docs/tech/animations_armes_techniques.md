# Gestes par arme et technique

Le catalogue possède 225 fiches de mouvement, construites à partir de **27 profils corporels**.
Ce sont des variantes squelettiques des clips existants, et non 225 animations originales
capturées séparément. Préparation, torsion, contact, bassin, durée et amplitude sont décrits
dans `data/battle/mouvements.json` [D]. Le moteur conserve les clips sources intacts.

## Comportement

- Estocs courts/longs, tailles, revers, montante, balayage et écrasement ont leurs recettes.
  Les alias de bâton, perche, pagaie, couteau, dagues et marteau utilisent leur famille.
- La fronde joue un lancer plutôt que le clip d'arc et projette une pierre mate en arc.
  Le second Double jet reste un lancer avec projectile. Le son de lancer ne reprend pas celui de l’arc.
  Les projectiles quittent la main du squelette ; Vision part du regard, avec repli sur le
  torse pour les corps sans os compatibles.
- Soin, foudre, rempart, voile, lien, vision et appel modulent réellement les pistes du corps.
  Les poses de garde et de commandement peuvent aussi utiliser un clip.
- Les coups suivants choisissent la recette de leur temps. Danse des lames montre quatre
  gestes, tout en conservant trois saisies et une seule résolution de dégâts.
- Les duos utilisent aussi ces recettes ; les contacts des deux corps restent recalés.
- Quadrupèdes, corps en chaîne et ailes reçoivent des ajustements propres à leur squelette.
  Les nuées et corps sans animation compatible gardent leur présentation existante.
- Les planches peintes 2D gardent leurs poses : les recettes passent par leurs marqueurs et
  adaptent leur durée. Aucune nouvelle peinture n'est prétendue.

Les contacts attendent le tween du corps directement : une seconde attente nominale ne doit
pas ajouter une image. Le plan de sort vise entre le lanceur et sa cible, à hauteur du sol
avant l'élévation du regard par la caméra, pour garder le lanceur visible.

## Coût et repli

Les variantes sont fabriquées sur les clips déjà retargetés de chaque modèle. Trois gestes
usuels au plus sont préparés à la construction du combat [D]. Un cache de 24 variantes par
modèle [D] protège le clip actif lors des évictions. Aucun nouvel asset externe, téléchargement
ou changement de licence. Si un clip manque, le moteur conserve son repli existant.

## Passe de qualité 3D

Les armes portées, l’archerie à deux bras, les appuis, le rythme et le placement ont été
repris dans [Qualité des attaques 3D](qualite_animations_3d.md). Le bilan ci-dessous conserve
la validation du premier lot ; la PR porte les résultats de la passe courante.

## Limites artistiques du premier lot

La couverture du catalogue ne constitue pas une validation artistique de chaque combinaison.
Les figures encore absentes, les prises d'armes et les modèles d'armes 3D manquants restent
un chantier d'art : certaines frappes se lisent encore avec des mains vides. Les profils
partagés et leurs variantes ne remplacent pas des chorégraphies originales de qualité cinéma.
Les 2D sans planche adaptée restent tributaires de leurs poses actuelles. Aucun téléphone
n'est utilisé pour cette validation, conformément au périmètre demandé.

## Reproduction

### Duel de la cour — déplacement et garde (18 décembre)

`BattleBurstTravel` garde les bras du clip original et ne corrige que le déplacement et
les jambes : poussée au sol, vol rasant, puis réception avant l’horloge offensive. Le retour
attend la récupération originale ; raccourcir le trajet ne signifie pas accélérer l’estoc.
Réglages [D] : `presentation.json`, `duel_lance.deplacement`. Application limitée au duel
humain de Kamé enfant avec ses gestes originaux et au coup de lance du garde ; les autres
présentations conservent leurs replis. Le garde reçoit aussi un repos d’arme local à son
corps, sans réécrire les clips d’exploration partagés.

Comparer le temps jusqu’au contact **et** le cycle complet : un bon impact peut être noyé
dans une longue approche ou un long retrait. Contrôler les deux mains sur le vrai manche,
les vrais pieds en vol/réception, l’absence de dérive finale et l’attente avant le tour
suivant. Revoir enfin un film jusqu’à la chute, pas uniquement des poses de contact.
[Mesures et revue](../qa/cour-ekondo-duel-en-action.md). Tests locaux headless/Dummy,
captures uniquement Xvfb/Dummy distant lorsqu’aucune fenêtre ni son ne sont autorisés.

`tools/test.sh -f battle_motions,combat_motion_library,motion_sequences,battle_contact,spell_contact,linked_contact`

`godot --path . --fixed-fps 60 --resolution 1170x540 -s tools/capture/capture_mouvements.gd`

L'outil place chaque famille sur son véritable porteur (Kamé, Nafi, Fatou, Awa, Alma,
archer, sanglier), avec trois captures natives autour du contact. Le manifeste conserve
acteur, technique, arme et marqueur. L'arène technique ne représente pas un décor final.
`--techniques=frapper_lance,foudre` permet un sous-ensemble ; `--write-movie` peut enregistrer
la lecture native. Les images échantillonnent 17 cas et ne valident pas visuellement les 225 fiches.

![Gestes d'armes — trois phases natives](captures/gestes_armes.png)

![Soutiens, créature et duo — trois phases natives](captures/gestes_soutiens.png)


## Validation du 13 décembre 2026

- Suite complète : **1 702/1 702 tests**, **128 924 assertions**, 728,991 s.
- 32 tests de gestes/contact ciblés (4 453 assertions), dont les contacts à 30 i/s ;
  22 tests de séquences, émission et mise en scène après les finitions (3 276 assertions).
- Bots chapitre 1 et palais réussis, sauvegarde relue ; taille, données, budget, personnages,
  traductions et version cohérents. Import sans erreur de script.
- 51 images natives Metal relues (17 cas), vidéo native de six cas ; élan/contact/récupération.
- APK reconstruit, contenu des nouveaux scripts et catalogue présent, intégrité ZIP et
  exclusion du profil de test vérifiées. SHA-256 :
  `9b8bea97225f059e4837ab669b7a43b8372f89231cb7afe565707a4707da5158`.
- Les avertissements d'orphelins/ressources à la fermeture de Godot subsistent ; aucun nouvel
  asset externe ni validation téléphone. La CI de la tête publiée est suivie séparément.

La suite a été suivie d'un rangement de lignes longues sans changement de comportement ;
les cinq régressions de séquence/émission ont été rejouées sur ces fichiers.
