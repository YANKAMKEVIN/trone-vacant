# Audit des animations de toutes les techniques

Audit statique du 12 décembre 2026, sur la branche `codex/correction-audit-six-problemes`.
Actualisé après rebase sur `main` : `31e666ae7595e2c0e4a54e22e7329152913ff0ef`.
Les commits de formation et d’audit sont conservés séparément sur cette base.
Aucun comportement du jeu n’est modifié par cet audit.

## Périmètre et méthode

**225 fiches : 223 dans le catalogue principal et 2 dans le défi de formation.** Elles
comprennent 65 frappes, 46 techniques, 22 voies, 15 liées, 76 actions ennemies et 1 fiche
objet. Ce nombre inclut soins, protections et variantes d’armes ; ce ne sont pas 225 attaques
accessibles simultanément à un personnage.

`tools/audit/animations.py` lit les données, reproduit l’ordre de résolution de
`BattleStaging.plan_for` et exporte une ligne par fiche en CSV, avec le plan complet et les
contextes de lanceur en JSON. Les affectations viennent des profils, des maîtrises, des
participants des liées et des prêts d’entraînement. Les références ailleurs dans `data/`
sont conservées. Les empreintes SHA-256 des sources rendent le relevé traçable.

Les familles du tableau sont celles du plan sans arme de contexte ni imprégnation dynamique ;
les variantes par arme déclarée du lanceur sont dans `contextes`. Les clips des liées y
concernent le rôle **acteur** ; les gestes du partenaire sont détaillés séparément dans
`gestes_par_role`. Une affectation indique une possibilité déclarée, pas une preuve de
présence dans chaque chapitre. Les conditions de déblocage, la langue et l’âge ne sont pas simulés.

Il s’agit d’un **audit des données et du routage du code**, pas d’une validation visuelle des
225 animations. Les noms de clips communs sont déclarés dans la configuration ; le chargement
SCN, le retargeting de chaque os, la prise de l’arme et le contact des mains restent à filmer.
Les alertes sont des points de production à examiner, pas autant de bugs visuellement confirmés.

## Ce qui existe déjà

- 24 familles de présentation, plus les liées : armes, éléments, soin, protection, appel…
- 35 surcharges par technique : effets, caméra, geste ou anticipation.
- 15 liées avec une chronologie dédiée. Elles ont bien leur mise en scène ; leurs gestes
  utilisent les mêmes briques corporelles que les autres actions.
- 11 usages de clips communs humains, dont **6 offensifs** : `frappe`, `frappe_lance`,
  `frappe_sabre`, `frappe_masse`, `tir`, `incantation`. Les 5 autres couvrent parade, esquive,
  coup reçu, chute et victoire.
- Des attaques natives pour les créatures et des nuées animées par shader.
- Des partitions ennemies avec feintes et coups au sol, des effets et sons à chaque contact.

Hors liées, les plans se répartissent en 86 `melee`, 18 `estoc`, 34 `tir`, 29 `incantation`,
21 `soi`, 12 `bond` et 10 `cri`. Ce sont des routes de présentation, pas autant de clips.
**Le socle existe ; l’identité gestuelle par technique reste limitée.**

## Constats prioritaires

