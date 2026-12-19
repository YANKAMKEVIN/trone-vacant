# Duel adulte — bilan du 18 décembre

Branche `codex/cour-ekondo-3d`, commits distincts, sans fusion. Les dix objectifs
initiaux sont prolongés par le [programme de 90 améliorations](../design/programme-combat-90.md).
Le travail continue : une preuve d’une version ne valide pas les changements suivants.
Tests locaux headless/Dummy ; rendus Xvfb/Dummy distants, films sans piste audio.

## Résultats établis

| Sujet | Résultat et portée |
|---|---|
| Référence | Main libre, approche basse étirée et contacts trop semblables identifiés |
| Garde | Deux mains, souffle et pieds stables ; redressement testé et relu dans le film1c6ca4bd |
| Approche | Poussée/bond court/réception puis retrait, contrôlés à ×1/×2 |
| Trois attaques | Clips adultes distincts, vraie pointe au marqueur, prises mesurées |
| Récupération | Fin du clip avant retrait, retour exact ; chute prioritaire |
| Réactions | Torsion brève, recul16 cm, déséquilibre diagonal11,7 cm ; retour exact |
| Défense | Vrai tour ennemi, annonce et jugement ; esquive sans perte de PV ; victoire |
| Caméra | Pieds/tête réels, cercle Head+12 cm, plan maintenu pendant la récupération |
| Interface | Commandes à droite, ordre à gauche, fonds et textes affinés ; deux vues acceptées |
| Serment | Passe v5 relue : couronne biseautée, halo, suspension et réception améliorées |

## Comparaison des mêmes quatre actions

Frapper, riposte, Percée, Balayage ; cible900 PV, vitesse×1. Le banc sans FX permet
la lecture des corps et ne corrige ni pose, ni portée, ni récupération.

| Mesure | Avant | Après |
|---|---:|---:|
| Film natif |30,13 s|16,23 s|
| Frapper début→contact |3,47 s|1,20 s|
| Riposte début→contact |2,70 s|1,40 s|
| Percée début→contact |3,47 s|1,33 s|
| Balayage début→contact |3,53 s|1,33 s|
| Dégâts |79/58/110/68|79/58/110/68|

Environ46% de durée en moins sur cette comparaison, règles inchangées. Ce ne sont
pas des mesures FPS. Ce comparatif précède l’UI affinée et le redressement de garde.

## Preuves relues

| Preuve | Source | Run | Archive |
|---|---|---|---|
| Avant,19 PNG/30,13 s |`ea5cf25f`|`50287493433`|`duel_adulte/avant/`|
| Après animation,19 PNG/16,23 s |`7152f82e`|`50292494537`|`duel_adulte/apres/`|
| Serment,13 PNG/11,27 s |`b0c7f330`|`50293184538`|`serment_du_ciel/native_v5/`|
| Raccord défensif,23,10 s |`b1332c0e`|`50314035305`|Témoins `duel_adulte/cadrage_valide/`|
| UI affinée,2vues1920×1080 |`6e0d19b4`|`50316244870`|`ui_combat/finesse_v1/`|
| Duel+UI affinée,29 PNG/23,10 s |`6e0d19b4`|`50316248763`|Téléchargé, relu ; garde encore ancienne|

Dossiers sous `art/animation/`. Empreintes ZIP vérifiées avant extraction ; provenance
conservée avec les témoins. Planches : images entières réduites/légendées seulement.
Film b1332c0e : 29 PNG, aperçu entier et chaque image sur13,7–14,7 s relus (30 images).
Pied arrière visible,28échantillons défensifs au contrat, ymax0,804, cercle sur la vraie tête.
Le duel résout une vraie victoire, simulation22,68 s. Le film6e0d19b4 reprend les mêmes
métriques avec l’UI affinée : 29 PNG et aperçu entier0,4image/s relus.

