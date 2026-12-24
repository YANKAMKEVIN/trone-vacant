# Chapitre 5 : chantier vers 18/20

Départ : `main` 95ad6fc1, puis arrivée/Tribut/Assiatou sur `codex/kelenga-arrivee-tribut` (17280b70, 5bc0c248). Note de départ éditoriale provisoire : 12/20. La cible de 18 ne constitue pas un résultat acquis.

| Lot | Travail | Validation de sortie | État |
|---|---|---|---|
| 1 | Référence complète, deux ordres, moments clés et issues | Captures natives relues et parcours réussis | Deux ordres headless réussis ; arrivée et scènes ciblées capturées. Audits natifs complets limités par le délai : voir preuves ci-dessous |
| 2 | Arrivée vivante, gestes, raccords et reprise des plans | Convoi et Assiatou lisibles en action | Convoi, orientation, gestes et raccords livrés ; 41 captures relues, puis 12 portraits corrigés |
| 3 | Matières, lumière et personnages cohérents | Jour/soir/nuit et gros plans comparables | Cheveux, sacs, sol et gros plans corrigés ; Grenier et réveil nocturne relus sur des captures corrigées. Visages/costumes encore à travailler artistiquement |
| 4 | Habitants et activités réagissant aux actes | Puits, atelier et retour au village changent visiblement | Activités réactives et réparation locale testées ; retour visible. Comparatif natif du puits avant/après encore à produire |
| 5 | Exploration orientée et trajets utiles | Deux ordres jouables, aucun tronçon vide injustifié | Deux ordres joués, directions explicites, reliques cadrées et visibles ; rythme humain à éprouver |
| 6 | Conseil, responsabilités et conséquences | Chaque voie possède un coût compréhensible | Coûts, réécriture, regards et corps livrés ; conseil capturé. Essais humains des trois décisions à faire |
| 7 | Vent préparé et immédiatement utile | Acquisition et première utilisation lisibles | Vent utilisable avant l’épreuve et immédiatement en course ; 500 simulations et 24 captures natives relues. Première utilisation à juger en vidéo et avec un joueur |
| 8 | Combats différenciés et animations | Chaque rencontre majeure a une fonction distincte | Pierres de fronde, Vent volé et cycles différenciés livrés ; revue vidéo de toutes les rencontres encore nécessaire |
| 9 | Grenier et Massamba, sommet du chapitre | Montée dramatique et combat progressif validés | Réserves, garde, inserts, phases et silhouette livrés ; lumière et inserts relus. Parcours Massamba → décision → Issa → retour natif réussi, 42 captures relues ; réalisation des suites à renforcer |
| 10 | Retour au village et serment mérités | États du monde et dialogues respectent les issues | Issues reconnues, interlocuteur corrigé, Nafi présente même en réserve ; retour nocturne capturé, avec Nafi et réveil des machines vérifiés |

## Méthode de preuve

- Contrôles de données et traductions FR/EN, tests ciblés, bots de progression sans fenêtre et audio Dummy.
- Audit natif des deux parcours sous Xvfb distant : `CI`, `audit_qualite=true`, `audit_dimension=3d`, `audit_lot=savanes`. Captures des ouvertures à leur début et à leur milieu, en plus des dialogues/combats. Les captures n'ont pas valeur de mesure de performance.
- Mesures réelles prolongées S24/S21, jugement des sons et essais avec de nouveaux joueurs : restent des validations humaines, sans note anticipée.
- Même branche, commits séparés, sans fusion. Les propositions d'écriture restent [D] et les systèmes d'Allégeance déjà validés doivent rester testés.

## Passe village, figurants et réparations

Les gestes des acteurs et figurants sont réellement affectés à `WorkPose` ; les acteurs suspendent leur travail pendant une conversation et le reprennent ensuite. Les ouvertures respectent les mouvements réduits et absorbent les grands pas de temps sans allonger leur durée.

Les activités du village changent sur place : attente de la porteuse au puits privé de cristal, attente de la vendeuse et du réparateur, enfants qui cessent de jouer sous le Tribut puis reprennent à la libération. Les entrées conditionnelles restent évaluées lorsque les drapeaux changent. Le cristal rendu ne rallume que la pompe et son cristal, via l'énergie locale et un paramètre de shader par instance ; les autres machines restent affaiblies.

Vérification : 51 tests ciblés réussis, 2167 assertions (ouvertures, village, région, Allégeance, progression). Des orphelins/ressources retenues à la fermeture restent signalés par GUT ; pas d'erreur de script sur ce passage.

## Conseil, épreuve et retour : propositions [D]

- Le jugement de Kadi n'est plus qualifié de pardon dans les Chroniques : Nafi conteste la durée à vie, Bouba demande de pouvoir repartir et Kamé impose la possibilité d'un réexamen devant le village. La décision reste coûteuse pour Kadi et Bouba. Les réactions des camps sont désormais Anciens 0 / Jeunes +5 (auparavant -5 / +20), Koffi -10 / Nafi 0. Aucun des trois choix ne domine un autre auprès des deux camps. Avec la quête de Kadi et Massamba vaincu : 29,5 au lieu de 34,5 ; le serment reste possible. L'acte garde son identifiant pour les anciennes sauvegardes et le chapitre 12.
- Le Vent est débloqué et annoncé avant le combat de l'épreuve : il peut être utilisé immédiatement. Le retour reconnaît Issa absent et Koffi ne dit plus « Tu as gagné une province » si le serment a été refusé.
- Massamba nomme le détournement des cristaux des puits. Son cycle passe du commandement au Vent volé à 68 % de PV, puis accélère sous 30 %, sans priorité cachée sur le plus faible. Les seuils restent [D]. Simulation sans défense active sur 100 graines : 80 % avant / 84 % après, environ 58 tours globaux ; cet échantillon ne mesure ni le plaisir ni la difficulté humaine. Le Vent volé et les tirs de Nafi ont des signatures distinctes ; la fronde projette des pierres.
- Le raccord normal du chapitre 4 au chapitre 5 pose désormais `region.savanes` pour les nouveaux départs de chapitre. Les parties déjà engagées dans les anciens lieux ne sont pas migrées. Le moteur 2D continue d'utiliser ses lieux.
- Bouba et son chef sont présents au camp pendant l'aveu. Tiémoko est placé au sommet au moment de l'épreuve. Les corps narratifs impliqués dans un combat cèdent la place à leurs doubles, puis reviennent pour les répliques ; Massamba conserve sa silhouette de combat sur le toit.

