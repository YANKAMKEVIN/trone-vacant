# Chapitre 8 — la Forêt des Racines (Sika)

Source : dossier 08 v1, validé par Kevin le 10 décembre (« oui à tout »), Claude Doc
https://claude.ai/artifact/AkxQyFQ2gqVa3TmV6EvpHV. Carte : région `foret_des_racines` de
`data/monde/carte.json` (rive ouest) ; climat « Climats et milieux » v1, section 5.4.

## Plan en quatre lots (même méthode que le chapitre 5)

| Lot | Contenu | État |
|---|---|---|
| 1 | Dix lieux en volumes neutres, portes, climat (Pénombre), départ direct, tests de lieux | PR en cours |
| 2 | Province `foret_racines` à deux camps (Villages du couvert, Rebelles), actes, refus et serment de Mâ Ekobo | à faire |
| 3 | Combats (≈ 20 : singes, fourmis rouges, serpents, Grand Calao, Lance, hommes de Bakary qui fuient, Zoa en deux variantes), « Tenir 5 tours » contre Bakary (jamais de game over), Yandé, voie Lien, Appel de la Grande Couleuvre ; Sika 21 → 29 | à faire |
| 4 | Les douze étapes, cinq quêtes et le secret du roi, Chroniques, bots Bois sacré et Paix des armes en CI | à faire |

## Lot 1 : les lieux

| Lieu | Fichier | Forme | Étapes du dossier |
|---|---|---|---|
| La lisière | `lisiere` | route 44 × 70 m, descend de 2 m | 1 (singes, fourmis rouges) |
| Ekok | `ekok` | clairière 48 × 48 m, village, hub | 2, 3, 8, 12 |
| Le couvert | `couvert` | route 70 × 44 m, fourche vers le vieux fromager | 4 (Yandé), accès au camp |
| Le camp rebelle | `camp_rebelle` | cuvette 34 × 34 m | 5, quêtes du camp |
| Le vieux fromager | `vieux_fromager` | parvis 36 × 44 m, Racines-chemins vers l'autel | 6 (Lien, Couleuvre), secret du roi |
| Le Ravin rouge | `ravin_rouge` | route 70 × 44 m, descend de 6 m jusqu'au barrage | 9, grande quête |
| La montée | `montee` | route 44 × 70 m, monte de 6 m, fourche au sommet | 10 |
| Le bois sacré | `bois_sacre` | cercle 34 × 34 m | 11 (choix Bois sacré) |
| La clairière de la reddition | `clairiere_armes` | aire 34 × 34 m | 11 (choix Paix des armes) |
| La lisière brûlée | `lisiere_brulee` | champ 36 × 36 m, sans porte (on y arrive par l'histoire) | 12 (Bakary) |

Tous les lieux ont un tracé (`trace`) : les quatre routes ont leur fausse route qui paie (souche
creuse, nid de calao, arbres à écorce rouge, grenier de chasseur) ; les six autres sont des
clairières tracées (une allée, un grand palier, le talus boisé autour), pour que le bord du monde
ne se voie jamais. Vérifiés par `tools/traces/verifier.gd` (0 problème).

**Climat.** Pénombre partout sous la canopée (guet réduit à 4 m, zone `canopee`) ; pas de
Pénombre à Ekok, dans la clairière de la reddition ni sur la lisière brûlée (milieux `clairieres`
et `lisiere_brulee` à état vide, nouveau : un état vide retire celui de la province). Ravin rouge
= milieu `ravines`, camp = milieu `camp_rebelle` (feu proche).

**Portes** (`data/recit/declencheurs/<lieu>.json`, scènes `ch8_porte_<lieu>_<porte>`), ouvertes
tant que `chapitre8.fini` n'est pas posé : lisière → Ekok ; Ekok → lisière (nord), couvert (est),
Ravin rouge (ouest), montée (sud) ; couvert → camp (est), vieux fromager (fourche nord) ; montée →
bois sacré (ouest du sommet), clairière (est du sommet). Chaque porte a son retour (test). Le lot
4 posera les conditions des étapes.

Départ direct : `--depart=chapitre8` (Sika niveau 21 à l'orée de la lisière, Ndèye et Coumba au
même niveau, voies Soin, Vision, Rempart, Voile, Appel ; chapitres 1 à 7 finis).

Tests : `tests/integration/test_chapitre8.gd` (climat et Pénombre, habillage, tracés valides,
portes dans les deux sens, rien de solide sur un point de passage, budget des trois niveaux) ;
`tests/unit/test_climate_resolver.gd` (Pénombre sous la canopée, jamais aux clairières).
Captures : `tools/capture/capture_chapitre8.gd`.

### Valeurs par défaut [D] du lot 1

Tailles, positions et orientations de tous les lieux, cases, greniers, abris et troncs ; hauteurs
et rayons des paliers ; trouvailles (baume, 60 et 40 cauris, tonique, 70 cauris) ; teintes
(vert mousse `5e7d3a`, terre rouge `9c3f26`) ; moments par défaut (bois sacré au soir, montée au
soir, camp au soir, clairière au matin) ; Ekok sans Pénombre (clairière du dossier, section 9).