Projection source`1c6ca4bd`, run`50323390322`, archive`projection_lance/native_v2/` :
6PNG, film4,27s sans audio, aperçu entier3images/s et trajet2,1–2,7s à15images/s relus.
Pointe effilée et prise/garde acceptées ; préparation encore trop discrète, lot de concentration
suivant non compris dans cette preuve. La trace d’impact reste à particulariser.

Serment source`1c6ca4bd`, run`50323394912`, archive`serment_du_ciel/native_v6/` :
13PNG,11,27s sans audio, aperçu entier1image/s, entrée1,5–2,5s et sortie9,2–10,4s
à6images/s relus. Raccord progressif accepté, prise/pointe/cadrages au contrat ;
les appuis/tissus restent perfectibles, prototype isolé sans attribution de campagne.

Duel consolidé source`1c6ca4bd`, run`50323386544`, archive`duel_adulte/complet/` :
29PNG,23,10s sans audio, aperçu entier0,4image/s et chacune des30images13,7–14,7s relus.
Garde, textures et annonce défensive acceptées ;28échantillons actifs au contrat,
ymax0,787. Centre libre, pied arrière visible, récupération sans coupe anticipée.
Les plans distincts de Percée/Balayage71d5ceab ne sont pas dans ce film.

Concentration source`55770087`, run`50325264739` : sixPNG et préparation1,6–2,25s
à10images/s relues. Filaments au fer acceptés, silhouette et durée conservées ; témoin
`projection_lance/concentration_validee/`. Film entier de cette source non revendiqué relu.
Contact propre e1812367 encore en validation native.

Caméras source`71d5ceab`, run`50325025818` : sixPNG et deux passages9,2–10,2s /
15,9–16,9s à6images/s relus. Cadrages de Percée/Balayage acceptés, corps/pointe/pieds
visibles ; contrat défensif conservé. Témoins`duel_adulte/cameras_distinctes/`.
La revue révèle des gerbes génériques d’étoiles trop larges : prochain défaut FX à corriger.

Trait final du lot source`f0de413d`, run`50329650563`, archive`projection_lance/native_v3/` :
6PNG,4,27s sans audio, film entier3images/s et contact2,3–3,1s10images/s relus.
Fragments désormais visibles de face, réaction et retour acceptés pour ce pouvoir contenu.
La déclinaison Cercle de lance et les lignes internes de liste suivantes ne sont pas incluses.

## Revue des contacts et du groupe

Duel source`f0de413d`, run`50329645065` :29PNG, aperçu entier0,4image/s et défense13,7–14,7s
à10images/s relus. Témoins`duel_adulte/contacts_fins/`. Petits contacts et trois plans acceptés ;
les consignes restent pâles sur certains fonds et les dégâts s’éloignent du contact vers le toit.
L’agent UI confirme ces réserves sur cinqPNG indépendants. Les tests ne ferment pas ces réserves.

Cercle source`9b1abe5b`, run`50332797356`, archive`cercle_lance/native_v1/` :6PNG et4,63s
muettes, aperçu entier3images/s (14images), trajet/contact2,1–2,7s à10images/s (6images) relus.
Préparation verticale, coupe puis éventail vers quatre vraies cibles acceptés pour ce pilote.
40Énergie, une résolution, quatre dégâts, racines et retours au contrat ; ce ne sont pas quatre
copies du Trait. Portrait adulte et bestiaire élargi restent à traiter.

Nouvel aperçu source`ee9a4801`, run`50335248738` : six vues UI relues, nouvelles lignes
plus fines, FR/EN et géométrie conformes. **Preuve adulte rejetée** : le décor écrase l’âge
avant construction du vrai modèle. Le contrôle explicite détecte bien l’enfant ; aucun
remplacement de métadonnée pour faire passer la preuve. Témoins`ui_combat/essai_age_reinitialise/`.
Correction : choisir les drapeaux après création du décor ;3tests /22assertions sur vrais
modèles adulte/enfant réussis, nouveau rendu encore requis.