Contrôles supplémentaires : 91 tests / 6008 assertions (récit, village, région, Allégeance, chapitre 12, signatures, phases), puis 22 tests ciblés sur les présences et les ouvertures. Les bots des deux ordres atteignent la fin, respectivement 1036 et 925 secondes simulées ; une première exécution a exposé des métadonnées d'import audio locales manquantes, corrigées par réimport avant la vérification finale.

## Nettoyage des transitions

L'ajout différé du cast vérifie désormais que son lieu existe encore ; sinon il se libère. Un test quitte le lieu avant cet ajout. Les 32 tests d'ouvertures, de village et de région passent alors sans orphelin ni ressource retenue à la fermeture, contrairement aux passages précédents. Cela corrige une fuite réelle lors des sorties rapides et simplifie la lecture des résultats.

Dernier passage élargi : **94 tests, 6017 assertions, zéro échec, zéro orphelin et aucune ressource retenue à la fermeture**. Contrôles de données, traductions, budgets, taille du code et personnages réussis. Les preuves natives sont produites sur GitHub Actions : référence complète `51415088008` (commit addc7eca), arrivée améliorée `51417549723` (commit 975ca08c). Les captures de la référence ne valident pas les changements ultérieurs.

## Raccords vérifiés après la première passe

La caméra d'arrivée d'Assiatou se trouvait derrière son orientation de repos (produit scalaire -5,52). La doyenne est maintenant tournée vers la place, à 115°, avec un test de cohérence entre sa direction et l'œil de la caméra. Le Vent de course était lu seulement à la création du lieu : il est désormais synchronisé pendant la partie, et devient disponible dès l'épreuve sans attendre un changement d'heure. La réplique de Tiémoko décrit l'accélération des frappes, conformément à l'imprégnation existante, plutôt qu'une portée d'arme supplémentaire.

Contrôle hors chapitre : 21 tests / 679 assertions sur les dialogues, leurs interlocuteurs, l'attente des événements et le palais du chapitre 14, réussis. Les UID réels des cartes de lumière ont été enregistrés dans le cache de test pour ce passage ; aucun avertissement n'a été masqué et les assertions restent identiques.

Mesure statique des chemins (distance 3D entre points de contrôle, donc borne indicative, pas chronométrage humain) : col 173 m, falaises 176 m, est 131 m, Grenier 52 m ; à 5,6 m/s, environ 31, 31, 23 et 9 s de course minimale. Ces distances ne justifient pas de réduire aveuglément la région ; leur intérêt et les retours restent à apprécier sur les captures et en jouant.

L'option « mouvements réduits » restaure désormais les machines immédiatement, sans attente d'un film supprimé ni vague lumineuse ; le dialogue reste joué. Les 26 tests ciblés d'ouvertures et de région passent après ces raccords.

## Première revue native

- Arrivée `51417549723` : **réussie**, 41 captures, commit 975ca08c. Les ouvertures, les sacs du convoi et les dialogues jusqu'à Koffi sont présents ; ce rendu précède le retournement d'Assiatou.
- Référence longue `51415088008` : **délai de 1500 secondes réelles dépassé**, et non un parcours natif complet validé. Le parcours par l’est a conservé 67 captures et atteint la rencontre de Nafi / les traces ; l'autre conserve aussi un jeu d'images. Les bots headless complets restent des preuves distinctes.
- Défauts observés : cheveux partiellement bleus sous le gélé d'Assiatou, sacs de mil trop blancs, détail du sol très présent pendant les dialogues. Corrections au rendu : conservation de la texture originale de tête pour sa tenue alternative, teinte mate chaude locale des charrettes (métal/cristaux conservés), contraste secondaire de l'herbe/terre réduit. Aucune image source régénérée.
- Le banc de capture gelait parfois le joueur dans sa dernière foulée : un court temps de stabilisation précède désormais le gel du monde, et les corps qui parlent gardent leur animation. La relecture de leurs postures doit porter sur cette version du banc ; les anciennes images ne prouvent pas à elles seules une mauvaise animation de dialogue.

La qualité des derniers matériaux doit encore être confirmée sur le rendu natif suivant. Les tests de matériaux et d'ouvertures passent : 21 tests, 350 assertions. Une capture ne valide ni la fluidité en action ni la performance sur téléphone.

## Découvertes des falaises

La revue du parcours ouest montrait des secrets racontés sur un plan de Kamé. L'inscription et la lance brisée demandent maintenant un insert explicite. La région possède une véritable relique procédurale originale (fût échardé, fer détaché, pierre), et non un personnage complet ou un poteau de bannière. Le générateur conserve ces objets. Les inserts utilisent la position réelle après pose sur le relief, pour ne pas viser sous le terrain. Texte lu/raconté et traduction anglaise suivent ce qui est montré.

Vérification : 9 tests / 33 assertions sur les inserts, dont la hauteur réelle avec parent déplacé et objet mis à l'échelle, ainsi que la présence de la relique à proximité de son déclencheur. Rendu natif des nouveaux inserts encore à vérifier.

