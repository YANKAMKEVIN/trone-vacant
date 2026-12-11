# Image → 3D sur le Mac (sans crédit)

Outil de secours quand les crédits Higgsfield manquent. Essai du 2026-12-11 sur le Mac de Kevin
(M3, **8 Go** de mémoire) ; planche de comparaison jointe à la PR qui a ajouté ce dossier.

## Ce que ça fait

`image_vers_3d.py` : image d'un objet sur fond clair → GLB allégé (12 000 triangles, texture
1 024 px, posé au sol) en **8 à 12 minutes**, dont 4 à 7 pour charger le modèle.

1. `preparer.py` : détourage BiRefNet (MIT), fond rempli par la couleur de l'objet.
2. Forme : Hunyuan3D-2mini-turbo sur la puce du Mac (MPS), 1,9 Go de mémoire au plus.
3. `blender_habiller.py` : allègement, puis couleur **projetée** depuis l'image (face, et la même
   image au dos), calée hauteur par hauteur (`projection.py`, testé par `test_projection.py`).
4. `blender_rendu.py` : planche face, trois quarts, dos (option `--planche`).

```bash
tools/image3d/installer.sh                       # une fois (~/dev/outils-3d, ~5 Go de poids)
~/dev/outils-3d/venv/bin/python tools/image3d/image_vers_3d.py image.png objet.glb --planche objet.png
```

Options : `--triangles`, `--texture`, `--resolution 380` (plus fin, plus de mémoire),
`--inverser` (couleur à l'envers), `--garder dossier` (forme brute et image préparée).

## Verdict de l'essai

- **Forme** : bonne, proche de Meshy sur la jarre et l'enclume.
- **Couleur** : le module de texture de Hunyuan (Paint) exige une carte NVIDIA, il ne tourne
  pas sur un Mac. La projection suffit pour un objet **à symétrie de rotation, vu de face**
  (jarre, poteau, stèle, tonneau) ; sur un objet dissymétrique (enclume sur billot) les côtés et
  le dessus sont barbouillés : **nettement en dessous de Higgsfield**.
- **Droits : rouge pour la version vendue.** La licence Hunyuan 3D 2.0 exclut l'Union
  européenne, le Royaume-Uni et la Corée du Sud, et interdit d'y utiliser ou d'y montrer ses
  sorties (§1.l, §5.c). Un jeu vendu en France est donc hors licence. Usage possible : volumes
  provisoires et maquettes, jamais dans `assets/` pour la version vendue (voir le registre).
- **TRELLIS / TRELLIS.2** (Microsoft, MIT, texture comprise) : impossible en local avec 8 Go
  (TRELLIS.2 demande 24 Go). Les espaces gratuits Hugging Face refusent sans compte : quota
  anonyme épuisé pour TRELLIS, et TRELLIS.2 demande 6 min de GPU, plus que le plafond gratuit
  (formule PRO de Hugging Face nécessaire). C'est la piste de qualité et de droits verts.

- **TRELLIS sur Kaggle (essai réussi, 11 décembre)** : enclume et jarre texturées en 73 s et
  83 s sur la T4 gratuite, **au niveau de Higgsfield** (forme propre, texture nette sur toutes les
  faces), allégées à 12 000 triangles et texture 1024. C'est le moteur recommandé.
- **Hunyuan avec sa texture (Colab, 11 décembre)** : propre lui aussi, couleurs plus douces que
  TRELLIS, mais 20 à 27 min par objet sur une T4, il faut la mémoire vive élevée de Colab (la
  machine standard de 12 Go coupe le chargement) et la licence reste rouge pour la version vendue.
  Il sort environ un million de triangles sur un atlas très morcelé : `blender_alleger.py` soude
  alors les sommets, réduit, recalcule les UV et recuit la couleur (sinon taches blanches).

## Sur carte graphique gratuite : Kaggle (ou Colab)

Kaggle prête environ 30 h de carte T4 par semaine. Sur carte NVIDIA, les deux moteurs font la
texture eux-mêmes (plus de projection) : **TRELLIS** (MIT, défaut, droits verts) ou **Hunyuan3D-2**
(forme 2mini + Paint turbo ; licence hors UE, volumes provisoires seulement).

Kaggle et Colab tournent en Python 3.13 et CUDA 13, trop récents pour TRELLIS : `generer.py`
monte un Python 3.10 à part (torch 2.4, CUDA 12.1 et gcc 12 via micromamba) et y compile
nvdiffrast et le rastériseur gaussien pour la carte présente. Comptez environ 25 min
d'installation au premier objet, puis à peu près 1 min 30 par objet.

```bash
tools/image3d/kaggle/lancer.sh dossier_images/ sortie/ [trellis|hunyuan]
```

`lancer.sh` envoie les images en jeu de données privé, lance `kaggle/generer.py` sur carte T4,
attend, rapatrie les GLB (`sortie/brut/`), les allège (`blender_alleger.py`) et fait une planche
par objet. Chaque lot a son propre carnet et son propre jeu de données (`image3d-<lot>`, le lot
étant `IMAGE3D_LOT` ou, à défaut, le nom du dossier d'images) : plusieurs fils peuvent lancer des
lots en même temps sans s'écraser, à condition de donner des noms de lot différents. Ne jamais
pousser à la main sur le carnet d'un autre lot. Prérequis une fois : compte Kaggle **avec téléphone vérifié**, jeton d'API
(Kaggle > Settings > API) dans `~/.kaggle/`, CLI dans `~/dev/outils-3d/venv-kaggle` (voir l'en-tête
du script).

Colab : ouvrir `colab/image3d.ipynb` (Fichier > Importer un notebook, ou depuis GitHub), choisir
une carte T4, lancer les cellules ; il demande les images et rend un zip de GLB. Le carnet est
fabriqué à partir de `kaggle/generer.py` par `colab/fabriquer_carnet.py` (test en CI).
