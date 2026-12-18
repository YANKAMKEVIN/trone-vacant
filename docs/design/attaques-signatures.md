# Attaques signatures — premier pilote 3D

Direction validée par Kevin le 18 décembre : Expedition 33 reste la référence de qualité
pour le rythme et la sensation ; pouvoirs visibles et armes immédiatement reconnaissables.
Même branche, commits distincts, sans fusion. Tests sans fenêtre locale ni son.

## Ordre de travail

Le premier pilote Percée/Foudre a été livré puis arrêté à la demande de Kevin.
Le 18 décembre, Kevin autorise désormais le [programme complet de 90 améliorations](programme-combat-90.md),
jusqu’à demande d’arrêt. Achever le duel et l’UI en cours, puis avancer les signatures
ci-dessous par lots testés et relus. L’ancien arrêt du seul pilote ne limite plus ce programme.
Le choix de l’arme doit changer le geste, le rythme et le rôle tactique, pas seulement la teinte.
Le critère visuel : masquer le menu et reconnaître l’arme, le geste et la force du contact.

## Pilote : Percée, imprégnation de foudre

Kamé seul, vraie lance et vrai squelette. Technique existante : coût 25 Énergie, puissance120,
ignore 30 % de Défense, variante de Commandement inchangée. Conditions d’accès du récit et
activation de l’imprégnation conservées. Pas de nouveau pouvoir donné au prologue.
La Foudre possède déjà sa traversée des Boucliers et une chance de Paralysie de 20 % avant
maîtrises : rendre cette menace lisible sans changer ces règles dans la passe artistique.
La Lance d’orage reste une attaque liée de Kamé et Sika, débloquée plus tard ; elle ne devient
pas une technique solo. La lire comme première proposition solo aurait contredit ses règles.

Le pilote `SpearStorm3D` ajoute un habillage local à Percée/Foudre sur la vraie lance de
Kamé, sans modifier la mise en scène partagée ni appliquer ces effets aux soutiens.
Régressions et preuve native relue dans [le bilan](../qa/percee-foudre-3d.md).
Les quatre phases ont été implémentées et contrôlées ; arrêt demandé après ce pilote.

Réglages de présentation [D] à contrôler en mouvement :
- préparation lisible, appuis abaissés et pointe tenue à deux mains ; charge concentrée sur
  le fer et le manche, d’abord contenue, sans écran blanc ni nuage masquant les doigts ;
- propulsion brève, trajectoire de lance linéaire et précise ; le geste conserve sa lisibilité
  physique, y compris sans les effets ;
- décharge brève au vrai contact, raccordée à la pointe et au corps de la cible, avec une
  silhouette de recul distincte ;
- récupération complète et retour à une garde prête, sans glissement ni téléportation.

Caméra basse gardant l’arme, les corps et les pieds ; rapprochement mesuré au contact.
Aucun bouleversement des timings actifs, de la résolution unique des dégâts ou des parades.
Respect des mouvements réduits et du niveau graphique. Aucun faux film hors du moteur.

Preuve attendue : Frapper ordinaire puis Percée imprégnée dans la même vraie cour, vrais
personnages et HUD, ×1 et contrôle ×2. Examiner anticipation, déplacement, contact et reprise.
Des étincelles supplémentaires seules ne suffisent pas à accepter le pilote.

## Familles suivantes proposées

- Épée/sabre : fluidité, coupes aux directions distinctes, enchaînement et riposte.
- Arme lourde : engagement, préparation plus massive, chute de poids et rupture de garde.
  La hache évoquée dans la discussion est une piste de cette famille, pas une nouvelle arme
  ajoutée implicitement à l’équipement canonique de Kamé (lance, sabre, masse).

Les noms « Percée du Souffle », « Danse des échos » et « Sentence de terre » de la discussion
restent des propositions ; aucun renommage, chiffre d’équilibrage ou déblocage nouveau n’est
considéré implémenté par ce document.

## Fiches artistiques prioritaires — programme de 90 points

Ces choix de présentation [D] prolongent les techniques canoniques. Les colonnes décrivent
une cible de fabrication, pas une validation. Aucun nom, coût, effet ou déblocage nouveau.
La hache ne remplace pas implicitement la masse existante de Kamé.

