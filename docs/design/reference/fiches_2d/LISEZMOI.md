# Fiches 3 vues (rendus des GLB)

`sekou`, `nale`, `ramata`, `kame`, `kame_adulte` : face, profil droit, dos, pose de repos, fond gris,
même échelle, rendus depuis les `.glb` du jeu par `tools/blender/fiche_3_vues.py` (Blender/bpy, Cycles
CPU). Limite : la coiffure en cartes (Sékou) apparaît sans transparence dans ce rendu ; se fier à la
planche HD de `docs/tech/coiffure.md` pour les cheveux.

Suite : Alma, Alma adulte, Tidiane adulte, Abena, Tchami, Nafi, Ela, Ahou, la mère des galeries, le berger, le marchand,
le porte-brandon, le capitaine d'Essomba, le poseur de pièges, le chasseur au bouclier, l'élève de l'École, le frère de
Tamo et le collecteur du clan. Lot du 15 décembre : `coumba_3d` (la planche peinte `coumba.webp` reste la référence de
sa tenue), `nanga`, `tchakounte`, `kalla`, `ndeye` et `tano` (adultes). Limites de ces six : la peau y garde la
teinte brute de la texture, plus claire que dans le jeu (la charte `data/personnages/peau.json` la fonce à l'affichage),
et le dos, que l'image source ne montrait pas, sort sombre et peu détaillé.

## Références peintes (sans modèle 3D)

Bintou, la fille de la sage-femme et le pêcheur n'ont pas de GLB : leur planche de marche
peinte (face, profil, dos) **fait désormais référence** pour leur tenue. Déjà là : `coumba.webp` (pagne rayé turquoise et blanc,
tresses nouées d'un tissu turquoise, perche ferrée), `bintou.webp`. Les autres suivent dans ce dossier. Aspect de Nanga, Bintou,
la fille de la sage-femme, le pêcheur, Tchakounté et Kalla : valeur par défaut [D], à valider par Kevin.