| Priorité | Constat vérifiable | Exemples et conséquence | Travail proposé |
|---|---|---|---|
| Corrigé L0 | La vitesse de Kamé était ignorée par son OneShot | Une branche de vitesse propre au combat suit maintenant ×1/×1,5/×2 | Régression sur la pose des hanches réellement échantillonnée |
| Corrigé L0 | Les incantations étaient relancées avant un contact immédiat | Un seul clip, attendu au marqueur ; prédiction 2D et 3D cohérente | Phase du clip de Soin/Foudre et bilan unique vérifiés aux trois vitesses |
| Corrigé L0 | Le contact des liées ne suivait pas leurs gestes | Derniers gestes du duo alignés ; seul le temps de récupération peut se resserrer | Chronologies du catalogue, phase du partenaire et estoc porté vérifiés |
| P1 | Le clip de frappe est choisi par nom exact d’arme, puis repli sur `frappe` | 15 fiches ont au moins un contexte d’arme sans alias spécialisé. Bâton, lance courte, marteau, dagues et sabre de Ramata peuvent perdre leur gestuelle de famille | Définir les alias cohérents, puis les variantes réellement nécessaires |
| P1 | `frapper_garde` n’a pas d’arme et plusieurs gardes n’ont pas de liste `armes` | « Coup de lance » prend la famille `coup` et le clip horizontal générique chez ces profils | Déclarer l’arme et contrôler sa tenue, l’estoc et la protection du bouclier |
| P1 | Le tir humain partagé vient de `shooting_arrow.fbx` | 7 fiches ont un contexte fronde ; Jet de pierres et Double jet jouent aussi ce clip | Séparer arc, fronde et lancer à la main ; ajouter départ de projectile et récupération |
| P1 | Les coups suivants reprennent `_attack_clip`, qui dépend de l’arme, dans `PartitionPlay.play_rest` | 12 fiches multi-coups hors liées. Une chaîne de foudre ou un Double jet peut reprendre une frappe de mêlée aux temps suivants | Choisir le geste de chaque temps ; créer une continuité plutôt que redémarrer un clip |
| P1 | `soi` et `cri` font surtout varier position et échelle du corps | 31 plans hors liées : garde, ralliement, protections et cris | Gestes de bras, ancrage des appuis, respiration ; limiter l’effet de gonflement du corps |
| P1 | Les coups au sol sont signalés par une onde à l’impact | 10 fiches : Boutoir, Roulade, Art du palais… Le premier geste dépend de la famille ; les temps suivants réutilisent la frappe | Une anticipation corporelle identifiable pour saut, feinte et coup normal, visible sans texte |
| P2 | Des profils n’ont pas de figure déclarée | 12 profils touchent 27 fiches dans les contextes recensés ; exemple : Néné, Tamo, Tano, Coumba | Compléter les figures avant d’évaluer leur animation et sa prise d’arme |

Les trois constats P0 ont été corrigés dans des commits séparés après l’audit. Les régressions
ne reposent plus seulement sur des signaux : elles vérifient la pose échantillonnée, la phase
du clip d’incantation et le déplacement réel de l’estoc. Cela ne remplace pas une relecture
visuelle de la prise d’arme et des mains pour chaque modèle ; les P1/P2 restent à traiter.

### Coups logiques, toucher et animation : trois nombres différents

- `danse_des_lames` : 4 coups logiques, 3 touchers offensifs au maximum [D].
- `vent_des_cretes` : 4 coups logiques, aucune partition ennemie dédiée ; `chapardage` en a 2
  sans partition dédiée. Le moteur défensif prend alors sa partition par défaut à un temps.
- `lance_d_orage`, `lame_fantome`, `tourbillon` : respectivement 3, 4 et 2 coups logiques,
  mais un seul toucher de liée [D]. Ce choix existant ne constitue pas un bug en soi.

Une chorégraphie doit représenter le sens de l’action, même si le nombre d’entrées du joueur
reste volontairement inférieur au nombre de coups. Le nombre de cibles n’est pas assimilé
au nombre de coups : « deux pierres » ou une zone ne deviennent pas deux frappes par déduction.

### Cas du défi de formation

`pratique_rallier` prend la garde générique (`soi`), et `pratique_salve` une frappe large
portée par le seul meneur. La puissance dépend bien des membres debout, mais le directeur
ne déclenche pas actuellement une animation de contribution sur chacun d’eux. Le prochain
lot doit montrer le signal du meneur, la préparation du tireur et le contact collectif,
sans ajouter de nouveaux dégâts ni changer les règles du défi.

## Lots proposés pour couvrir tout le catalogue

Les lots sont une proposition de production, pas de nouvelles règles de combat. Chaque
fiche possède un lot principal dans le CSV ; certaines réutiliseront les acquis d’autres lots.
Les créatures et profils sans figure passent dans L6, même s’ils ont aussi une partition.