Contraste défensif source`f32061db`, run`50336018615`, témoins`ui_combat/defense_contraste_v2/` :
quatrePNG relus indépendamment et fenêtre12,4–14,4s à3images/s (6images). Soutien limité aux
mots accepté sur fonds clairs ; petits cartouches un peu rectilignes, pas de grand panneau.
Le nouveau placement des dégâts0163edd1 n’est pas inclus dans ce témoin.

Garde lointaine source`92ae2d40`, run`50336815504` : sixPNG et film entier4,47s à3images/s
(14images) relus. Corps, quatre absorptions et retour acceptés pour ce pilote ; **front rejeté**
pour ses angles entre les rangs. Témoins`garde_lointaine/essai_front_anguleux/`. Courbe peinte
passant par les vraies destinations, géométrie construite une fois ;5tests /182assertions
verts, nouvelle preuve native requise.

Listes adultes source`0dcb5268`, run`50337897380`, archive`ui_combat/listes_adulte_v2/` :
six vues du jeu acceptées indépendamment par racine et agent. Vrai modèle adulte confirmé,
corps/pieds/lance et centre libres ; descriptions FR/EN et coûts complets, Retour discret.
Les deux vues décalées restent diagnostiques. Portrait enfant, nouveaux flottants et Sabre
exclus de cette validation. Le contrôle âge/modèle passe maintenant sans falsifier le manifeste.

Premier Sabre source`ae82c799`, run`50340135410`, témoin`duel_sabre/essai_corps_blanc/` :
neufPNG relus, reçu natif7,83s muettes conforme, mais **rejet artistique**. Réussite parfaite
blanchit le corps, verdict central trop grand et deux dégâts de la même cible séparés autour
du héros. La lame atteint18,7/24,1cm du centre de référence ; deux contacts/jugements et une
résolution ne suffisent donc pas à valider le rendu. Correction du corps : éclat sur l’arme,
peau/tenue conservées,10tests /111assertions ciblés verts ; UI en cours. Nouveau film requis.

Garde courbe source`49e2adb9`, run`50341029178` : sixPNG relus, projection à1280×720 ;
film reçu sans nouvelle revendication de revue. Les tangentes lissées ne suffisent pas :
relier quatre poitrines de deux rangs garde un front en accordéon. Témoin rejeté
`garde_lointaine/essai_front_ondule/`. Nouveau secteur régulier couvrant les vraies cibles,
bords intérieur/extérieur encadrant les deux rangs :5tests /216assertions et contrôle
headless3,63s conformes ; couverture angulaire/radiale/verticale vérifiée dans le reçu.
Aucun changement des coûts, dégâts, cibles ou de l’initiative. Nouveau rendu requis.

## Essais écartés

- Pied arrière coupé : cadrage sur vrais pieds/tête et extrêmes des pas, au FOV défensif.
  Témoin `duel_adulte/essai_defense/`.
- Cercle au-dessus de la tête fléchie : Head réel+12 cm remplace la hauteur théorique.
  Témoin `duel_adulte/essai_cercle_tete/`.
- Retour caméra trop tôt : attendre la récupération, même si l’attaquant tombe.
  Témoin `essai_retour_camera/`, correctif `cadrage_valide/`.
- Trait du père fonctionnel, mais garde étirée et menu photographié en plein fondu :
  `projection_lance/essai_fente/`. Le banc attend le vrai alpha du panneau et refuse alpha≤0,99.

Chaque défaut fonctionnel a sa régression. La réaction d’attaque est consommée au contact :
un dégât ultérieur ne rejoue plus le pas de Percée. Éclat/ralenti de parade parfaite préservés.

## Programme suivant en cours

Trait du père : projection adulte depuis la vraie pointe, aucun déplacement du porteur,
un contact, coût35 inchangé ; autres âges/2D gardent leur présentation.
Garde adulte : repos du même modèle mélangé à65% à la parade ; pieds0,55 m contre0,97 m,
bassin+0,19 m, prises remontées. Cuisson60 Hz des poses, sans revendiquer60 FPS.
Garde et annonces source`1c6ca4bd` désormais relues dans le film consolidé.
Lots suivants : caméras propres aux trois contacts et concentration du fer de Trait du père.

