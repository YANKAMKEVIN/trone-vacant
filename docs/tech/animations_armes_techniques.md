# Gestes par arme et technique

Le catalogue possède 225 fiches de mouvement, construites à partir de **25 profils corporels**.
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

## Limites artistiques

La couverture du catalogue ne constitue pas une validation artistique de chaque combinaison.
Les figures encore absentes, les prises d'armes et les modèles d'armes 3D manquants restent
un chantier d'art : certaines frappes se lisent encore avec des mains vides. Les profils
partagés et leurs variantes ne remplacent pas des chorégraphies originales de qualité cinéma.
Les 2D sans planche adaptée restent tributaires de leurs poses actuelles. Aucun téléphone
n'est utilisé pour cette validation, conformément au périmètre demandé.

## Reproduction

`tools/test.sh -f battle_motions,combat_motion_library,motion_sequences,battle_contact,spell_contact,linked_contact`

`godot --path . --fixed-fps 60 --resolution 1170x540 -s tools/capture/capture_mouvements.gd`

L'outil place chaque famille sur son véritable porteur (Kamé, Nafi, Fatou, Awa, Alma,
archer, sanglier), avec trois captures natives autour du contact. Le manifeste conserve
acteur, technique, arme et marqueur. L'arène technique ne représente pas un décor final.
`--techniques=frapper_lance,foudre` permet un sous-ensemble ; `--write-movie` peut enregistrer
la lecture native. Les images échantillonnent 17 cas et ne valident pas visuellement les 225 fiches.
