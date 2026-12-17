# Menu de combat à droite — 17 décembre

Direction de Kevin : garder le menu à droite, avec une forme adaptée au combat.
Le choix antérieur cherchait en 2D l'intervalle libre le plus proche du centre ;
le duel rapproché le décalait parfois à gauche. Cet évitement horizontal est retiré.

Frapper reste le choix principal en pleine largeur. Techniques, Posture, Objets et
Défendre occupent maintenant une grille 2 ×2 : trois rangées de choix au lieu de quatre.
Les cibles tactiles minimales sont conservées ; Défendre garde son signal séparé
et ne déclenche pas une frappe. La forme est commune aux menus 2D et 3D.

En 2D, la colonne droite est réservée dès le cadrage : la peinture visible et l'arme
sont projetées, puis le décalage horizontal de caméra et, si nécessaire, son champ
sont ajustés. Les racines, distances de contact et fonds peints restent fixes pendant
les attaques. La largeur des listes est réservée également ; les boutons ne forcent
plus le menu à migrer vers le milieu quand un ennemi occupe la droite.

## Résultats

- **50 tests GUT /824 assertions réussis** : cibles, FR/EN, manette, signal de défense,
  ancrage droit, peinture dégagée, duel, groupe et séquences de combat 2D.
- Deux tests Python du lanceur vérifient aussi audio Dummy sur l'import CI.
- [Rendu natif `a13bc1ec`, run 49950539037](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/49950539037) :
  sept cas réussis ; ancrage droit exigé dans le manifeste, aucune peinture sous la colonne.
- **23 nouvelles vues de combat/menus relues** : sept séries garde/impact/retour,
  puis focus manette et commandes anglaises. Catalogue de 24 poses toujours dans le cadre.
  Dérive de racine 0 m dans les cas de référence ; marqueur à une image de 30 i/s au plus.
- Film produit sans piste audio. Rendu distant sous Xvfb/Dummy ; tests locaux headless/Dummy.
  Aucune fenêtre locale ni téléphone.

![Avant et après](../../art/deux_d/garde_lance/native-menu/avant-apres.jpg)

[Duel FR](../../art/deux_d/garde_lance/native-menu/apres_garde.jpg) ·
[Commandes EN](../../art/deux_d/garde_lance/native-menu/menu_anglais.jpg) ·
[Manette](../../art/deux_d/garde_lance/native-menu/menu_manette.jpg) ·
[Groupe](../../art/deux_d/garde_lance/native-menu/groupe_garde.jpg).

Mesures et empreintes des PNG sources dans `art/deux_d/garde_lance/native-menu/`.
La preuve montre le jeu rendu, sans retouche des personnages ou du menu. Les montages
juxtaposent seulement les captures et leurs légendes. Les anciennes preuves du repeint
restent archivées ; leur menu central est remplacé par ce lot.

Ce lot clarifie les commandes et libère la scène. La prochaine cible de qualité reste
le duel complet : garde vivante, approche, attaque et réaction enchaînées dans le moteur.
Le clip de garde de Claude n'est pas activé par ce changement d'interface.