| Lot | Fiches | Objectif | Critère de sortie |
|---|---:|---|---|
| L0 — contacts et horloges | transversal | Kamé accéléré, incantations, chronologies des liées, gestes par temps | Pointe/main, projectile, son et effet coïncident à ×1/×1,5/×2, sans cercle pour masquer l’écart |
| L1 — armes au contact | 48 | Estoc, taille, balayage, écrasement ; alias puis variantes par arme, combos continus | Deux techniques proches se distinguent par préparation, trajectoire ou rythme ; pieds ancrés |
| L2 — tirs et lancers | 24 | Arc, fronde, pierre et autres projectiles | Arme tenue correctement, projectile libéré par le geste, récupération lisible |
| L3 — voies et soutien | 51 | Soins, remparts, voiles, liens, appels, cris, ralliements et objet | Le rôle de l’action est lisible dans le corps, avec des poses et une fin propres |
| L4 — séquences ennemies | 13 | Feintes, frappes hautes/basses, phases et signatures de chefs humains | La réaction attendue se reconnaît avant l’impact ; chaque temps possède son geste |
| L5 — attaques liées | 15 | Chorégraphies de duo, passage de relais, contacts et retour en garde | Les deux corps participent réellement et le point culminant correspond au contact |
| L6 — créatures et figures manquantes | 74 | Quadrupèdes, ailes, serpents, nuées, mannequins et profils à compléter | Morsure, griffure, charge et attaque spéciale restent propres à l’anatomie |
| **Total des lots principaux** | **225** | **Catalogue entier** | Aucune fiche oubliée |

Le correctif transversal **L0 est implémenté**. Suite recommandée : **L1/L2, L3, L4/L6 et L5**. Les lots ne sont pas limités à six
attaques. Les six clips existants sont un socle à enrichir et à réutiliser intelligemment ;
il n’est pas nécessaire de fabriquer 225 clips indépendants.

### Validation à prévoir pour chaque technique

Filmer anticipation, contact(s), récupération, retour et interruption sur les modèles
concernés, enfants/adultes lorsque nécessaire. Vérifier les vues alliée/ennemie, première et
seconde ligne, cibles multiples, parades, esquives et sauts. Relire le geste avec les effets
réduits, à 30 et 60 images/s et aux trois vitesses ; conserver le budget du S21 au niveau moyen.
Ajouter une régression pour chaque correctif effectif. Aucun essai téléphone n’est demandé
pour cet audit, conformément à la consigne de Kevin.

## Limites de l’outil et suite

Trois fiches n’ont pas de lanceur déduit des profils et maîtrises : `lancer_torche`,
`foudre_des_conduits`, `garde_de_fer`. Les références brutes figurent dans l’inventaire ;
leur absence d’affectation déduite ne prouve pas qu’elles sont inutilisées.

Le relevé concerne prioritairement la 3D. **La conclusion 2D a changé après mise à jour :**
`main` contient maintenant `CombatPoses2D`, avec trois planches de combat dédiées : Kamé à la
lance, Fatou au couteau et les soldats (`garde_essomba`, arme `*`). Chaque planche déclare garde,
élan, frappe, parade, touché et victoire. Les fichiers sont présents et le script les recense
dans `planches_combat_2d`. La frappe peinte est programmée autour du marqueur d’impact et tient
avant le retour en garde. Sans planche de combat adaptée, le grand pas de la marche reste le
repli ; ces autres personnages et armes restent à couvrir. Les nouveaux clips 3D ne remplacent
pas leurs poses peintes. Le choix `*` des soldats est une planche générique de lance, pas une
prise d’arme différente pour chaque équipement.

Le poteau et le mannequin sont désormais déclarés `immobile` : le directeur garde leur cible
de déplacement à leur position. Les problèmes d’horloge de Kamé, d’incantation et de chronologie
des liées constatés sur cette base ont depuis été corrigés dans les commits L0. Le rebase conserve aussi le
Déséquilibre désactivé dans le récit (activé explicitement dans l’arène), les plaques sous les
annonces défensives, le fond limité au contenu et le placement rapproché des plaques voisines.

Reproduction :

```sh
python3 tools/audit/animations.py --sortie build/audit_animations
```

Pour les liées, la colonne `geste` indique `chronologie_liee` : les temps du JSON sont ceux
écrits dans les données. `LinkedPlay` et `BattleChoreography` les recalent à l’exécution sur
les clips/poses des vrais lanceurs. Le geste hérité de la famille dans le plan brut n’est pas
celui qui s’exécute. Le CSV indique ce recalage dans `recalage_liee_runtime`.

