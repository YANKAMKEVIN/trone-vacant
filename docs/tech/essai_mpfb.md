# Essai MPFB : un Kamé adulte de base (gratuit)

Étude « personnages réalistes » du 14 décembre. Question : un corps MakeHuman/MPFB (Blender, assets de base
**CC0**) peut-il servir de base plus réaliste que les héros sortis de Meshy ? Rien ne remplace le Kamé du
jeu : l'essai vit dans `essais/mpfb/`, hors `assets/`, donc hors registre des droits tant qu'il n'est pas adopté.

## Chaîne (`tools/assets/mpfb/`)

`blender -b --python tools/assets/mpfb/kame_mpfb.py -- essais/mpfb 24000`

MPFB 2 (extension Blender, installée par `blender --command extension install --enable mpfb`) : homme,
race africaine 1,0, muscle 0,62, poids 0,42 [D] ; rig Mixamo avec poids ; formes figées ; triangulation ;
décimation réservée au corps (tête et mains gardées) jusqu'à 24 000 triangles. Mesures : **26 756 triangles
au départ, 23 760 au final**, corps nu, une matière unie sombre (pas de texture). Planche :
`docs/tech/captures/kame_mpfb_avant_apres.jpg` (haut : Kamé actuel, 50 815 triangles avec tenue, coiffure et
visage HD ; bas : MPFB).
`planche.py` refait les vues (Workbench).

## Verdict

- **Anatomie et proportions** : propres, rig Mixamo prêt, poids corrects, budget tenu.
- **Visage** : générique (un mannequin), sans les traits de Kamé ; sans texture de peau ni coiffure ni
  tenue, il est **moins bon que le Kamé actuel** de la planche. Il ne remplace donc rien.
- **Usage possible** : base de corps à sculpter ou à habiller, ou source d'anatomie pour reprendre des
  héros dont le corps Meshy est faible. Le visage resterait à sculpter, ce que la chaîne `visage_hd` fait déjà.
- Non fait : textures de peau MPFB (le pack d'assets système ne s'installe que depuis l'interface), test sur S21.
- Anomalie : un volume gris apparaît sous le modèle sur les vues MPFB, sans doute un objet d'assistant de
  l'import ; à nettoyer si la piste est reprise.
