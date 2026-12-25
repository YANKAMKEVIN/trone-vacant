# Reprises du récit après une mise en scène ajoutée

Les sauvegardes v8 conservent `recit.reprise`. Les nouvelles reprises portent l’identité
canonique de l’étape (`ancre`), celle de la suivante, son genre et l’ancien index. L’identité
est calculée sur les données françaises avant traduction ; les plans et les humeurs n’en
font pas partie. Insérer une prise avant une réplique ne décale donc plus sa reprise.

Une réplique réécrite peut reprendre à sa suivante conservée. Un choix non fait ne saute
pas à sa suivante : ses destinations et clés de drapeaux identifient le choix, même si son
libellé ou l’ordre des options change. Deux étapes identiques restent distinguées par leur
numéro d’occurrence ; ajouter une occurrence identique avant elles nécessite une revue.
Les événements conservent le point après leur effet, pour éviter de repayer une récompense.
Le format global de sauvegarde et les migrations v1 à v8 restent inchangés.

## Anciennes sauvegardes sans ancre

`data/recit/reprises_legacy.json` contient les repères des 513 scènes des points
`143ef044` (main) et `6540ccee` (QA). L’index et le dernier tableau connu permettent de
retrouver une étape seulement si la correspondance est unique et existe encore.
Les prises inactives en 2D et dans certains anciens lieux sont prises en compte.
**Une ancienne sauvegarde ne précise pas sa version de récit** : les correspondances
ambiguës gardent leur index. Cela ne garantit pas la migration de tous les builds
intermédiaires non versionnés, ni de scènes entièrement réécrites. Ne pas deviner un choix.

Régression reproduite : avec l’ancienne reprise à l’autel, une prise ajoutée pouvait rejouer
le gain d’Allégeance de Ndèye et passer de 4 à 8. Les fixtures main et QA sont maintenant
reprises sur « Laissez-les… » avec 4 points. Ces essais utilisent des enveloppes et profils
QA isolés ; aucune sauvegarde personnelle n’est modifiée.

## Reproduire le manifeste

Depuis un clone qui possède les deux commits historiques :

```sh
python3 tools/qa/snapshot_story_checkpoints.py
```

Puis lancer `tools/qa/build_story_checkpoints.gd` avec Godot headless, pilote audio Dummy,
un profil utilisateur QA isolé et l’argument :

```text
--sources=res://build/qa-campagne/reprise-ch3/sources-legacy.json
```

Le collecteur utilise `git archive` en mémoire et ne change aucun checkout. Le compilateur
rejoue les chemins possibles des choix et des tableaux pour produire le manifeste suivi.
Les fichiers intermédiaires vont dans `build/`, ignoré par Git. La CI utilise le manifeste
suivi ; elle n’a pas besoin de régénérer les instantanés dans un clone superficiel.

Tests : `tests/unit/test_story_checkpoint.gd`, avec les suites existantes de reprise,
récit, traduction, enveloppe et migration de sauvegarde. Aucun son ni validation téléphone
ne fait partie de ces contrôles.
