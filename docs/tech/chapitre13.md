# Chapitre 13 : la chambre scellée

Dossier 11 (partie III, validé le 9 décembre), section 5. Les jumeaux refont le chemin du prologue
à l'envers : la preuve, la porte du fleuve, le couloir des servantes, la chambre du roi, l'alarme.
Répliques [D] provisoires hors des textes clés (consigne de Kevin : avancer, un autre fil peaufine).

## Lots

| Lot | Contenu | État |
|---|---|---|
| 1 | Ouverture au camp, la preuve à Mbanda (liée 10), les jardins à rebours (discrétion), le couloir des servantes et sa garde (liée 11) | ce lot |
| 2 | La chambre scellée (Souffle du roi, testament, lettre à Essomba, liée 14), l'alarme : salle du trône, garde d'Akissi, Akissi laisse fuir (liées 12 et 13) | à venir |
| 3 | Le choix des frères (Koffi, Yao), le retour de Sékou, `chapitre13.fini` | à venir |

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

## Drapeaux partagés (avec les fils des chapitres 14 et 15)

`chapitre13.fini` (camp, le matin), `ch13.koffi` et `ch13.yao` = `rejoint` | `ecart` | `essomba`,
`ch13.sekou=revenu`, `objet.testament`, `objet.lettre_essomba`, `preuve.sage_femme`,
`deblocage.souffle_du_roi` (clé `impregnation.souffle_du_roi`), `deblocage.liee.<id>` (10 à 14).

## Départ, bot, tests

`--depart=chapitre13` (camp, après le chapitre 12 complet, Awa en réserve). Bot :
`tools/bot.sh chapitre13 --depart=chapitre13` (en CI). Tests : `tests/unit/test_chapter13_entry.gd`.
Captures : `tools/capture/capture_chapitre13.gd`.
