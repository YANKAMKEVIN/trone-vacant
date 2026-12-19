# Colosse de fer — remplacer la silhouette 2D par son vrai personnage

Préparation Codex du 16 décembre 2026. **Essais peints hors jeu, aucun raccord appliqué.**
Ce dossier contient une référence officielle, un brief et des candidats dans `candidats/`.
Ils ne constituent ni un nouveau design validé du boss ni une animation 3D. Lecture,
prompts et statut de chaque pose : `candidats/lecture-v1.md`.

## Références et identité obligatoire

- `reference_3d.jpg` : six vues du GLB officiel, rendu Blender en arrière-plan, matériau
  conservé, pose de repos existante. La lumière neutre aide la lecture ; elle ne remplace
  pas la direction artistique du jeu. Corps face/profil/dos complets, trois détails de tête.
- Modèle : `assets/personnages/colosse_fer/colosse_fer.glb`, SHA-256
  `ab4480c70cb6aa7a6d5ac282b6d7f530d6f011d2ecd2d691464d1d26bda9b0e9`.
- Portrait : `assets/ui/portraits/colosse_fer.webp`, SHA-256
  `ae34c8ae900c132d576811a1a8059216f98fae5b6ad2d18bc9fd25da50d9a40f`.
- Style peint : `assets/deux_d/figures/garde_lance.webp` et
  `assets/deux_d/figures/kame_adulte_lance.webp`, pour le trait, les matières et la lisibilité
  à l'échelle de jeu. Ils ne servent pas à changer les proportions du Colosse.
- Source et droits : lot A10 de `docs/droits/registre.md`, image originale Higgsfield puis
  TRELLIS/Mixamo. Cette planche est un rendu dérivé du modèle du dépôt, pas une nouvelle
  génération externe. Aucun service payant ni crédit consommé pour la préparer.

Conserver : énorme torse arrondi, tête étroite enchâssée entre les épaules, grands avant-bras,
cuisses courtes et pieds lourds ; fer sombre martelé, rivets bronze, gravures existantes ;
deux yeux turquoise, fente lumineuse verticale au sternum et motif lumineux étoilé **au dos**.
Hauteur en jeu : **3,20 m**, contre 1,78 m pour Kamé adulte. Aucun humain dans une armure,
aucune peau, arme ajoutée, couronne, cape, nouvelle rune ou transformation de la tête.
Le visage reste un masque de métal : l'intention se lit dans l'axe du corps et les appuis.

## Première livraison : identité avant production des poses

Une figure entière peinte en trois quarts, tournée vers la droite, bras dégagés, pieds
entièrement visibles. Même identité et palette que le modèle ; lumière peinte cohérente
avec les figures existantes. Fond transparent, aucun sol, cercle, texte, particule ni ombre
portée incorporée. Garder les espaces entre doigts, bras et tronc sans trouer le métal.
Livrer le PNG source et une comparaison côte à côte avec la référence officielle.

Ne pas lancer une grande série avant contrôle des proportions, de la tête et du métal.
Toute génération payante éventuelle exige un prix annoncé avant son lancement ; aucun
budget ni nouvel abonnement n'est engagé par ce brief.

## Gestes à produire après stabilisation de l'identité

Le moteur actuel attend six gestes génériques. Ils sont le minimum d'intégration, **pas**
une preuve que toutes les techniques du boss ont une animation distincte.

| Geste actuel | Direction attendue, vers la droite |
|---|---|
| `garde` | Large base, genoux fléchis, poings lourds, torse compréhensible en petite taille |
| `elan` | Le poids passe sur l'appui arrière, bassin et épaule préparent le poing ; aucune main téléportée |
| `frappe` | Poing engagé depuis le corps, appui avant franc, métal rigide ; pas de bras élastique |
| `parade` | Avant-bras en protection, torse verrouillé, silhouette différente de garde |
| `touche` | Déséquilibre court et lourd, axe du torse interrompu, pas d'expression humaine ajoutée |
| `victoire` | Retour stable et identifiable, sans transformer le boss en personnage joyeux |

Fournir aussi, séparément, les étapes qui donnent sa signature au combat :

- **Poing de fer** : préparation, contact, dépassement contrôlé, réarmement ; même main et
  même pied d'appui entre les dessins. Le marqueur moteur reste la source du contact.
- **Plaques de fer** : posture qui montre la protection des plaques ; aucun nouveau morceau
  d'armure permanent. La mécanique indique déjà que Foudre et masse répondent à ce bouclier.
- **Foudre des conduits** : charge lisible dans le corps et les conduits existants, puis
  décharge. Livrer le personnage sans grand éclair peint : l'effet électrique reste séparé
  et ne doit pas cacher le signal de défense. Cycle existant tous les trois tours conservé.
- **Genou à terre** : pose finale du récit, avec transition lourde et appui crédible ; corps
  complet, tête inclinée. Ce geste ne remplace pas un combat ni un choix politique.

Format de travail conseillé : fichiers PNG RGBA séparés, même toile et repères, nom du geste,
ordre des phases, pied porteur, point de contact et durée suggérée dans un manifeste JSON.
Ne pas imposer des durées artistiques au jugement de parade/esquive sans raccord Codex.
La résolution finale, la grille et `part_corps` seront mesurées après réception ; ne pas
inventer un nombre de poses supplémentaires prétendument déjà lu par le moteur.

## Raccord et réception à faire par Codex

1. Vérifier l'identité face/profil avec cette référence et les contours sur clair/sombre.
2. Enregistrer source, outil, droits et date avant entrée de nouvelles images dans `assets/`.
3. Ajouter figure, manifeste de découpe et entrée d'identité ; mesurer taille et appuis réels.
4. Raccorder les variantes de technique supplémentaires explicitement : le contrat actuel
   de six gestes ne suffit pas à les jouer toutes. Aucun remplacement discret de gameplay.
5. Rejouer le Colosse 2D : repos, attaque, protection, décharge, coup reçu et inclinaison
   narrative ; vitesses ×1 et ×2, mouvements réduits, commandes et textes dégagés.
6. Rendre sous écran virtuel distant, film sans piste audio ; relire les images réellement
   produites. Le Fourneau 3D partiel aux mines ne valide aucune de ces étapes.

Critère : reconnaître le même Colosse sans son et sans effet électrique ; distinguer poing,
protection et décharge ; garder mains, pieds et contact lisibles. Un dessin debout ne clôt
pas la qualité d'animation du boss.