| Technique existante | Distance et intention | Préparation et exécution | Contact, caméra et récupération |
|---|---|---|---|
| Frapper/lance | Contact précis ; atteint le second rang selon les règles | Garde tenue, recul bref des mains, estoc court | Pointe lisible au torse, choc sec, plan à deux corps puis garde entière |
| Percée | Contact engagé ; percer la défense | Appuis abaissés, charge contenue sur le fer si imprégnation, bond court | Estoc profond, réaction de recul ; aucune retraite avant fin du geste |
| Balayage | Contact latéral ; cible et voisine | Rotation du bassin, pointe basse puis arc transversal | Réactions latérales distinctes sur les vraies cibles, caméra lisant la largeur |
| Trait du père | Projection depuis la position de Kamé | Deux mains, fer ramené puis tendu ; trait turquoise/ivoire et filaments | Trajet du vrai fer à la cible, contact bref, retour ancré ; pilote adulte implémenté, rendu attendu |
| Cercle de lance | Projection circulaire vers le groupe adverse | Manche vertical puis grand cercle contrôlé, départ de vague au niveau de la lance | Arc qui atteint les cibles réelles ; silhouettes conservées, arrêt progressif de rotation |
| Garde lointaine | Onde frontale de mise à distance | Lance tenue en travers, appuis larges, poussée du corps | Front lisible vers les ennemis, absorption puis retour ; retard canonique dans la file, garde protectrice retrouvée |
| Danse des lames | Quatre contacts sur les cibles réellement choisies | Coupes de directions différentes, déplacements courts entre les cibles | Un contact visuel par temps ; trajectoires et cible suivantes lisibles, dernier arrêt stable |
| Riposte | Préparation sur soi, futur contre-coup | Mise en garde resserrée, arme légèrement décentrée pour laisser lire le piège | Aucun faux impact offensif au lancement ; retour en garde vigilant, contre-coup au vrai déclenchement |
| Fracas | Contact lourd et rupture d’armure | Poids abaissé puis arme haute, engagement plus lent du bassin | Impact bref et dense, fragments stylisés, cible pliée ; relever réellement la masse |
| Coup de tambour | Contact et retard dans la file | Balancement pendulaire et frappe rythmée de l’arme lourde | Onde courte au choc ; mouvement de la file explicite, pas de faux recul de rang |
| Foudre/Sika | Magie à distance, paralysie possible | Main guidant l’énergie puis geste vertical, silhouette différente de Kamé | Éclair ramifié et local ; cible visible, ramifications s’éteignant avant le retour |
| Aile de brume/Sika | Appel affectant les ennemis, une fois par combat | Bras ouverts et apparition progressive d’une silhouette de héron de brume | Passage ample au-dessus du terrain, ennemis voilés selon l’effet réel ; dissipation laissant le terrain visible |

Chaque fiche devra être complétée par les temps exacts du clip, les images de poses,
les marqueurs du moteur, la caméra, l’effet et la réaction constatés dans une preuve native.
Le [catalogue technique](inventaire-attaques.md) permet de retrouver les autres attaques.

## Fabrication suivante : Cercle de lance adulte

Technique canonique :40Énergie, lourde, puissance75, tous les ennemis ; Commandement
peut Ralentir selon le catalogue. La présentation ne change ni ces valeurs ni les cibles.
Le choix artistique [D] : préparation verticale puis coupe en éventail sur place ; un
croissant effilé par cible réellement résolue, contrairement au trait axial unique du père.
Le fer reste tenu ; aucune lance physique n’est jetée et aucun bond ne rapproche le porteur.

| Temps de clip proposé [D] | Corps et arme | Effet et caméra |
|---|---|---|
|0–0,35s|Repart de la vraie garde, hampe montant presque à la verticale|Plan ouvert gardant le fer et les appuis ; concentration contenue|
|0,35–0,65s|Mains ramènent la lance sur le côté, bassin et torse engagent la coupe|Filaments au fer, aucun écran blanc|
|0,65–0,90s|Accélération et coupe transverse ; deux mains sur le manche|Émission du ou des croissants depuis la vraie pointe|
|0,90–1,15s|Continuation de la coupe, arrêt amorti|Chaque trajet finit sur sa vraie cible au marqueur de contact ; pas de cibles décoratives|
|1,15–1,85s|Retour progressif à la garde, appuis stabilisés|Extinction brève des résidus, aucun retour de caméra avant récupération|

Le geste est maintenant fabriqué avec ces repères ;53tests ciblés et banc headless4,57s
conformes. Prise maximale1,54mm à120Hz ; film natif du groupe encore à produire.
Cette validation technique ne constitue pas l’acceptation artistique du geste.
La vague partage la palette ancestrale turquoise/ivoire, mais sa courbe et sa préparation
la distinguent du Trait du père. Les versions basse/réduite conservent les contacts et
suppriment les détails secondaires. Les attaques physiques gardent leurs contacts courts.

Acceptation : vraie action à1 puis4cibles, ×1/×2,40Énergie consommées, une seule résolution
logique, un trajet par vraie cible et aucune dérive de racine. Mesurer la prise sur tout le
clip, tester la priorité de chute, puis relire un film natif avec menu et adversaires réels.
Le cadrage doit inclure la lance verticale, les pieds et le groupe. Les gardes de groupe
et le raccord vers le nouveau geste demandent une vérification dédiée ; le pilote en duel
ne les valide pas. Aucun modèle de personnage ou ennemi provisoire n’est ajouté.

## Fabrication — Garde lointaine [D]

