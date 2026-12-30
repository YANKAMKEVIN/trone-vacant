# Banc de budget C6 — attendre les attaches différées

Le banc de budget créait puis détruisait sept lieux sans céder une image au moteur. Les attaches différées de distribution et les renouvellements de météo n’étaient pas achevés pendant la collecte ou le comptage des orphelins.

Comparaison headless / audio Dummy, profils isolés, même runtime `25d07221` et même ancien test que `5a622be9` : **7 tests / 1 843 assertions** passent [avant](avant.log), avec **62 orphelins**. L’ajout d’attentes avant la première mesure, après chaque application graphique et après destruction conserve **7 / 1 843**, sans orphelin ni avertissement moteur dans la [relance](apres.log).

Seul `tests/integration/test_chapitre6.gd` change ; aucune logique de météo ni de sauvegarde n’est modifiée. Ce résultat valide le nettoyage du banc et ses mesures après attache, pas le rendu artistique ni la performance sur téléphone. La première suite élargie de Mbanda (26 / 2 418) conserve son journal avec les 62 orphelins : elle n’est pas présentée comme propre à cet égard.