## Présences au conseil et cadrages ciblés

Koffi et Kadi ne restent plus à leur poste ordinaire pendant le conseil ; Koffi rejoint également sa position dédiée pour la nuit et le serment. Le jugement de Kadi vise effectivement Bouba, plutôt que de décrire un regard dans le texte tout en filmant Kamé. Vérification des trois phases : 27 tests / 186 assertions avec les inserts, réussis.

Trois départs de revue (`chapitre5_conseil`, `chapitre5_retour`, `chapitre5_reliques`) construisent explicitement un état intermédiaire afin de filmer ces scènes sans refaire 25 minutes de trajet sur GPU logiciel. Ils ne remplacent pas les deux parcours headless depuis le début. Le lot CI `savanes_moments` est réservé à la 3D et conserve le son Dummy.

## Salle du Tribut

Les quatre petits groupes de paniers de 60 cm cèdent la place à des piles de réserves de 3,3 m, avec toile, liens, sceaux ocres et palettes. Deux maillages par pile, sans animation ou nœud par sac ; géométrie originale construite dans Godot. L'allée centrale reste dégagée. Les deux répliques d'arrivée et des glyphes montrent leur objet et décrivent ce qui est visible. La garde de l'escalier a désormais un corps narratif et cède sa place au combat.

Vérification : 28 tests / 204 assertions, tous réussis. Le bot ciblé traverse l'allée et valide l'arrivée. Des avertissements de ressources retenues à la fermeture restent à examiner (4 objets / 1 ressource sur ce passage GUT ; le succès fonctionnel n'est pas présenté comme un audit mémoire sans réserve). Le rendu natif du Grenier doit encore être relu.

## Lecture des deux pistes et difficulté de l'épreuve

Une réplique de route propre à la région signale explicitement les deux directions tant qu'aucune piste n'est résolue ; elle n'annonce pas un ordre libre dans les anciens lieux 2D. L'échantillon initial de 100 simulations donnait 64 % de victoires à l'épreuve des falaises, mais 500 graines donnent 71,4 % (cible 70–95 %), 48,9 tours globaux. Aucun ajustement de dégâts n'est déduit du petit échantillon initial. Ces simulations ne disent pas si l'apprentissage du Vent est réussi pour un joueur.

## Relecture de l'arrivée corrigée

Audit natif `51422084234`, commit **91b220fc** : réussi, **41 captures**, 691,87 secondes réelles, aucune erreur retenue par le banc. Assiatou fait face à Kamé et la tête ne prend plus les plages bleues de la tenue ; les mains de Kamé sont revenues au repos. Les sacs du convoi ont une teinte chaude, distincte du métal des roues. Le sol conserve encore beaucoup de détail : le travail de hiérarchie visuelle n'est pas achevé.

La revue montre un autre défaut : bouche/menton parfois masqués par le panneau en gros plan. Distance de ces plans passée de 0,95 à 1,20 m et visage remonté dans l'image (cadrage 0,12 → 0,35). Les plans rapprochés et larges restent identiques. Vérification des caméras, inserts et dialogues : **34 tests / 148 assertions**, réussis, avec contrôle du menton et de la bouche au-dessus de la bande basse. Le rendu suivant doit confirmer ce résultat dans les portraits réels.

Passage élargi avant ce dernier cadrage : **120 tests / 6342 assertions**, tous réussis ; puis 19 tests / 156 assertions pour la présence et la disparition de la garde de l'escalier. Contrôles de données, traductions, budgets, taille et personnages réussis. Les avertissements de fermeture sont suivis séparément du résultat fonctionnel.

## Relecture du retour : interlocuteurs et fidélité du banc

Le départ ciblé de retour a réussi (15 captures natives au commit 3c1d3a77), mais son état construit était de jour et déjà rallumé : ces images valident les présences, pas le réveil nocturne. Le départ est corrigé pour la nuit et sans le drapeau de réveil acquis ; les deux parcours complets passent toujours par le véritable voyage depuis le toit.

Autre défaut vu : Kamé répondait à Koffi en regardant Assiatou, car le choix d'interlocuteur relisait le premier personnage du dictionnaire qui lui avait parlé. La mémoire est maintenant mise à jour dans les deux sens à chaque échange ; une réponse suit le dernier interlocuteur, sauf cible explicite. Un test à trois corps vérifie le cas et la direction du regard.

## Relecture des reliques

Audit `51424123450`, reliques au commit 3c1d3a77 : réussi, 4 images, 97,19 s réelles. La stèle et la lance existent au bon endroit, mais le premier insert laissait le fer détaché sous le panneau. Le cadrage d'insert est corrigé : recul proportionnel 2,6 au lieu de 1,7 et centre remonté dans l'image. Le contrôle porte désormais sur le pied et le sommet d'objets de 0,3 à 4,2 m, pas seulement sur la direction de la caméra. Nouvelle capture requise pour confirmer le fer visible.

## Relecture du Grenier

Audit `51424123450`, commit 3c1d3a77 : réussi, 3 captures, 105,31 s réelles. Les piles sont présentes, l'allée se traverse et la garde existe, mais le remplissage de l'intérieur est trop sombre : les réserves et les personnages se perdent en dehors des torches. L'ambiance de cette salle est rééquilibrée vers un remplissage brun chaud plus clair (sans ajouter de lumière dynamique). Une nouvelle revue doit vérifier la lisibilité et le maintien des zones d'ombre.

Portraits `51425269411`, commit d3d71610 : réussi, 12 captures, 123,6 s réelles. La bouche et le menton de Kamé et d'Assiatou sont visibles au-dessus du panneau, y compris sur les répliques tristes où la tête s'incline. Le conseil de la même passe compte 20 captures réussies ; la relecture confirme les corps et les trois choix, et le défaut de gros plan sur Kadi appartient à la version précédant ce recadrage.

Le représentant des Jeunes utilise désormais le modèle `jeune_kelenga` : la revue montrait une vendeuse portant encore son bassin sur la tête pendant le conseil. Cela retire un accessoire de travail déplacé et distingue mieux le personnage des porteuses qui passent derrière. Le rendu de ce remplacement précis reste à comparer au prochain conseil natif.

Dernier passage de validation commun : **150 tests / 6463 assertions**, tous réussis, avec caméras, interlocuteurs, matériaux, région, récit, Allégeance, chapitre 12 et objets. Ce passage ne signale plus de ressource retenue à la fermeture ; des passages précédents en signalaient. Un lancement verbeux isolé des 19 tests de région était également sans avertissement final : le diagnostic de fermeture n'est pas présenté comme une mesure de mémoire en jeu.

## Nafi visible même si elle reste en réserve

La revue du conseil a exposé un manque réel : la réplique de Nafi était filmée sur Kadi lorsque Nafi n'était pas parmi les quatre actifs. La distribution la place maintenant explicitement au conseil, pendant la nuit et au serment. Les suiveurs cèdent déjà la place à un corps narratif visible, donc cela ne demande pas de forcer Nafi dans l'équipe et n'ajoute pas un double. Un test utilise l'équipe de départ sans Nafi active et vérifie sa présence dans le cercle aux trois phases.

## Limite de cette livraison

Les dix lots ont reçu une première passe concrète, mais leurs critères artistiques et humains ne sont pas déclarés tous atteints. Les prochaines validations sont : vidéo native du Vent et de Massamba sur un combat entier, comparatif du puits avant/après, rythme des deux ordres avec un nouveau joueur, qualité des visages/coiffes/costumes, écoute de la musique et mesures prolongées S21/S24. Aucun test de cette session n'a ouvert de fenêtre locale ni produit de son. La cadence fixe 30 des captures n'est jamais présentée comme 30 FPS mesurés.

La cible **18/20 reste une exigence de qualité, pas une note attribuée après passage des tests**. Le rêve final est encore raconté plutôt que mis en scène dans un lac de brume ; les embrassades et une véritable réception physique après le combat restent du travail d'animation, pas des gestes prétendument ajoutés par ces réglages.

Validation après la présence de Nafi : **151 tests / 6471 assertions**, zéro échec et aucune ressource retenue à la fermeture de ce passage (rapport local `build/kelenga-delivery-junit.xml`). Les deux bots complets réussissent en 1026,94 et 900,10 secondes simulées ; le banc relit leurs sauvegardes. Contrôles finaux : 1927 fichiers de données, 4819 textes anglais, 1510 fichiers de code dans la limite de taille.

L'insert corrigé des reliques est confirmé par l'audit **51426284762**, commit 011ad241 : 4 captures, 123,04 s réelles, succès. Le fer posé à côté du fût est désormais visible au-dessus du panneau et la stèle entre entièrement dans le cadre.

## Défaut d'insert intérieur détecté en revue

L'audit du Grenier rééclairé `51426720348` était fonctionnellement vert, mais visuellement refusé : le nouvel insert reculait derrière un mur. Les inserts ne passaient pas par le contrôle d'obstacles des visages. Ils essaient maintenant plusieurs angles autour de l'objet, excluent seulement sa propre collision, puis renoncent au plan d'objet si aucune vue n'est libre. Un test utilise la vraie salle, ses murs et sa pile pour vérifier une caméra intérieure et une ligne de vue libre.

Le banc s'est également révélé trop indulgent : il prenait la lumière du panneau de texte pour celle du décor. Son échantillonnage exclut maintenant titre et panneau ; un dialogue dont le monde reste noir est conservé comme preuve et marqué `CADRAGE_NOIR`, ce qui fait échouer l'audit. Le remplissage ambiant seul étant insuffisant, deux lumières douces de rebond, sans ombre, flamme ou reflet spéculaire, sont ajoutées à la salle. Elles devront être profilées sur appareil avec le reste du lieu.

Le réveil nocturne est confirmé : audit `51425597981`, commit abfe3d3f, 15 captures, 271,53 s réelles. Le retour avec la présence de Nafi en réserve passe également : audit `51427311641`, commit 30b99a3e, 15 captures, 268,63 s réelles. Nafi est dans le cercle, la réponse de Kamé suit Koffi et le village rallumé conserve ses différences de chaleur entre feux et cristaux. Quelques habitants de fond peuvent encore parasiter les plans serrés ; cela reste un point de direction de scène à reprendre.

Le dernier contrôle élargi après correction des obstacles et du banc passe : **154 tests / 6483 assertions**, sans échec ni avertissement final de ressource retenue. La relecture du conseil au commit 30b99a3e confirme Nafi à l'image, le représentant des Jeunes sans bassin sur la tête et les visages de Kadi/Bouba visibles au-dessus du panneau. L'orientation de Nafi pendant la nuit était tournée vers l'ancien point d'arrivée : elle est corrigée vers l'emplacement régional réel de Kamé ; 21 tests / 172 assertions passent, dont les orientations aux trois phases.

Conseil avec les nouveaux corps et cadrages : audit `51427311641`, commit 30b99a3e, **20 captures**, 174,54 s réelles, succès. Les visages de Kadi et de Bouba restent visibles, le modèle des Jeunes n'a plus de bassin de travail et Nafi parle à l'image. Le retour nocturne de la même révision a également été relu. Les captures ne donnent pas une mesure de fluidité humaine.

Le rendu suivant (`51428746595`, commit 6e0ac101) confirme une caméra dans la salle et une allée plus lisible, mais a révélé le vrai défaut de la toile : ses anneaux utilisaient le sens inverse de celui attendu par la triangulation réutilisée. Les faces visibles prenaient donc l'éclairage de leur dos. Le paramétrage du tour est corrigé ; un test vérifie les faces non dégénérées et leurs normales. Ce défaut de géométrie est distinct du manque de remplissage et n'est pas présenté comme réglé par une simple hausse des lumières. La réplique du Grenier ne prétend plus montrer sur les charrettes les sceaux ajoutés aux réserves.

Le Grenier corrigé est confirmé par l'audit **51430211129**, commit 500d5625 : 3 captures, 151,01 s réelles, succès, sans cadrage noir. Les surfaces de toile prennent maintenant la lumière du bon côté ; la caméra reste dans la salle. L'intérieur garde une ambiance sombre et des zones d'ombre, qui restent à juger artistiquement sur appareil.

Dernier passage commun : **156 tests / 6490 assertions**, zéro échec et aucune ressource retenue à la fermeture de ce passage (`build/kelenga-campaign-delivery-junit.xml`). Le test des faces de toile passe aussi dans ses 15 tests ciblés / 69 assertions.

Deux départs supplémentaires de revue isolent l'épreuve du Vent et Massamba avec Nafi active (même niveau 20 que les bots de progression). Ils passent en headless en 99,67 et 96,76 secondes simulées, sauvegarde relue. Ils ne mesurent pas la difficulté d'un joueur de niveau 17–20. Au sommet, Issa dispose désormais d'un corps près de l'escalier après le combat s'il a été sauvé ; 22 tests régionaux / 174 assertions valident notamment sa présence différée. Les captures natives de ces combats sont en cours (`51431061623`, commit f0799758).

Raccord de parenté corrigé dans la réplique de refus : Issa est le **petit-fils** d'Assiatou, comme le précisent la promesse et la scène de sa cellule. La première passe du retour l'appelait à tort son fils ; le français, l'anglais et le contrôle de cette branche sont corrigés. Le fils de Kadi reste bien son fils : les deux situations ne sont pas confondues.

Le contrôle de parenté et des suites du chapitre 12 passe : 19 tests / 604 assertions. Sur cette exécution très courte, une alerte de fermeture revient. La trace verbeuse identifie précisément `ui_valider.ogg` et ses objets de lecture Ogg, encore référencés lors de l'arrêt ; elle ne désigne plus les personnages différés. Les passages élargis ne l'affichent pas systématiquement. Ce point de nettoyage audio à la sortie reste distinct d'un profil mémoire en jeu, qui n'a pas été réalisé. Le pilote audio était Dummy dans tous ces passages.

Les deux combats ciblés ont terminé leur premier audit natif : `51431061623`, commit f0799758. Massamba : **42 captures**, 418,13 s réelles ; épreuve du Vent : **24 captures**, 536,43 s réelles ; progression réussie dans les deux cas. La revue a montré des corps détournés de Kamé avant les répliques. Massamba, Tiémoko au foyer/aux falaises, Koffi à l'arrivée, l'Ancien du conseil et le chef du camp sont réalignés sur leurs interlocuteurs écrits. Les tests croisent maintenant leurs orientations avec les points d'interaction et les partenaires du récit, plutôt que de vérifier seulement leur présence.

Contrôle de fréquence (100 graines, simulation, sans modifier les données) : le Vent volé est utilisé dans 98 combats sans défense active, et dans 84 avec le profil de défense expert. Les captures du bot très efficace ne garantissent pas qu'une attaque de chaque phase apparaisse dans l'échantillonnage. Les cycles 3 puis 2 sont conservés ; aucune invulnérabilité ni attaque supplémentaire ne force le spectacle.

La revue de l’après-combat expose deux raccords supplémentaires : Issa n’était réaffiché qu’après la fin de la scène, car la distribution lisait le drapeau de victoire trop tôt ; et un plan conservé sur Tiémoko pouvait laisser active la caméra d’exploration après la bataille. La distribution est désormais restaurée après pose du drapeau, avant reprise du récit, avec maintien du retour en cas de défaite. Un plan conservé ne renonce au recadrage que si sa caméra est réellement active. Le test d’Issa traverse maintenant la vraie sortie de combat et vérifie le locuteur filmé, au lieu de rafraîchir manuellement les corps. Les 36 tests région/rencontres passent (237 assertions) ; GUT signale des distributions différées momentanément orphelines dans les tests qui détruisent immédiatement un lieu, sans alerte finale de ressource retenue sur cette exécution.

Validation après ces deux raccords : **159 tests / 6501 assertions**, zéro échec, aucune alerte finale de ressource retenue sur le passage élargi (`/private/tmp/kelenga-final-regression-tests.log`). Les 13 tests de mise en scène (50 assertions) comprennent la reprise d’un plan conservé après changement de caméra. Les 1931 fichiers de données et les 1510 fichiers de code sont valides ; les neuf tests Python du banc passent. Le départ Massamba réussit de nouveau avec sauvegarde relue sur f8744223. Un premier essai dans le bac à sable refusait l’écriture du profil de test ; la relance avec accès au profil isolé réussit sans modifier le jeu.

L’audit natif intermédiaire 51434887009 (b1c9c8ad) a été annulé automatiquement par la règle de concurrence du workflow lors du lancement de sa révision corrigée : il n’est pas compté comme une validation. La passe de référence finale des deux combats est 51435781360, au commit f8744223.

Les deux ordres complets repassent sur f8744223 après les raccords de sortie de combat : est **1066,26 secondes simulées / 45,13 secondes réelles**, Vent d’abord **931,36 secondes simulées / 40,44 secondes réelles**, sauvegardes relues et aucun problème de progression. Ces durées de bot ne mesurent pas la durée ni le plaisir d’une partie humaine.

Épreuve du Vent, audit final **51435781360**, commit f8744223 : **24 captures, 301,60 secondes réelles, succès**. Les six planches ont été relues : Tiémoko est orienté vers Kamé avant l’épreuve et sa réplique finale reprend sa caméra après le combat, au lieu de rester sur l’exploration. L’objectif indique ensuite la piste est. La voix du soldat reste hors champ avant la bataille ; ce rendu échantillonné ne prouve pas l’excellence de chaque animation ou effet en mouvement.

Massamba, audit final **51435781360**, commit f8744223 : **42 captures, 505,66 secondes réelles, succès**. Les onze planches ont été relues : le percepteur fait face à Kamé pendant le défi, les renforts apparaissent, le choix reste lisible et **Issa parle dans son propre plan** après le combat. Le retour montre ensuite le réveil nocturne, la réunion avec Assiatou, les échanges avec Koffi et Nafi, puis l’objectif de fin. Les images du bot ne garantissent pas qu’un effet de chaque phase apparaisse ; aucune attaque artificiellement imposée pour le banc. L’horizon du toit, les figurants derrière certains portraits et la pose debout de Massamba après sa défaite restent des limites artistiques visibles.

## État de livraison de la première passe

Les dix lots ont reçu des changements concrets sur cette branche, poussés sans fusion. Les deux parcours complets passent en headless et les deux combats ciblés ont leurs captures natives finales relues. Les longues références natives initiales ont dépassé leur délai : les scènes ciblées ne sont pas présentées comme leur remplacement intégral. Les preuves locales sélectionnées sont dans `build/revue-chapitre5/` (ignoré par Git) ; l’audit final distant est [51435781360](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51435781360).

La cible 18/20 n’est **pas encore validée**. Restent notamment les animations dédiées aux suites de combat et retrouvailles, le rêve réellement mis en scène, les visages/coiffes/costumes et l’horizon du toit, les vidéos de toutes les signatures d’attaque, le comparatif du puits, l’écoute audio, les essais de rythme avec de nouveaux joueurs et le profilage prolongé S21/S24. Le nettoyage intermittent de la lecture Ogg à l’arrêt reste suivi séparément. Les fichiers temporaires d’import, le coupe-import des lightmaps et la configuration de profil de test sont retirés après les contrôles ; aucune fenêtre locale ni sortie audio n’a été utilisée.

## Deuxième passe : défaite et retrouvailles jouées

Sur la même branche, 1cb4664b ajoute une plaine de savane sous le toit (origine régionale du Grenier, altitude 28 m, sans deuxième repère du Grenier), baisse l’exposition nocturne de 1,70 à 1,45 et éloigne les figurants de l’axe des retrouvailles. La transition du shader sous l’horizon utilise désormais des bornes croissantes de `smoothstep` ; l’ancien appel inversé avait un résultat non défini selon le GPU. Les effets visuels restent à vérifier dans les captures finales de cette passe.

6dd6b357 joue deux séquences directement sur les personnages du lieu : Massamba se tasse après la victoire, reprend son souffle et conserve cette posture pendant le choix ; Issa rejoint sa grand-mère, elle fléchit les jambes et se baisse vers lui, tient un silence, se relève puis s’adresse à Kamé. Il s’agit d’une interprétation procédurale originale sur les squelettes existants, pas d’un nouveau clip Blender ni d’une embrassade avec contacts des mains garantis. Le tableau final reste identique si la séquence est passée ou si les mouvements réduits sont activés. Aucun coût de décision, drapeau de progression ou format de sauvegarde n’est changé. Le moteur 2D passe directement à ses répliques habituelles.

Le bassin compense la remontée des pieds lors de la flexion ; la caméra de dialogue retrouve le visage abaissé de la pose finale et n’impose plus le clip de bavardage sur la posture blessée. Les prises durent 4,2 s et 7,4 s, avec reprise normale du récit. Un remplissage doux ne touche que les personnages pendant ces prises, sans ombre ; son coût sur téléphone reste à mesurer. Les poses sont retirées avec la scène.

Contrôle initial : 5 tests de la nouvelle interprétation (21 assertions après renforcement du contrôle réel du bassin), puis 23 tests de corps/dialogues/climax (93 assertions). Passage élargi : **109 tests / 1376 assertions**, tous réussis (log local `/private/tmp/kelenga-emotion-regression-tests.log`). Le banc conserve des avertissements d’orphelins différés dans certains tests qui détruisent immédiatement leur lieu ; aucun avertissement final de ressource retenue sur le passage élargi. Données : 1932 fichiers valides ; code : 1513 fichiers sous 400 lignes ; banc Python : neuf tests réussis. L’audit natif de cette passe est `51451139349`, au commit 6dd6b357 ; la revue des gestes y est encore en cours.

Première revue native de l’interprétation : **51451139349**, source 6dd6b357, **52 captures / 396,47 s réelles**, progression réussie. La revue des nouveaux plans refuse cependant les mains de Massamba derrière son dos, qui évoquent une posture de cérémonie, et les travailleurs passant derrière les portraits. Le paysage est présent sous le toit ; le décor nocturne garde des silhouettes sombres. Une réussite du bot n’est pas assimilée à une validation artistique.

Corrections : 2fa69571 remonte le point visé du plan serré blessé et ajoute un départ construit `chapitre5_epilogue`, reprenant la scène réelle après la victoire. 578c1e0c ramène les mains du percepteur devant le buste et la jambe d’appui ; Issa s’arrête à 0,75 m de sa grand-mère, au lieu de 0,95 m, et les bras d’Assiatou s’ouvrent davantage. 0c497654 réserve la cérémonie à sa distribution : les travailleurs ambiants cèdent la place pendant `ch5.etape=serment`, les figurants du côté de Koffi passent au sud des caméras, puis la vie ordinaire reprend à la fin. Les choix et leurs coûts restent identiques.

Après ces corrections : **50 tests / 1988 assertions**, zéro échec, couvrant village, ouvertures, région et interprétation ; le sous-ensemble des poses/mains/cadrages compte sept tests / 50 assertions avant le huitième contrôle de la foule. Le cadrage mesure les visages après déformation du squelette ; les mains sont vérifiées devant le corps et à deux hauteurs distinctes. Les deux ordres complets passent toujours sur la passe de jeu initiale (1066,26 et 931,36 s simulées), sauvegardes relues. Le départ d’épilogue est une revue d’un état construit et ne remplace ni ces parcours ni une victoire réelle. L’audit final ciblé est **51453257324**, source 0c497654 ; la passe intermédiaire 51452325229 est remplacée, sans être comptée comme preuve des mains corrigées.

Audit ciblé 51453257324, source 0c497654 : **34 captures / 171,57 s réelles**, progression réussie. La revue des nouveaux plans confirme les mains ramenées devant le buste, l’accueil à plus courte distance et la disparition des travailleurs derrière les portraits. Elle révèle aussi une limite du départ construit : l’ouverture de Massamba replaçait encore ses gardes alors que la victoire était acquise. 39a67d86 conditionne cette ouverture à l’absence de victoire ; elle reste jouée lors du vrai défi et est supprimée lors d’une reprise après combat. Cette correction concerne aussi une éventuelle reprise de sauvegarde à cet endroit.

Dernier passage des tests ciblés après ce raccord : **51 tests / 1990 assertions**, zéro échec. Aucun clip de Blender n’a été remplacé. Les gestes sont joués au squelette et les contacts fins des mains, l’expressivité des visages et la fluidité sur une vidéo complète restent à affiner ; des images de début/milieu de plan ne prouvent pas ces qualités à elles seules.

**Revue finale de cette passe : [51454741702](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51454741702), source 39a67d86, 30 captures / 188,76 s réelles, succès.** Les huit planches ont été relues : pas d’arrivée ni de gardes recréés après victoire ; le percepteur garde sa posture et ses mains devant lui ; Issa rejoint Assiatou, elle se baisse vers lui et revient à ses répliques ; les travailleurs ne traversent plus les portraits de Koffi. La reprise du récit, le choix et la fin du chapitre réussissent. Ce départ demeure un état construit après combat : la victoire complète est contrôlée séparément (audit 51451139349 et bot headless final au commit 0c497654, sauvegarde relue).

Les images sélectionnées et le relevé des preuves sont dans `build/revue-chapitre5/` : `massamba-defaite-corrigee.png`, `accueil-issa-assiatou.png`, `koffi-portrait-degage.png`, `preuves.json` et `tests-interpretation-51.log`. Le dossier est ignoré par Git. Les limites d’animation fine et de validation en mouvement sont maintenues ; cette livraison ne revendique pas encore 18/20. Les fichiers temporaires de test sont retirés, les commits sont poussés sur la même branche et aucune fusion n’est effectuée.

## Passe vers le seuil de 16 : revue en mouvement et contacts réels

La note de 13/20 de la passe précédente reste le point de comparaison ; un succès technique ne constitue pas un gain de note. Cette passe renforce l'interprétation, la hiérarchie visuelle et le rêve final déjà écrit, sans changer les choix, leurs coûts ni les sauvegardes. Le seuil demandé concerne le chapitre 5 en 3D, pas une certification du jeu entier.

- 13f7973b : contacts analytiques sur les véritables épaules d'Issa, sans étirement des bras ; regard suivant le visage abaissé et cadence de marche liée au déplacement. Les noms de lieu et sous-titres de marche cèdent la place au jeu des acteurs. 7eb866e0 assouplit les bustes, avec vérification des coudes non verrouillés et maintien des contacts/appuis.
- 21c42959 : réponses des étoffes et des peaux réglées par personnage, sans modifier la charte globale. 2f881e10 filtre les détails photographiques du sol sans lecture supplémentaire. 32412cc4 patine le dallage du toit ; les cristaux, voiles et métaux conservent leur réglage.
- 260da0e6 et corrections suivantes : le rêve canonique du lac devient une prise de 12,6 s dans un monde isolé, avec vraie silhouette adulte, marche, reflet animé, retournement, moitié de clé et dernier regard. Aucune révélation du nom ni nouvel événement d'intrigue. La 2D et les mouvements réduits conservent le paragraphe ; l'historique le conserve aussi après le film. Aucun son ajouté.
- Les premières images ont été refusées : pendentif trop grand/devant le visage, puis caché dans le vêtement ; eau trop brillante, horizon et colonnes trop géométriques. Les corrections sont distinctes et ne sont pas déclarées validées sur la seule foi d'un test de cadrage.

### Preuves de cette passe

Film natif du parcours Massamba → victoire → choix → Issa → retour : [51466361183](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51466361183), source a37c903f, **137,83 s / 3308 images / 24 images/s encodées, sans piste audio**. Le rendu logiciel prend 21 min 48 : ce n'est pas une mesure de fluidité sur une machine de joueur. Ce film précède les contacts et les matériaux corrigés. Lecture d'ensemble à 0,1 image/s et fenêtres plus serrées sur les gestes ; cela ne vaut pas une revue exhaustive de chaque image.

Contacts et regards : [51468208096](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51468208096), source 13f7973b. Sol filtré : [51470170679](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51470170679), source 2f881e10. La comparaison native conserve la texture du terrain tout en réduisant ses détails fins. Le premier film des trois prises, [51469793872](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51469793872), source d5256cef, expose les défauts du premier rêve ; il n'est pas présenté comme son rendu final. La révision [51470901916](https://github.com/YANKAMKEVIN/trone-vacant/actions/runs/51470901916), source d5ae20f7, expose le pendentif trop bas ; elle reste une preuve intermédiaire refusée.

Contrôle élargi après les corrections de récit : **70 tests / 17433 assertions, zéro échec** (`/private/tmp/kelenga-16-final-regression.log`). Après le dernier déplacement du pendentif : trois tests / 15 assertions, réussis. Les deux ordres complets du chapitre réussissent de nouveau (1026,94 et 900,10 s simulées), sauvegardes relues ; parcours de retour également réussi. Ces bots restent headless et passent le rêve sous sa forme textuelle. Certains arrêts des bots signalent des ressources encore retenues ; une carte de lumière locale utilise son chemin faute d'UID enregistré dans cette exécution. Ce ne sont ni des erreurs de progression ni un bilan mémoire sans réserve.

Contrôles des données : 1934 fichiers valides ; code : 1521 fichiers ≤ 400 lignes ; traductions : 4820 textes anglais ; banc Python d'audit : neuf tests réussis. Tous les contrôles locaux sont sans fenêtre et avec audio Dummy ; les rendus sont distants sous Xvfb et les MP4 n'ont pas de piste audio. Pas de validation sur téléphone.

Revue finale en cours : postures/toit 51471253719 (7eb866e0), décor du lac 51471528081 (f5501223), film complet des prises 51471838301 (9c9d9d13). Aucun seuil de note n'est déclaré acquis avant cette relecture.

Suite de la revue : 3e3f2e5c réduit localement la lueur et les reflets de la cage sur le toit ; 16cba6db suspend le traitement du village pendant le rêve afin que ses correcteurs de matériaux n'imposent pas leur brouillard au monde privé, puis le restaure à la sortie, même après passage. 19754f47 place les rides de l'eau sur la même trajectoire accélérée/freinée que le corps et réduit leurs éclats réguliers. 6b7f4ac2 remplace la découpe plate par une moitié de clé en volume : anneau fendu arrondi, tige dentée, tranche et rainure. Le film natif 51473499506 a été relu sur l'insert et le dernier regard : l'objet est visible à sa place et possède une silhouette de clé, sans révélation de nom ni audio ajouté.

bacbc8ba fait répondre Issa au geste : à 0,45 m de sa grand-mère, il pose les mains sur ses avant-bras puis les retire avant la fin du redressement. Les positions des membres après modification sont exportées : les partenaires ne visent plus le squelette provisoirement remis au repos par Godot entre les passes. Le contrôle des coudes utilise également les points réellement déformés, au lieu de mesurer la pose de base. Les contacts gardent la longueur anatomique des bras. Onze tests ciblés / 70 assertions réussissent ; passage élargi final : **70 tests / 17438 assertions, zéro échec** (`/private/tmp/kelenga-16-reciprocal-regression.log`).

Audit natif des derniers gestes : **51474125228**, source bacbc8ba, succès ; tableaux du contact réciproque, du retour en position debout et de l'insert de clé relus. La caméra montre le geste, les corps restent distincts et les mains ont des appuis. Le film réunissant ces corrections est 51474969504, même source ; sa relecture en mouvement reste le dernier contrôle de cette passe. Contrôle de taille après ajout de la clé : **1522 fichiers**, tous ≤ 400 lignes.

### Palier de travail atteint : estimation critique provisoire de 16/20

Le film **51474969504**, source **bacbc8ba**, est réussi et relu : 24,58 s, 590 images à 24 images/s encodées, sans piste audio. Lecture des transitions de défaite, de l'approche d'Issa, du contact réciproque, du retrait des mains/redressement (fenêtre plus serrée de 10 à 10,75 s), puis du lac, de l'insert de clé et du dernier regard. Aucune prétention de revue exhaustive de chaque image ni de profilage matériel. Les effets et le combat de la référence complète restent ceux du film 51466361183, antérieur aux dernières matières.

L'estimation passe à **16/20 pour le chapitre 5 en 3D**, à titre éditorial provisoire : les actions structurantes ne reposent plus seulement sur des didascalies, les contacts se répondent, les matériaux et les cadrages donnent une lecture plus cohérente, et le rêve apporte un paiement visuel au serment. Ce n'est pas une note du jeu entier et elle ne se calcule pas avec les assertions. Les visages, les doigts, certains gestes procéduraux, le raffinement du décor et le rythme éprouvé par un joueur restent des limites vers 18. Aucun essai humain ni validation sur téléphone n'est inventé.

Preuves conservées localement dans `build/revue-chapitre5/seuil16/` : film muet, contact réciproque, clé, dernier regard, journal des 70 tests et `preuves.json`. Le dossier est ignoré par Git. Programme suivant : [parcours-3d-vers-18.md](parcours-3d-vers-18.md), selon la nouvelle commande de Kevin (chapitre 5 vers 18 en autonomie, puis prologue et chapitre 1).

**Rectification du rêve après contrôle de la bible** : le dernier regard frontal de bacbc8ba est obsolète, car les jumeaux ne doivent pas reconnaître le visage de l'autre dans le rêve (`docs/design/vision.md`). Le film natif 51479909313 (738f43d1), réussi et relu, conserve la clé mais termine de dos. Il remplace cette partie de la preuve du palier 16 ; copie locale et manifeste actualisés, ancien film conservé comme historique. L'absence de nom seule ne suffisait pas à respecter ce secret. Suite des corrections et limites dans le programme lié ci-dessus.