## Validation et limites

Source `f0de413d` : **193 tests GUT /12 605 assertions**, 37 scripts dans une
suite commune unique ; rapport dans `art/animation/duel_adulte/validation/`.
**83 tests Python** de preuves réussis. Projection headless4,20 s, coût35 et dérive nulle ;
duel complet22,68s/victoire. Pas de nouvelle règle de dégâts/progression.
Les doigts conservent la pose de prise, l’annonce lumineuse vise l’arme plutôt que le corps,
et le Serment entre/sort par la vraie garde du menu. Films source1c6ca4bd relus et archivés pour ce pilote ; les nouveaux cadrages et la
concentration du fer sont des lots ultérieurs encore en validation native.

1302 fichiers de code≤400lignes ;1870données valides. Assets inchangés et conformes :
370,6 Mo3D+14,5 Mohaut+92,6 Mo2D. Les deux nouveaux textes d’annonce sont FR/EN.

Doigts et gestes encore perfectibles, portrait adulte absent, extension aux groupes/autres
armes à faire. Serment isolé, sans coût ni déblocage canonique. Aucune équivalence à
Expedition33, validation téléphone, campagne complète, nuit ou mesure FPS revendiquée.
Avertissements de ressources retenues à la fermeture de certains tests encore présents.
PR#340 fermée sans fusion ; aucune réouverture ni fusion effectuée.


## Revue native du sabre B et du front régulier

Sabre source`bd831c97`, run`50345590772`, artefact`17249342373` :9PNG,
film7,83s muet, aperçu entier1image/s et contacts3,9–4,9s à6images/s relus.
Agent UI :9PNG et témoin A comparés. Périmètre UI accepté :portrait adulte, verdict compact
à droite,54/58 regroupés, aucun corps blanc. Archive`ui_combat/sabre_v2/`.
La chorégraphie conserve une réserve majeure :Kamé masque le torse du garde aux contacts,
proximité et angle à reprendre. Le contrat technique seul ne clôt pas ce défaut artistique.

Garde source`6d902584`, run`50344401095`, artefact`17249580247` :6PNG,
film4,47s muet, aperçu entier3images/s et trajet2,2–2,65s à10images/s relus.
Front régulier accepté pour sa géométrie, couverture réelle des deux rangs et corps/réactions.
Coût40, quatre dégâts, quatre retards d’initiative et retours au contrat.
Archive`garde_lointaine/front_regulier/`. Front encore trop ténu sur décor chaud :passe
artistique encore requise avant d’accepter la puissance visuelle. Éclairage entre captures
non contrôlé, donc aucune comparaison de matériaux/lumière revendiquée.

## Masse : intégration avant validation native

Source`fb2b3065` :4tests/92assertions, six vraies attaques×1/×2.
Contrôle de cadrage supplémentaire :1test/1515assertions, pieds/têtes/tête d’arme sur21poses,
16:9 et2340:1080. Régression lance/sabre :11tests/125assertions.
Captures locales headless14,34s,3actions, coût0/30/30,15reçus de poses :ce n’est pas un rendu.


## Consolidation des trois armes et de l’UI source888d8cf5

Suite commune unique :44scripts,226tests,17 552assertions,317,862s, aucun échec.
94tests Python de preuves ;1319fichiers≤400lignes,1874données valides, assets conformes.
Rapports dans`duel_adulte/validation/`. Les quatre parcours 3D headless/Dummy réussissent :
prologue(8,69s),ch1(14,67s),ch7(70,37s),palaisch14(18,51s), sauvegarde/rechargement compris.
Le premier prologue avait atteint le bout mais échoué à l’écriture du profil de test ;
relance autorisée sur ce seul profil réussie, sans correction du code. Ces parcours ne sont
pas une revue graphique, un essai humain, toute la campagne ou une mesure FPS.
Suite globale :197ObjectDB/26ressources retenus à la fermeture, uneAPI GUT dépréciée.
La suite isolée masse/sabre11tests/1731assertions ne produit plus ces rétentions après
suppression du cycle des observateurs de contact ; les autres rétentions restent ouvertes.
Les soutiens UI affinés888d8cf5 n’ont pas encore leur preuve native.