Sorties : `inventaire_animations.csv` (225 fiches), `inventaire_animations.json` (plans,
contextes, gestes du duo, alertes et empreintes des sources). L’outil ne modifie aucun fichier
source ni sauvegarde et ne nécessite ni Godot, ni réseau, ni génération payante.

## Vérification après rebase

Import Godot sans erreur de script ; 76 tests ciblés réussis, 3 821 assertions (28,835 s),
y compris les poses de combat 2D et la régression qui garde les annonces de défense au-dessus
des plaques de formation. Contrôles de taille, données, budget, personnages, traduction et
version réussis. L’export conserve 225 identifiants uniques et trois planches 2D présentes,
avec six poses chacune. Ces contrôles ne sont pas une revue visuelle des 225 techniques.

## Suivi du lot L0 (13 décembre 2026)

Les horloges de Kamé, incantations et liées sont corrigées ; le contact attend aussi le tween
réel lorsque celui-ci finit une image plus tard que prévu. La régression injecte un mouvement
ralenti et vérifie que les effets eux-mêmes attendent le corps. Suite finale : 1 692 tests,
127 901 assertions ; six tests à 30 i/s, 54 captures natives et APK vérifié. Les nouvelles
animations par arme, les enchaînements distincts et les gestes de soutien restent à produire.
Détails et preuves : `ressenti_combat.md`. L’export retire les deux alertes devenues obsolètes
et signale le recalage des chronologies liées à l’exécution.

## Gestes par arme et technique (13 décembre 2026)

Le relevé initial ci-dessus est conservé comme état de départ. Le moteur dispose désormais
de 25 profils squelettiques et 225 fiches de mouvement, détaillés dans
[Gestes par arme et technique](animations_armes_techniques.md). Les contextes exportés portent
`profils_mouvement`, durée et amplitude ; les plans résolus tiennent compte de ces recettes.
La fronde ne reprend plus le corps ni le son de l'arc. Les coups suivants choisissent leur
geste et leur projectile ; les soutiens peuvent jouer un vrai clip ; les duos conservent le
recalage du contact. Le projectile part du squelette quand un os compatible existe.

Les alertes de reprise systématique de mêlée, d'alias absent et de transformation sans clip
pour les soutiens couverts ne sont plus produites. Les alertes sur les figures absentes,
les partitions ennemies non dédiées et le nombre de saisies restent pertinentes. Une fiche
multi-coups n'impose pas de nouveaux timings : les règles existantes restent conservées.
Les poses peintes 2D et les nuées n'acquièrent pas de nouvelles images par cet outil.

La qualité artistique finale reste distincte de la couverture : armes 3D/prises encore
manquantes, modèles absents et chorégraphies originales à produire. Les captures natives
échantillonnent 17 cas ; elles ne certifient pas visuellement les 225 fiches.

## Matrice tactique et mouvement (16 décembre, plan qualité)

L'export existant relie désormais coût d'Énergie, poids de l'action, description source et
mécanique complète aux colonnes de cible, porteur, profils corporels et clips déclarés.
`mecanique` reste un objet dans le JSON et un JSON lisible dans sa cellule CSV : variantes,
effets, conditions et coefficients ne sont pas perdus dans une étiquette de rôle simplifiée.

Commande : `python3 tools/audit/animations.py --sortie build/matrice_qualite`.
225 fiches et 225 identifiants distincts vérifiés. Échantillon relu : Frapper à la lance
(coût 0), Percée (25, ignore 30 % de défense), Balayage (30, cible et voisine), Soin,
Rempart et Lance d'orage. Les coefficients bruts de soin/protection ne sont pas des points de
vie garantis : l'exécution et les caractéristiques interviennent dans le résultat.

85 descriptions source sont vides : 44 frappes de base et 41 actions ennemies. Aucune voie,
technique ou liée n'est dans ce groupe. Ce constat ne prouve ni texte d'aide manquant dans
le menu, ni attaque inutile. Le rôle, le risque et la silhouette restent à juger en contexte,
notamment sur les techniques effectivement accessibles au joueur. Aucun équilibrage modifié ;
les profils communs ne sont toujours pas présentés comme 225 animations originales distinctes.
