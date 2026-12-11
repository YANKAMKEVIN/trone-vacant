# Chapitre 13 : la chambre scellée

Dossier 11 (partie III, validé le 9 décembre), section 5. Les jumeaux refont le chemin du prologue
à l'envers : la preuve, la porte du fleuve, le couloir des servantes, la chambre du roi, l'alarme.
Répliques [D] provisoires hors des textes clés (consigne de Kevin : avancer, un autre fil peaufine).

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Ouverture au camp, la preuve à Mbanda (liée 10), les jardins à rebours (discrétion), le couloir des servantes et sa garde (liée 11) | fusionné (PR 97) |
| 2 | La chambre scellée (Souffle du roi, testament, lettre à Essomba, liée 14), l'alarme : salle du trône, garde d'Akissi, Akissi laisse fuir (liées 12 et 13) | ce lot |
| 3 | Le choix des frères (Koffi, Yao), le retour de Sékou, `chapitre13.fini` | ce lot |

## Récit (lot 1)

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch13_00_camp` | camp de l'Aube (auto, allée vers la table, après `chapitre12.fini`) | la clé ouvre la chambre ; d'abord la preuve ; `ch13.etape=preuve` ; destination `mbanda` sur la carte |
| `ch13_01_preuve` | Mbanda (arrivée) | l'aveu de la sage-femme (`preuve.sage_femme`), liée 10 **Pas d'avance** ; carton, nuit sans lune, voyage aux jardins |
| `ch13_02_porte`, `_jardins_passes` | jardins du fleuve | discrétion `data/recit/discretion/jardins_fleuve.json` (deux sentinelles, deux manguiers, Voile 8 s), de l'arche vers l'escalier |
| `ch13_03_couloir`, `_garde` | `couloir_sans_lune` (copie du couloir du prologue, jarres de l'ouest rangées) | discrétion (une ronde côté est, l'alcôve d'Awa), puis combat `ch13_garde_couloir` (simulé : 100 %, 36 tours) ; liée 11 **Bouclier d'orage** ; `ch13.etape=chambre` |

Liées : Pas d'avance (Vent + Vision : `revele_ennemis`, l'équipe avance de 0,5) ; Bouclier
d'orage (Foudre + Rempart : Bouclier 60 et effet `orage`, qui `foudroie` l'attaquant de 6 % de ses
PV max, deux tours). [D] : chiffres, positions, textes.

## Récit (lot 2)

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch13_01_preuve` (suite) | Mbanda, puis le feu de camp | carton « Le soir, au feu de camp » : liée 12 **Bûcher jumeau** |
| `ch13_04_ouvrir` | couloir (OUVRIR la porte au fond, `ch13.etape=chambre`) | les deux moitiés de la clé ; voyage à `chambre_scellee` |
| `ch13_04_chambre` | `chambre_scellee` (copie neutre de la chambre de la foudre) | testament, lettre à Essomba, **Souffle du roi** (imprégnation 6), liée 14 **Garde du roi** ; `ch13.etape=alarme` ; voyage à la salle du trône |
| `ch13_05_alarme`, `_akissi` | salle du trône (nuit) | l'alarme, puis combat `ch13_garde_akissi` (simulé : 100 %, 55 tours) ; Akissi lit la preuve et laisse fuir (`akissi.a_vu_preuve`) ; liée 13 **Tourbillon** ; `ch13.etape=freres`, retour au camp le matin |

Liées : Bûcher jumeau (Feu + Lien : Brûlure et Lié sur tous les ennemis) ; Tourbillon (Vent + Lien :
60 × 2 sur tous les ennemis) ; Garde du roi (Souffle du roi + Rempart : relève tous les tombés à
50 %, Bouclier 80 et `muraille` deux tours, une fois par combat). Les déclencheurs du prologue et
de l'essai du trône se taisent au chapitre 13 (`!prologue.fini`, `!ch13.etape`). [D] : chiffres,
positions, textes, garde d'Akissi (niveau 45, 1 100 PV).

## Récit (lot 3)

| Scène | Lieu | Ce qui se passe |
|---|---|---|
| `ch13_06_freres` | camp de l'Aube (arrivée, au retour du palais) | Koffi puis Yao choisissent (événement `choix_frere`, `ProvinceAllegiance.brother_choice`) : loyauté ≥ +40 → `rejoint` (scène, ralliement au niveau de Kamé), 0 à +39 → `ecart`, sous zéro → `essomba` ; seuils dans `data/allegeance/crans.json` (« freres ») |
| (suite, carton « La veille du conseil de guerre ») | camp | Sékou revient avec Éla et Boué, donne la fin de la lettre de Ndoumbé (`objet.lettre_ndoumbe`), `ch13.sekou=revenu`, `chapitre13.fini`, `ch13.etape=fin` |

Koffi (masse : Fracas, Coup de tambour) et Yao (lance : Percée) jouables [D]. Les acteurs de
`camp_aube.ch13.json` montrent au camp Sékou et les frères ralliés. Chroniques du chapitre écrites.
Départ direct : Koffi à +45, Yao à +10 [D], pour que le bot traverse deux issues. Les quêtes des
frères (lot 4b du chapitre 12, autre fil) font monter `allegeance.koffi` et `allegeance.yao`.

## Drapeaux partagés (avec les fils des chapitres 14 et 15)

`chapitre13.fini` (camp, le matin), `ch13.koffi` et `ch13.yao` = `rejoint` | `ecart` | `essomba`,
`ch13.sekou=revenu`, `objet.lettre_ndoumbe`, `objet.testament`, `objet.lettre_essomba`, `preuve.sage_femme`,
`deblocage.souffle_du_roi` (clé `impregnation.souffle_du_roi`), `deblocage.liee.<id>` (10 à 14).

## Départ, bot, tests

`--depart=chapitre13` (camp, après le chapitre 12 complet, Awa en réserve). Bot :
`tools/bot.sh chapitre13 --depart=chapitre13` (en CI). Tests : `tests/unit/test_chapter13_entry.gd`, `test_chapter13_palace.gd`, `test_chapter13_brothers.gd`.
Captures : `tools/capture/capture_chapitre13.gd`.
