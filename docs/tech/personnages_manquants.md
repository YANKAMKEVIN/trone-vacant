# Personnages sans modèle 3D : Mère Aya, Tamo, Yandé, Owona, Assiatou

But : une tête de référence 3D (face, profil) pour que la QA 2D peigne les visages de dialogue
d'après le modèle (« voie sûre », `docs/tech/deux_d.md`, Identité des personnages).
Décision de Kevin (16 décembre) : **chaîne gratuite sur son Mac**, 0 crédit Higgsfield.

## État (constaté dans le dépôt)

| Rôle | Modèle | Note |
|---|---|---|
| Sika | `alma_adulte` | pas de dossier à part |
| Ndèye, Nanga, Nafi, Abena, Ahou, Coumba | oui | dossiers `assets/personnages/<id>/` présents |
| **Mère Aya, Tamo, Yandé, Owona, Assiatou** | **non** | à créer ; Ekwalla aussi (hors demande) |

## Fiches d'apparence [D] (à valider par Kevin avant la planche)

- **Yandé** : looks-ch89.md (éclaireuse ~20 ans, tresses courtes nouées de vert, trait d'argile rouge aux pommettes, haut vert mousse, sangles croisées, jupe d'écorce, deux dagues ; rien dans les mains pour la 3D).
- **Tamo** : ~28 ans, bergers des hautes terres, carrure large, crâne ras, tunique de laine écrue, cape de berger brune, bâton ferré (hors main) ; même famille que `frere_tamo` (mêmes traits du visage).
- **Mère Aya** : femme âgée (~70 ans), maîtresse de la Maîtrise (bassin de la source), cheveux blancs en couronne tressée, robe longue bleu sourd, châle clair, colliers de graines.
- **Owona, le Traqueur** : ~40 ans, très grand (1,85 m), sec, crâne rasé, cicatrice à la joue, tenue de cuir sombre à bandes, cape courte de peau, bottes hautes ; distinct de `capitaine_essomba`.
- **Assiatou** : « Dame », ~50 ans, port noble, coiffe haute drapée ocre et indigo, robe longue brodée, bijoux d'or discrets.

## Chaîne (sur le Mac, pour chacun des cinq)

1. Planche trois vues pose T, rien dans les mains, fond gris : `generer_refs.sh ID REF…` (prompts `MODELE_<ID>.txt`) ou Higgsfield en illimité ; `tools/assets/decouper_planche.py PLANCHE.png DOSSIER`.
2. TRELLIS sur Kaggle : `SIMPLIFY=0.5 TEXTURE_SOURCE=2048 tools/image3d/kaggle/lancer.sh DOSSIER_IMAGES SORTIE trellis`.
3. Rig et clips Mixamo (repos, parler), puis `glb_alleger.py` : voir `docs/tech/personnages.md`, étape 4 et 5. Déclarer dans `data/personnages/modeles.json`, ligne dans `docs/droits/registre.md`.
4. Têtes de référence : `blender -b --factory-startup -P tools/assets/fiche_3d.py -- assets/personnages/<id>/<id>.glb DOSSIER/<id>` → `<id>_tete.png` (face), `<id>_tetep.png` (profil), `_tete34`, `_face`, `_profil`, `_dos`.
5. Ranger dans `docs/design/reference/tetes_3d/<id>/` et lister dans la PR.

Le son du Mac est coupé avant tout lancement.
