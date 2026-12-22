# Vitrine 3D : Kélenga au coucher du soleil

Plan accepté par Kevin le 22 décembre 2026 : amener **une** scène 3D au plus haut niveau (Kélenga le
soir, puis un combat dans la salle du trône) avant de décider de la suite de la 3D. Référence :
l'ambiance d'Expedition 33 (composition, lumière, couleurs), image `DA_CAPITALE`. 0 crédit.

| Étape | Contenu | État |
|---|---|---|
| 0 | quatre vues fixes (`tools/capture/capture_vitrine.gd`) et composition | fait |
| 1 | relief du village, bords, horizon | fait, à juger par Kevin |
| 2 | cases variées, cours, traces de vie, végétation | à faire |
| 3 | lumière du soir, lumière cuite, air vivant | à faire |
| 4 | cheveux, peau, tissu, contour des personnages | à faire |
| 5 | combat dans la salle du trône | à faire |
| 6 | mesure S24 / S21 et décision | à faire |

## Composition visée

Kamé entre par le sud. La grand-rue descend vers la place, contourne le grand arbre et remonte vers
le nord ; derrière l'arbre, le Grand Grenier sur sa butte, puis les tables rocheuses violettes sous le
ciel de feu. Trois plans de couleur : terre cuite, or de la savane, violet du lointain.

## Étape 1 : ce qui change

- **Relief** (`trace` de `kelenga.json`) : place à -0,5 m, une cour en palier par case (jusqu'à +0,95 m).
  `lissage` ([TrailField]) fond les paliers en pentes douces ; `bornes: false` : même espace jouable
  qu'avant, aucun point du récit déplacé.
- **Sol** : `usure` ([TrailBuilder], `trail_worn.gdshader`) peint la terre battue dans la prairie là où
  l'on passe, sans dalle ni ruban ; `prairie` ([Meadow]) sème les touffes au vent en un appel.
- **Horizon** : `data/lointain/hautes_savanes.json`. La section `plaine` ([FarPlain], [FarTrees])
  remplace la mer de nuages par un vrai relief jusqu'à 1,7 km, avec tables rocheuses (`forme: table`)
  et acacias parasols. `voile.fond` donne la couleur de la brume au loin, par moment.
- **Grand Grenier** vu du village : silhouette [D] en bâtisses courantes (`distinct` : il emprunte
  les matières de Kélenga sans être Kélenga).
- **Lumière** : premier étalonnage du soir et de la nuit (`climat.etalonnage` du lieu).

## À savoir

- `lumiere_cuite` est retirée de Kélenga : l'ancienne carte ne correspond plus au terrain. Ses
  fichiers restent dans `assets/lumiere/kelenga/` ; ils seront refaits à l'étape 3.
- Scène complète : 283 appels, 477 000 triangles au moyen et au haut (budget du moyen : 450 et
  600 000). **Fluidité non mesurée** : S21 et S24 à l'étape 6.
- Toutes les hauteurs, couleurs et places sont [D].

Planche : `captures/vitrine_kelenga_etape1.jpg`.