## Front royal accepté, essais masse et sabre avec réserves

Garde source`b2dc1ff9`, run`50349069846`, artefact`17249543641` :6PNG,
film4,47s sans audio, aperçu entier3images/s(14images) et2,3–2,85s à10images/s(6images)
relus. Pilote de base accepté :un front régulier ivoire/turquoise, lisible jusqu’au contact,
extinction indépendante de la résolution, quatre vrais dégâts/réactions/retards, coût40.
Archive`garde_lointaine/native_v1/`. Pas de comparaison d’éclairage contrôlée ni de validation
pour toute cible/arène ou niveau supérieur.

Masse source`61ab8ec4`, run`50348348811`, artefact`17250528681` :15PNG,
aperçu entier1image/s(17images) et contrat natif16,83s muet relus ; agent UI15PNG.
Essai rejeté artistiquement :masquage du torse, préparations trop proches, état aussi grand
que les dégâts, ancienne fente du garde. Témoins`duel_masse/essai_cible_masquee/`.
Corrections réunies source`10376bfe` :préparations réellement différentes, buste du garde,
caméras, contacts surSpine2 et états secondaires ; nouvelle preuve en cours.

Sabre source`db8c3ac3`, run`50348755941`, artefact`17250067304` :9PNG en planche,
deux contacts1280px relus. Cadrage au contact accepté, mais ancienne lance de garde encore
intrusive. Témoins`duel_sabre/cadrage_distinct/`. Film non revendiqué relu ni fluide sur
ces seules images. Garde redressée et UI de10376bfe à revoir ensemble.


## Matières de contact de la masse — avant preuve native

Choc compact, fracture facettée et impulsion elliptique sont branchés au vrai centre de
la tête de masse. Les effets passent par`BattleFx.spawn`, donc le banc sans particules
les supprime intégralement. Mode`--masse --effets` explicite, reçu marqué avec effets et
sans_particules=false. Il mesure un seul effet correspondant à chaque geste, son écart
au fer, les formes et la lumière ; le contrôle ne remplace pas la lecture de l’image.
Suite21tests/5820assertions(3scripts),27,742s, aucun avertissement ObjectDB/ressource en sortie.
Faible/réduit, effacement et absence de changement du RNG de combat vérifiés.
Banc headless14,33s, trois contacts et écart d’origine nul ; preuve graphique encore à faire.


## Reprise du 19/12 : sabre trois quarts et masse sans particules

Sabre source `08e11e81`, run `50541924772` : trois PNG relus. Masquage du torse du garde corrigé aux deux
contacts. Réserves : lame presque invisible (coup 1), bras gauche tronqué (coup 2). Archive
`duel_sabre/native_trois_quarts/`.

Masse source `08e11e81`, run `50540421130` : six PNG relus (approche et contact des trois gestes), film 17,00 s muet.
Garde non masqué ; rejet artistique du poids (tête petite et pâle, manche fin) et contacts Frapper/Fracas voisins.
Archive `duel_masse/native_sans_particules/`. Aucun film relu en entier.

Masse, fer sombre source `9ad547f0`, run `50545219921` : deux contacts relus ; tête plus lisible (bagues de laiton), poids encore moyen, Frapper/Fracas voisins. Archive `duel_masse/native_fer_sombre/`.

Masse, Frapper latéral, run `50553975137` : deux contacts relus ; Frapper et Fracas distincts, Frapper raide et tête à demi masquée. Archive `duel_masse/native_frapper_lateral/`.
