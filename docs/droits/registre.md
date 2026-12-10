# Registre des droits commerciaux

Le Trône vacant doit pouvoir être **vendu** (Play Store, achat unique). Règle de
`docs/design/vision.md` : **un asset sans droit commercial vérifié n'entre pas dans la version
vendue.** Ce registre a deux parties : les conditions de chaque outil (vérifiées le 9 décembre
2026, à revérifier avant la sortie, car elles changent), puis la liste des assets.

Ce registre n'est pas un avis juridique : il relève ce que disent les conditions des outils.
Avant la publication, une relecture par un juriste est conseillée [D].

## 1. Conditions des outils

| Outil | Usage dans le jeu | Usage commercial | Condition qui compte pour nous | Statut |
|---|---|---|---|---|
| **Mixamo** (Adobe) | animations (repos, marche, course…), squelette | Oui, libre de redevance, y compris pour « créer des jeux vidéo » | Compte Adobe ID personnel (pas Enterprise ni Federated). Les animations s'utilisent **dans le jeu** ; ne pas redistribuer les fichiers bruts seuls | Vert |
| **Codex / OpenAI** (images) | illustrations, images cibles, textures | Oui : OpenAI cède à l'utilisateur ses droits sur les sorties | Conditions d'utilisation OpenAI (en vigueur au 1er janvier 2026) : « vous possédez la sortie ». Une sortie peut ressembler à celle d'un autre utilisateur : la cession ne couvre pas la sienne. Ne pas imiter une œuvre ou une marque existante | Vert |
| **Runway** | modèles 3D (`generate_3d_model`, moteur Tripo), cinématiques, bande-annonce, musique ou sons éventuels | Oui, sur toutes les formules, gratuite comprise | Aide Runway « Usage rights » : l'utilisateur garde la propriété et peut en faire un usage commercial ; aucune mention obligatoire | Vert |
| **ElevenLabs — Eleven Music** | musique du jeu | Oui, avec exclusions | Conditions Eleven Music (mises à jour le 9 octobre 2026) : les « Studio Games » sont exclus de toutes les formules sauf Enterprise Music. Un jeu reste « Indie » tant que ses revenus sont **< 500 000 $ au total** et ceux du développeur **< 1 000 000 $ par an** ; au-delà, 60 jours pour passer à une formule qui couvre les Studio Games. **Formule gratuite : mention d'Eleven Music obligatoire et pas de téléchargement** ; Starter ou plus : aucune mention exigée | Orange : générer la musique **sur une formule payante (Starter ou plus)**, garder la preuve de la formule au moment de chaque génération |
| **ElevenLabs — voix et effets** | voix éventuelles, effets sonores | À vérifier au moment de s'en servir | Conditions générales ElevenLabs : l'usage commercial dépend de la formule (la gratuite exige une mention) | À vérifier |
| **Higgsfield** | modèles 3D, images, vidéos (option) | Oui | Conditions (mises à jour le 23 octobre 2026), §4.4 : Higgsfield ne revendique pas la propriété des sorties et ne restreint pas leur usage commercial ; les droits survivent à la fin de l'abonnement. **Mais** l'utilisateur accorde à Higgsfield une licence mondiale sur ses entrées et sorties, y compris pour entraîner ses modèles : ne pas y envoyer d'éléments qu'on veut garder secrets avant la sortie | Vert, avec cette réserve |
| **Tripo** (en direct sur tripo3d.ai) | aucun asset à ce jour ; un modèle fait **via Runway** relève des conditions de Runway, pas de celles-ci | Seulement sur une formule payante | D'après la grille des formules : formule gratuite = modèles **publics** et **usage non commercial** ; Pro, Max et Team = modèles privés, usage commercial inclus. La page officielle n'a pas pu être lue le 9 décembre (site injoignable par l'outil) : **à confirmer sur tripo3d.ai** | Sans objet tant qu'aucun asset n'en vient ; formule payante obligatoire sinon |
| **KH Music Pro** (logiciel de Kevin, dépôt `kh-music-pro`) | musique, interface et coups | Oui | Les morceaux sont à Kevin. Les instruments enregistrés embarqués ont leurs licences (`public/banks/CREDITS.txt`) : VSCO 2 CE, VCSL et Virtuosity Drums en CC0 ; banques FluidR3_GM (dont le chœur) en CC BY 3.0, mention obligatoire ; Salamander (piano) en CC BY 3.0 | Vert (CC BY : crédits) |
| **Godot** | moteur | Oui | Licence MIT : garder la mention de licence de Godot dans le jeu (écran des crédits) | Vert |
| **Polices Marcellus et Barlow Semi Condensed** | interface (bible UI/UX) | Oui | SIL Open Font License : usage libre, y compris dans un jeu vendu ; ne pas vendre la police seule, joindre la licence OFL dans le jeu | Vert (fichiers et licences dans `assets/fonts/`) |
| **GUT** | tests (hors du jeu livré) | Sans objet | Licence MIT ; exclu de l'export Android | Vert |

Sources (consultées le 9 décembre 2026) :
[Mixamo, FAQ](https://helpx.adobe.com/ca/creative-cloud/faq/mixamo-faq.html) ·
[OpenAI, conditions d'utilisation](https://openai.com/en-GB/policies/row-terms-of-use/) ·
[Runway, droits d'usage](https://help.runwayml.com/hc/en-us/articles/18927776141715-Usage-rights) ·
[Eleven Music, conditions](https://elevenlabs.io/eleven-music-model-specific-terms) ·
[Higgsfield, conditions](https://higgsfield.ai/Terms-of-Use-Agreement) ·
[Tripo, grille des formules (site tiers)](https://tripoia.com/pricing) et
[Tripo, page officielle à confirmer](https://www.tripo3d.ai/help/privacy-policy/can-i-use-models-commercially).

## 2. Questions pour Kevin

1. Réglée le 9 décembre : `KAME_3D.glb` a été généré par Claude avec **Runway**
   (`generate_3d_model`, 30 crédits, moteur Tripo d'après les métadonnées du fichier et l'adresse
   de téléchargement) ; « Adobe » désignait Mixamo, qui a servi au squelette et aux animations.
2. **ElevenLabs** : quelle formule pour la musique ? La gratuite ne permet ni le téléchargement
   ni l'usage sans mention ; Starter ou plus est nécessaire.
3. Réglée le 9 décembre : le compte Adobe utilisé pour Mixamo est un **compte personnel** (Kevin).

## 3. Assets

Un asset entre dans `assets/` seulement avec sa ligne ici. Statut : **vert** (droit vérifié,
peut être vendu), **orange** (droit à confirmer, ne part pas dans une version vendue), **rouge**
(sans droit commercial, interdit dans la version vendue).

| Asset | Outil | Formule ou compte | Date | Statut | Remarque |
|---|---|---|---|---|---|
| `docs/design/reference/*.webp` (images cibles) | Codex / OpenAI | compte de Kevin | 2026-12-09 | vert | références de DA, hors du jeu livré |
| `KAME_3D.glb` (dossier art, source) | Runway (`generate_3d_model`, moteur Tripo) | compte Runway de Kevin | 2026-12-09 | vert | Runway : propriété et usage commercial sur toutes les formules. Modèle de démo, à nettoyer ou refaire avant le jeu |
| `assets/personnages/kame/kame.glb` (maillage, squelette, animations repos, marche, course) et `kame_kame.jpg` (texture 2048 px) | Runway (maillage et texture) + Mixamo (squelette, animations) | compte Runway et Adobe ID personnel de Kevin | 2026-12-09 | vert | refait par `tools/assets/kame_glb.py` depuis la démo `kame_mixamo.json` (même maillage rigué par Mixamo) ; seul changement : matériau mat |
| `assets/decor/salle_du_trone/*.glb` (trône à lions, lion couché, brasero, colonne, sphère au cristal, vase) | Runway : image de chaque objet (`generate_image`, d'après `DA_TRONE_ROYAL`) puis modèle 3D (`generate_3d_model`, moteur Tripo) | compte Runway de Kevin | 2026-12-09 | vert | allégés par `tools/assets/objets_salle.sh` ; sources brutes sur la branche `claude/objets-salle-sources` |
| `assets/decor/salle_du_trone/textures/{sol,mur,tapis,banniere}.jpg` (marbre du sol, briques gravées, tapis royal, bannière à tête de lion) | Runway (`generate_image`, modèle nano-banana-2.1, d'après `DA_TRONE_ROYAL`) | compte Runway de Kevin | 2026-12-09 | vert | tapis recadré sur un motif pour se répéter ; sources 1 024 px sur la branche `claude/textures-salle-sources` |
| `assets/decor/salle_du_trone/textures/{fenetre1,fenetre2,tapisserie,banniere_turquoise,banniere_pourpre}.jpg`, `vitrail.webp` et les masques `*_lumiere.jpg` qui en sont tirés | Kling (`text_to_image`, modèles Kling Image 4.0 et Nano Banana 2, d'après `DA_TRONE_ROYAL`) | compte Kling de Kevin, formule Pro (payante) | 2026-12-09 | vert | Kling : usage commercial permis sur les formules payantes (https://kling.ai/docs/user-policy) ; images téléchargées sans filigrane ; sources sur la branche `claude/textures-salle-sources` (`art/textures_sources/kling/`) |
| `docs/design/reference/PROLOGUE_*.webp` (images cibles des six lieux du prologue) | Kling (`text_to_image`, Kling Image 4.0, 24 crédits) | compte Kling de Kevin, formule Pro (payante) | 2026-12-09 | vert | Kling : usage commercial permis sur les formules payantes (https://kling.ai/docs/user-policy) ; images sans filigrane ; originaux sur la branche `claude/prologue-images-cibles` (`art/prologue/cibles/`) ; références de DA, pas des assets du jeu |
| `assets/decor/prologue/*.glb` (18 objets des lieux du prologue : lit, coffre, commode, chevet, tambour, estrade du griot, grande porte, pilier aux glyphes, jarre, torche, manguier, arche du fleuve, borne, fromager, fougère, palmier, poteau à bannière, vasque de feu) | Kling (`text_to_image`, Kling Image 4.0 : image de chaque objet, 36 crédits) puis Higgsfield (`generate_3d`, Meshy 7 : modèle texturé, 684 crédits) | comptes Kling (Pro, payant) et Higgsfield (Ultra, payant) de Kevin | 2026-12-09 | vert, réserve Higgsfield | Kling : usage commercial sur les formules payantes (https://kling.ai/docs/user-policy) ; Higgsfield : conditions d'utilisation, sections 4.2 et 4.4 (pas de revendication de propriété des sorties, usage commercial non restreint, formule payante sans filigrane) ; allégés par `tools/assets/objets_prologue.sh` ; sources sur la branche `claude/prologue-lieux-sources` (`art/lieux_sources/`) |
| `assets/decor/prologue/textures/*` (sols, murs, tapis, rideaux, tentures, bannières, eau, herbe, fond de forêt, falaise) | Kling (`text_to_image`, Kling Image 4.0, 42 crédits) | compte Kling de Kevin, formule Pro (payante) | 2026-12-09 | vert | images sans filigrane ; préparées par `tools/assets/textures_prologue.py` ; sources sur la branche `claude/prologue-lieux-sources` |
| `assets/fonts/Marcellus-Regular.ttf`, `BarlowSemiCondensed-Bold.ttf`, `BarlowSemiCondensed-Medium.ttf` | Google Fonts (dépôt `google/fonts`, dossier `ofl/`) | aucun compte | 2026-12-09 | vert | SIL OFL 1.1, licences jointes (`OFL-*.txt`) ; à citer dans les crédits |
| `trone-vacant-art/out/MODELE_{ALMA,GARDE,NALE,FATOU}.png` (planches de modèle des personnages, sources de la conversion 3D) | Codex / OpenAI (`generer_refs.sh`, d'après `PERSO_01_JUMEAUX` et `DA_KAME`) | compte de Kevin | 2026-12-09 | vert | hors du jeu livré ; servent d'images d'entrée à la conversion 3D |
| `assets/personnages/alma/alma.glb` (maillage, texture 2048 px, squelette, animations repos, marche, course, parler) | Higgsfield (`multi_image_to_3d`, Meshy) d'après la planche Codex + Mixamo (squelette, animations) | compte Higgsfield (ULTRA) et Adobe ID personnel de Kevin | 2026-12-09 | vert, réserve Higgsfield | fusion `tools/assets/mixamo_glb.gd`, allègement `glb_alleger.py` |
| `assets/personnages/{nale,fatou,garde_essomba}/*.glb` (maillage, texture, squelette, animations repos, marche, parler ; course pour le garde) | Higgsfield (`multi_image_to_3d`, Meshy) d'après les planches Codex + Mixamo (squelette, animations) | compte Higgsfield (ULTRA) et Adobe ID personnel de Kevin | 2026-12-09 | vert, réserve Higgsfield | même chaîne qu'Alma ; texture du garde ramenée à 1 024 px |
| `assets/personnages/{ndoumbe,essomba,porte_brandon,capitaine_essomba}/*.glb` (maillage, texture, squelette, animations repos, marche, parler ; course pour les deux soldats) | Higgsfield (`multi_image_to_3d`, Meshy) d'après les planches Codex + Mixamo (squelette, animations) | compte Higgsfield (ULTRA) et Adobe ID personnel de Kevin | 2026-12-10 | vert, réserve Higgsfield | même chaîne ; simplifiés par gltf-transform (MIT) au budget de leur classe |
| `assets/audio/musique/{salle_du_trone,combat,victoire,defaite}.ogg`, `assets/audio/sons/{interface,combat}/*.ogg` (sauf `elan_*`) | **KH Music Pro** 0.37 (logiciel de Kevin) : projets `art/audio/khm/*.khm`, export WAV, puis `tools/audio/importer.py` | aucun compte | 2026-12-09 | vert | Composition propre au projet. Instruments enregistrés de KH Music Pro : orchestre **VSCO 2 CE** (CC0), percussions **VCSL** (CC0), batterie **Virtuosity Drums** (CC0) ; le **chœur** (`r_choir`, salle du trône, défaite, `soin`) vient de **FluidR3_GM** de Frank Wen, **CC BY 3.0** : mention « FluidR3_GM, Frank Wen (CC BY 3.0) » obligatoire dans les crédits du jeu |
| `assets/audio/sons/monde/{brasero,pas_marbre_*}.ogg` (sources `art/audio/higgsfield/*.mp3`) | Higgsfield (`mirelo_text_to_audio`, Mirelo SFX), découpés et bouclés par `tools/audio/higgsfield.py` | compte Higgsfield de Kevin, formule Ultra (payante) | 2026-12-09 | vert | conditions Higgsfield §4.4 (section 1) : usage commercial libre ; Higgsfield peut réutiliser entrées et sorties pour ses modèles |
| `assets/audio/sons/combat/elan_*.ogg` | synthèse maison (`tools/audio/synthese.py`, bruit filtré, aucune source extérieure) | aucun compte | 2026-12-09 | vert | entièrement calculés par le code du dépôt |
| `assets/ui/portraits/kame.webp` (portrait de Kamé du menu du royaume, 384 px) | Codex / OpenAI : recadrage du visage de l'image cible `DA_KAME` (validée) | compte de Kevin | 2026-12-09 | vert | même image que la maquette validée du menu ; sera remplacé par un portrait du modèle 3D définitif |
| `assets/ui/palais/*.png` (habillage « palais » : boutons, fiches, médaillons, rail, cadre d'écran) et `docs/design/reference/maquettes_combat/*.webp` (8 maquettes de l'écran de combat) | Kling (`text_to_image` puis `image_to_image`, Kling Image 4.0 : 16 crédits de maquettes, 8 crédits de planches d'ornements) | compte Kling de Kevin, formule Pro (payante) | 2026-12-10 | vert | Kling : usage commercial permis sur les formules payantes (https://kling.ai/docs/user-policy) ; images sans filigrane ; planches sources (5 440 px, fond magenta) dans le dossier partagé du projet `trone-vacant/combat/ui_palais_src/`, découpées par `tools/art/decoupe_palais.py` |
| `assets/ui/portraits/alma.webp` (portrait d'Alma de l'écran Équipe, 384 px) | Codex / OpenAI : recadrage du visage résolu de l'image cible `PERSO_01_JUMEAUX` (validée) | compte de Kevin | 2026-12-09 | vert | même main que le portrait de Kamé ; sera remplacé par un portrait du modèle 3D définitif |
| `assets/ui/portraits/{garde_essomba,porte_brandon,capitaine_essomba,soldat_lance}.webp` (portraits des ennemis de la file des tours, 384 px) | Kling (`text_to_image`, Kling Image 4.0, 8 crédits) | compte Kling de Kevin, formule Pro (payante) | 2026-12-10 | vert | Kling : usage commercial permis sur les formules payantes (https://kling.ai/docs/user-policy) ; images sans filigrane ; originaux 2 048 px recadrés serré sur le visage, éclaircis (gamma 1,35) et réduits à 384 px en WebP |
| Matière des écrans du menu, icônes, médaillons, rayons, bandeau | code du dépôt (`game/ui/menu/`), et la texture `sol.jpg` déjà inscrite ci-dessus | aucun compte | 2026-12-09 | vert | icônes et ornements dessinés au trait par le code : aucun fichier image |

L’architecture de la salle (sol, murs, marches, tapis) est faite de volumes du code habillés des textures peintes ci-dessus.
