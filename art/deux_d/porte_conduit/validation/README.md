# Résultats de validation

- `cible-finale.xml` : 98 tests / 1 880 assertions réussis sur le code et les données de `a0d981d9`.
- `globale-intermediaire.xml` : campagne locale commencée avant les dernières retouches,
  2 302 / 2 303 tests réussis. L’unique échec est l’entrée absente du Porte-conduit dans
  le registre d’identité, corrigée dans `6fca4e3f`, puis retestée et incluse dans la suite finale.
  Ce fichier conserve le résultat réel ; il ne constitue pas un passage vert du SHA final.

CI complète à attendre avant fusion. Les avertissements de ressources retenues à la
fermeture restent consignés dans les logs, sans être présentés comme résolus par ce lot.