Coût40, puissance60, tous les ennemis, recul0,6 du délai normal : le moteur décale
l’initiative, il ne change pas les rangs avant/arrière. La description narrative « un rang »
n’est donc pas simulée par un changement permanent de position. Aucun déblocage ajouté.

Préparation : ramener la hampe en travers, abaisser le bassin et charger les appuis.
Exécution : pousser les deux mains ensemble vers l’avant au marqueur0,82s, corps engagé.
Un front en secteur régulier est borné par les angles/distances des destinations réelles ;
ses deux bords or/turquoise encadrent les deux rangs, sans relier les poitrines en accordéon.
La version basse conserve un seul bord. Pas de mur opaque, pas quatre copies, pas de disque au sol.
Contact : pas d’absorption24cm pour les gardes, sans torsion de coupe ; reprise0,55s,
retour en garde du héros à1,70s. Prise cuite vérifiée à120Hz, règles du combat conservées.
Cette fiche définit la fabrication ; elle ne vaut pas acceptation du rendu natif.

## Fabrication suivante — les trois gestes de masse [D]

Lance : précision et prolongement. Sabre : deux coupes liées et vitesse. Masse : poids,
compression et arrêt. La masse canonique n’est pas renommée en hache. Ses trois gestes
ne doivent pas devenir trois couleurs du même écrasement. Cette fiche prépare le lot ;
les temps ci-dessous sont des réglages de présentation proposés, pas des clips validés.

| Technique | Règle conservée | Silhouette et direction | Temps proposés et réception |
|---|---|---|---|
| Frapper/masse |0Énergie, lourde, puissance130, un coup, brise le Bouclier|Charge près de l’épaule, masse haute, chute oblique compacte ; aucun halo magique au repos|0–0,30s : poids ;0,30–0,55s : lever ;0,55–0,78s : accélération ; contact0,78s ; suivi puis retour jusqu’à1,45s|
| Fracas |30Énergie, lourde, puissance110, un coup ; Armure brisée100%, brise le Bouclier|Prise rapprochée à deux mains, arme au-dessus de l’épaule opposée ; descente verticale engagée vers le torse, pas dans le vide au sol|0–0,35s : ancrer ;0,35–0,70s : monter ;0,70–0,96s : abattre ; contact0,96s ; absorption et relève jusqu’à1,90s|
| Coup de tambour |30Énergie, lourde, puissance90, un coup ; retard0,6 du délai normal|Balancement pendulaire bas, bassin entraînant une frappe latérale ; une onde courte au contact exprime l’impulsion rythmique|0–0,30s : suspendre le poids ;0,30–0,52s : balancer ;0,52–0,72s : frapper ; contact0,72s ; arrêt puis retour jusqu’à1,60s|

**Prise et corps.** Garder les mains sur le manche ; pour les prises à deux mains,
écart proposé18cm, mesuré sur l’arme réellement équipée. La tête lourde doit conduire
l’arc, le torse suivre et le bassin absorber ; les bras seuls ne font pas tourner le corps.
Les appuis ne glissent pas pour récupérer la masse. Le bond d’approche précède le geste,
et le retrait attend la relève complète. Aucun coup supplémentaire à la récupération.

**Contact et réaction.** Mesurer la tête de la masse contre le torse du vrai garde,
pas la pointe d’une arme fictive. Frapper : compression brève et petit recul. Fracas :
flexion plus profonde et arrêt dans les appuis, petits éclats d’armure stylisés au contact.
Tambour : absorption latérale distincte, puis déplacement de l’icône dans la file selon
l’effet réel ; aucun changement permanent de rang. Une chute prime sur toute reprise.

**Effets.** Palette courte : laiton/ivoire pour le contact, poussière ocre pour les appuis.
Fracas porte de petits fragments denses ; Tambour une impulsion basse et courte.
Pas de grandes étoiles blanches génériques, d’écran blanc ou de disque masquant les pieds.
Les effets suivent le vrai point de contact et s’éteignent avant le retour en garde.
Le niveau bas réduit les fragments et les lumières, jamais le nombre de contacts logiques.

**Caméra.** Frapper reste un plan lisant deux corps. Fracas baisse légèrement le regard
pendant la montée, puis garde tête de masse et deux personnages au contact. Tambour ouvre
la largeur pour l’arc pendulaire et son absorption. En mouvements réduits, pas de balayage
rapide de caméra ; mêmes marqueurs et fenêtres offensives. La hauteur de la masse levée
entre dans les limites du cadre au même titre que les pieds.

**Preuve exigée.** D’abord trois gestes sans particules, puis même séquence avec effets :
vrai Kamé adulte, garde équipé, vrai menu et vrais timings, aux vitesses×1/×2.
Contrôler la prise à120Hz, les positions intermédiaires, le point de contact, les retours,
les coûts et effets canoniques. Les durées de clip ne sont pas une mesure de FPS.
Aucun de ces trois gestes n’est déclaré terminé par cette fiche seule.
