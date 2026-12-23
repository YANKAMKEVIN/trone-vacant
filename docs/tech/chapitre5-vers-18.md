# Chapitre 5 : chantier vers 18/20

Départ : `main` 95ad6fc1, puis arrivée/Tribut/Assiatou sur `codex/kelenga-arrivee-tribut` (17280b70, 5bc0c248). Note de départ éditoriale provisoire : 12/20. La cible de 18 ne constitue pas un résultat acquis.

| Lot | Travail | Validation de sortie | État |
|---|---|---|---|
| 1 | Référence complète, deux ordres, moments clés et issues | Captures natives relues et parcours réussis | Audit régional ajouté ; à exécuter |
| 2 | Arrivée vivante, gestes, raccords et reprise des plans | Convoi et Assiatou lisibles en action | Première passe fonctionnelle livrée ; revue visuelle à faire |
| 3 | Matières, lumière et personnages cohérents | Jour/soir/nuit et gros plans comparables | À faire après référence |
| 4 | Habitants et activités réagissant aux actes | Puits, atelier et retour au village changent visiblement | Activités réactives et réparation locale livrées ; revue visuelle à faire |
| 5 | Exploration orientée et trajets utiles | Deux ordres jouables, aucun tronçon vide injustifié | À examiner sur parcours |
| 6 | Conseil, responsabilités et conséquences | Chaque voie possède un coût compréhensible | À faire |
| 7 | Vent préparé et immédiatement utile | Acquisition et première utilisation lisibles | À faire |
| 8 | Combats différenciés et animations | Chaque rencontre majeure a une fonction distincte | À faire |
| 9 | Grenier et Massamba, sommet du chapitre | Montée dramatique et combat progressif validés | À faire |
| 10 | Retour au village et serment mérités | États du monde et dialogues respectent les issues | À faire |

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
