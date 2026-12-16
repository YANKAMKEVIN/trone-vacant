# Personnages sans modèle 3D : douze rôles

But : une tête de référence 3D (face, profil) pour que la QA 2D peigne les visages de dialogue
d'après le modèle (« voie sûre », `docs/tech/deux_d.md`, Identité des personnages).
Décision de Kevin (16 décembre) : **chaîne gratuite sur son Mac**, 0 crédit Higgsfield.

## État (constaté dans le dépôt)

| Rôle | Modèle | Note |
|---|---|---|
| Sika | `alma_adulte` | pas de dossier à part |
| Ndèye, Nanga, Nafi, Abena, Ahou, Coumba | oui | dossiers `assets/personnages/<id>/` présents |
| **Mère Aya, Tamo, Yandé, Owona, Assiatou** | **non** | à créer |
| **Ekwalla, Mâ Ekobo, Ayissi, Ngando, Mvondo, Mère Étondè, Sœur Néné** | **non** | vérifié le 16 décembre : ni dossier, ni entrée dans `modeles.json` |

## Fiches d'apparence [D] (à valider par Kevin avant la planche)

- **Yandé** : looks-ch89.md (éclaireuse ~20 ans, tresses courtes nouées de vert, trait d'argile rouge aux pommettes, haut vert mousse, sangles croisées, jupe d'écorce, deux dagues ; rien dans les mains pour la 3D).
- **Tamo** : ~28 ans, bergers des hautes terres, carrure large, crâne ras, tunique de laine écrue, cape de berger brune, bâton ferré (hors main) ; même famille que `frere_tamo` (mêmes traits du visage).
- **Mère Aya** : femme âgée (~70 ans), maîtresse de la Maîtrise (bassin de la source), cheveux blancs en couronne tressée, robe longue bleu sourd, châle clair, colliers de graines.
- **Owona, le Traqueur** : ~40 ans, très grand (1,85 m), sec, crâne rasé, cicatrice à la joue, tenue de cuir sombre à bandes, cape courte de peau, bottes hautes ; distinct de `capitaine_essomba`.
- **Assiatou** : « Dame », ~50 ans, port noble, coiffe haute drapée ocre et indigo, robe longue brodée, bijoux d'or discrets.
- **Ekwalla** : looks-ch89.md (pêcheur ~25 ans, colosse, locks courtes, gilet et pagne indigo, filet à l'épaule, brassard de cauris).
- **Mâ Ekobo** : looks-ch89.md (cheffe d'Ekok ~65 ans, cheveux blancs, foulard rouge terre, pagne brun, châle vert, rangs de perles).
- **Mère Étondè** : looks-ch89.md (cheffe d'Itôndo ~55 ans, coiffe et pagne bleus et blancs à vagues, colliers de corail et de cauris).
- **Ayissi** : [D] homme d'une cinquantaine d'années, notable des Hautes Terres (chef du clan si la trahison est déjouée), barbe courte grisonnante, grand manteau de laine ocre sur tunique brune, bonnet de feutre, bâton de chef.
- **Mvondo** : [D] homme d'une cinquantaine d'années, seigneur de la tour (seconde trahison), fin et sec, cheveux rasés, longue robe sombre à col haut, ceinture de cuir, anneau d'argent ; regard froid, rien d'une brute.
- **Ngando** : forgeron de l'École des Monts (chapitre 2, « Ma forge est froide depuis la nuit où ton père est tombé » ; il rallume la Forge du sommet et donne la masse à Kamé). Look d'après sa planche 2D `assets/deux_d/figures/ngando.webp` : homme d'âge mûr, trapu et musclé, crâne rasé, barbe courte poivre et sel, tunique sans manches violet sourd, grand tablier de cuir brûlé et taché, ceinture avec marteau, bandes de lin aux avant-bras, sandales. Pas de fiche écrite : la planche 2D fait foi ; à confronter au futur modèle.
- **Sœur Néné** : [D] soigneuse d'une trentaine d'années, remplaçante de Sœur Ahou, même ordre : voile blanc, robe et tablier blancs à bordure indigo, ceinture indigo, plus jeune qu'Ahou.

## Chaîne (sur le Mac, pour chacun)

1. Planche trois vues pose T, rien dans les mains, fond gris : `generer_refs.sh ID REF…` (prompts `MODELE_<ID>.txt`) ou Higgsfield en illimité ; `tools/assets/decouper_planche.py PLANCHE.png DOSSIER`.
2. TRELLIS sur Kaggle : `SIMPLIFY=0.5 TEXTURE_SOURCE=2048 tools/image3d/kaggle/lancer.sh DOSSIER_IMAGES SORTIE trellis`.
3. Rig et clips Mixamo (repos, parler), puis `glb_alleger.py` : voir `docs/tech/personnages.md`, étape 4 et 5. Déclarer dans `data/personnages/modeles.json`, ligne dans `docs/droits/registre.md`.
4. Têtes de référence : `blender -b --factory-startup -P tools/assets/fiche_3d.py -- assets/personnages/<id>/<id>.glb DOSSIER/<id>` → `<id>_tete.png` (face), `<id>_tetep.png` (profil), `_tete34`, `_face`, `_profil`, `_dos`.
5. Ranger dans `docs/design/reference/tetes_3d/<id>/` et lister dans la PR.

Le son du Mac est coupé avant tout lancement.
