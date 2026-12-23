# Chapitre 5 : chantier vers 18/20

Départ : `main` 95ad6fc1, puis arrivée/Tribut/Assiatou sur `codex/kelenga-arrivee-tribut` (17280b70, 5bc0c248). Note de départ éditoriale provisoire : 12/20. La cible de 18 ne constitue pas un résultat acquis.

| Lot | Travail | Validation de sortie | État |
|---|---|---|---|
| 1 | Référence complète, deux ordres, moments clés et issues | Captures natives relues et parcours réussis | Deux audits complets et un audit d’arrivée lancés à distance ; résultats visuels en attente |
| 2 | Arrivée vivante, gestes, raccords et reprise des plans | Convoi et Assiatou lisibles en action | Dialogues, gestes et temporisation livrés ; revue visuelle en cours |
| 3 | Matières, lumière et personnages cohérents | Jour/soir/nuit et gros plans comparables | À faire après référence |
| 4 | Habitants et activités réagissant aux actes | Puits, atelier et retour au village changent visiblement | Activités réactives et réparation locale livrées ; revue visuelle à faire |
| 5 | Exploration orientée et trajets utiles | Deux ordres jouables, aucun tronçon vide injustifié | Deux ordres joués ; répliques contextuelles et raccord normal ajoutés ; rythme humain à éprouver |
| 6 | Conseil, responsabilités et conséquences | Chaque voie possède un coût compréhensible | Réécriture et réactions des camps livrées ; essais humains à faire |
| 7 | Vent préparé et immédiatement utile | Acquisition et première utilisation lisibles | Déblocage avant épreuve et rappels en exploration livrés ; effet visuel à relire |
| 8 | Combats différenciés et animations | Chaque rencontre majeure a une fonction distincte | Signatures de fronde et Vent volé livrées ; autres rencontres à revoir en action |
| 9 | Grenier et Massamba, sommet du chapitre | Montée dramatique et combat progressif validés | Phases et continuité de silhouette livrées ; Grenier et mise en scène à revoir |
| 10 | Retour au village et serment mérités | États du monde et dialogues respectent les issues | Activités et répliques selon les issues livrées ; conclusion à juger en mouvement |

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
