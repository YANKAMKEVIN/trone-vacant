# Mbanda — soin du bras et linge de Bintou

La scène `ch6_03_soins` conserve ses textes, choix, effets et destination. Deux événements `jeu_scene` jouent le soin puis la remise du linge dans `lacs_region` seulement. Les autres lieux et la 2D conservent leurs descriptions. Le nouvel attribut opt-in `plans_lieux` précise un cadrage par identifiant de lieu ; `DialogueStaging` le fusionne dans une copie de la réplique, sans modifier le texte canonique ni le catalogue partagé.

## Chaîne jouée

- `mbanda_patient_brule` : patient anonyme, corps existant `pecheur`, `[11.5, 9.3]`, natte et appui sous l'avant-bras ; ce rôle n'est pas recruté.
- `mbanda_soin_bras` : approche depuis la vraie position, contournement du corps, arrêt, agenouillement, deux paumes sur l'avant-bras, lueur douce après contact, retrait puis relevé. Bintou se rapproche par le côté opposé, Ndèye regarde le patient. Les longueurs des bras restent celles des modèles.
- `mbanda_linge_tendu` : Sika contourne la natte avant de recevoir le linge tenu par Bintou. L'objet existe déjà pendant le soin ; la réception précède son changement de propriétaire. Le même objet continue dans la main gauche de Sika, sans duplication. Le regard rejoint Bintou au dialogue. Ndèye et Bintou cèdent ensuite leur pose au système de dialogue : le soin ne verrouille pas leurs regards pendant l’alerte sur Sadio. Le patient garde son propre tableau couché.
- `mbanda_patient_repos` : le patient reste couché dans le lieu après la scène et au rechargement. Le tableau n'ajoute aucun effet de quête.

Les tableaux s'appuient sur les drapeaux existants `recit.ch6_02_patrouille` / `recit.ch6_03_soins`. Les reprises contextuelles et par phase rétablissent le patient, le soin ou la remise du linge sans rejouer leurs durées. Si le geste n'a pas été vu (passage rapide, mouvements réduits, 2D, lieu historique), les didascalies restent disponibles. Lorsqu'il est vu, l'historique conserve le texte complet et le panneau évite de décrire à nouveau l'action achevée.

## Ressources et limites de fabrication

`linge_mbanda.tscn` est une étoffe simple, sans insigne, avec ses repères `Prise` / `PriseReception`. `brulure_mbanda.tscn` est une pigmentation sobre, sans sang ; ses deux variantes suivent les surfaces légères et détaillées de l’avant-bras dans cette pose. Les couleurs de sommets sont explicitement en sRGB et le pigment mat évite un reflet de tissu. La régression contrôle les deux niveaux graphiques, la distance **et le côté** de la peau : une faible distance non signée pouvait encore admettre une marque enfouie.

Générateur : `tools/assets/mbanda_soins.gd`, échantillons de 286 / 1 012 triangles et empreintes des modèles dans `tools/assets/fixtures/mbanda_forearm_surface*`. Les options locales `detail_graphique` et `conserver_origine` sélectionnent la variante et gardent son origine physique ; elles ne changent pas les autres accessoires. La régénération conserve le fichier existant lorsque seuls des identifiants de nœud générés diffèrent. Regénérer l'échantillon après changement de modèle, hauteur ou pose ; ne pas déplacer la marque à l'œil pour masquer une dérive. Exécuter tout outil Godot avec un profil QA isolé avant démarrage, en headless / audio Dummy ; les entrées Godot ordinaires initialisent aussi les autoloads de sauvegarde.

Bintou conserve sa palette et sa tenue ; un réglage de matière local réduit le reflet métallique qui détournait l'attention des mains et du patient. Aucun autre personnage ne reçoit ce réglage.

## Validation

`test_mbanda_care.gd` vérifie récit montré / passé, mouvements réduits, 2D, anciennes reprises, sauvegarde / reprise du linge, patient persistant et cadrage du dispensaire historique. `test_mbanda_contact.gd` vérifie les paumes sur la vraie peau, le retrait avant le relevé, la réception avant transfert, un seul linge, la marque au-dessus de la peau et l'approche depuis l'autre côté du patient. Le banc de budget C6 est corrigé séparément pour attendre les attaches différées.

La suite élargie avant livraison passe **27 tests / 2 519 assertions**, six scripts, sans erreur moteur ni orphelin. Les deux captures sur `60c24efe` comptent 683 images chacune, source vérifiée avant/après ; C6 2D complet : 57 sauvegardes relues, journal propre. Le C6 natif continu a confirmé la progression et les conséquences (seul le temps joué change), mais révélé un regard bloqué et un défaut de relais dialogue–combat. La correction des témoins est couverte par 12 tests / 252 assertions ciblés, dont le vrai achèvement de la scène et la pose publiée du patient. Le relais de caméra est traité séparément. Les essais de cadrage, marque peu lisible et manifeste périmé restent des essais refusés, pas des validations vertes. Les doigts et les expressions restent limités par les ressources actuelles ; aucun 18/20 n'est déduit des tests.

Après la correction des témoins, du relais de caméra et des variantes de peau : **34 tests / 441 assertions** passent ensemble, cinq scripts. Un avertissement est intentionnel dans le test existant d’insert absent ; aucune erreur de script ni fuite de fermeture dans cette relance. Les captures sur la source finale restent à relire avant clôture du lot.

Livraison visuelle sur `e0e0df08` : **42 tests / 474 assertions**, deux natifs canoniques complets de 2 259 images en 1170/960, puis vraie rencontre construite pour vérifier les deux retours différés de caméra. [Film, critique, sources et journaux](../qa/captures/campagne-2026-12-24/reprise18-mbanda/REVUE.md). Le [témoin continu 60c](../qa/captures/campagne-2026-12-24/reprise18-continuite-60c-c6/REVUE.md) conserve les conséquences hors temps +11,461667 s, mais son cadrage de combat est refusé ; les validations ont des sources et portées distinctes.
