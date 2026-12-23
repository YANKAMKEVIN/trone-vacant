# Chapitre 5 : chantier vers 18/20

Départ : `main` 95ad6fc1, puis arrivée/Tribut/Assiatou sur `codex/kelenga-arrivee-tribut` (17280b70, 5bc0c248). Note de départ éditoriale provisoire : 12/20. La cible de 18 ne constitue pas un résultat acquis.

| Lot | Travail | Validation de sortie | État |
|---|---|---|---|
| 1 | Référence complète, deux ordres, moments clés et issues | Captures natives relues et parcours réussis | Audit régional ajouté ; à exécuter |
| 2 | Arrivée vivante, gestes, raccords et reprise des plans | Convoi et Assiatou lisibles en action | Première passe fonctionnelle livrée ; revue visuelle à faire |
| 3 | Matières, lumière et personnages cohérents | Jour/soir/nuit et gros plans comparables | À faire après référence |
| 4 | Habitants et activités réagissant aux actes | Puits, atelier et retour au village changent visiblement | À faire |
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
