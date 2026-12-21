# Son des lieux 2D — audit des chapitres 12 à 14 (19/12/2026)

Lot « finition du son » (points 45 à 50 de la liste de Kevin). Rien n'a été généré ni payé (règle 12) :
les sons qui manquent sont listés avec leur prompt dans `tools/audio/a_generer.json`. Rien n'a été
écouté (aucun haut-parleur) : tout ce qui suit est lu dans les données et le code.

## 45 — Audit des lieux (`tools/audit_son_2d.py --rapport`, en CI)

Pour chaque lieu 2D : un climat ou une musique nommée, un bruitage de pas, une ambiance peinte
(et celle du fond de combat), une boucle d'eau si l'ambiance peinte a des `eaux` ou `cascades`.

Lieux des chapitres 12 à 14 (11 lieux ; le chapitre vient du climat de la fiche 3D ou de son `_doc`) :

| Lieu | Ch. | Musique entendue | Pas | Eau | Feu | Fond de combat |
|---|---|---|---|---|---|---|
| camp_aube | 12 | gué et camp (jour/nuit) | terre | — | oui | oui |
| geoles_palais | 12 | capitale | marbre | — | oui | oui |
| appartements_ngono | 12 | capitale | bois | — | oui | — |
| faubourg_teinturiers | 12 | capitale | terre | source (**ajoutée**) | — | oui |
| toits_ekondo | 12 | capitale | marbre | — | oui | oui |
| couloir_sans_lune | 13 | capitale | marbre | — | oui | oui |
| chambre_scellee | 13 | capitale | marbre | — | oui | — |
| plaine_siege | 14 | capitale | terre | — | oui | oui |
| breche_sud | 14 | capitale | terre | — | oui | oui |
| porte_fleuve | 14 | capitale | marbre | rivière (**ajoutée**) | oui | oui |
| antichambre_trone | 14 | capitale | marbre | — | oui | — |

**Corrigé dans ce lot** : six lieux avaient de l'eau peinte et aucune boucle d'eau (`porte_fleuve`,
`faubourg_teinturiers`, `kossa`, `digue_kossa`, `mbanda`, `piste_termitieres`) : leurs `points` sont
ajoutés à `data/deux_d/sons.json` (boucle et portée [D], posés au centre du plus grand plan d'eau).
Le contrôle refuse désormais un lieu à eaux sans boucle.

**Musiques faites le 20/12** (KH Music Pro, `tools/audio/chapitres.py`, `composer_chapitres.py`, `test_chapitres.py`) : siège (jour pour la plaine, nuit pour brèche et porte du fleuve [D]) et infiltration sont branchés ; duel, boss, fins et jingle sont **branchés** (21/12) par `MusicCues` (`core/audio/music_cues.gd`, données `declencheurs.json` → « musique », test `test_music_cues.gd`) : le duel d'Essomba (les cinq rencontres `ch14_essomba_*`) passe de la phase 1 à 2 à 66 % des PV d'Essomba et à 3 à 33 % (décision de Kevin [D], jamais de retour en arrière, fondu de 1,2 s via `Audio.on_battle_progress`) ; Modou, Bakary et Kouassi jouent `boss_siege` [D] ; les trois fins se jouent par l'étape `{"evenement": "musique", "fin": …}` au début des scènes `ch14_palais_06_*` ; le jingle sonne quand une scène achève un chapitre (`StoryDirector`), musique de lieu baissée dessous. Le combat et la musique de lieu (reprise en 3 s) sont partagés par la 2D et la 3D. Rendu : `node tools/audio/rendre_sections.cjs <kh-music-pro> <sortie> art/audio/khm/chapitres/<x>.khm` (boucles) ou `rendre_khm.cjs` (fins, jingle), puis `importer.py --section` / `--jingle`.

**Ce qui manquait (musique : fait ; reste les ambiances)** — prompts dans `tools/audio/a_generer.json` :

- **Musique** : les chapitres 12 à 14 jouent presque tous la musique de la région « capitale », même au
  siège (plaine, brèche, porte du fleuve), dans le palais la nuit (chapitre 13) et aux épilogues.
  Il manque : musique de siège, d'infiltration, de duel d'Essomba, de boss du siège, trois fins
  (couronnement, prix fort, exil) et un jingle de fin de chapitre. À faire dans KH Music Pro (aucun crédit).
- **Ambiances** : foule de bataille (plaine, brèche), cachot (geôles), nuit du palais, bourdonnement de
  la technologie ancienne (chambre scellée), treuil et chaîne (porte du fleuve).

## 46 — Bruitages manquants

Existent : pas sur terre, herbe, bois, marbre ; interface ; coups, garde, parades, esquive, sorts
(feu, vent, eau, terre, foudre, magie, soin, vision, voile, lien, bouclier, charge, tir, griffe, lame, tambour).
Manquent (aucun son dans le code ni les données aujourd'hui) :

| Famille | Manque | Où |
|---|---|---|
| Sols | pas dans l'eau, sur pierre, métal et scories, boue, sable | gués, chenal, porte du fleuve ; geôles ; forge, fourneau, mines ; rizières, digue ; salines |
| Portes | porte de bois (ouvrir, fermer), grande porte de pierre | appartements, maisons, palais, antichambre |
| Mécanismes | sceau qui s'ouvre, pont-levis, bannière plantée, cloche d'alerte | chambre scellée, plaine, camp de l'Aube, siège |
| Coups | masse, lance (estoc), choc de bouclier, flèche qui passe | combats : tous les coups jouent aujourd'hui `coup_1..3` |
| Sorts | sceau turquoise et or | voie du sceau (chapitre 13) |

Tous ces sons sont dans `tools/audio/a_generer.json` avec : famille de mixage, usage, durée, prompt
anglais, outil (Higgsfield `mirelo_text_to_audio` comme `data/climat/sons.json` ; musiques : KH Music Pro).
**Prix à annoncer à Kevin avant de lancer** (règle 12). Les pas par sol passent aussi par la synthèse
maison (`tools/audio/pas_sols.py`, sans crédit) : pierre, métal, boue et sable peuvent s'y faire.
**Fait le 20/12 sans crédit** : les 15 sons restants (pas eau/pierre/métal/boue/sable ×4, pont-levis, bannière,
bouclier, flèche, sceau, cinq ambiances) sont synthétisés (`tools/audio/synthese_manquants.py`, numpy ; briques
`synth_base.py`, modèles `synth_pas.py`, `synth_objets.py`, `synth_ambiances.py`). Les boucles sont circulaires
(fréquences multiples de 1/durée, événements posés avec retour au début, réverbération circulaire) : pas de fondu.
Vérifiés par l'analyse, faute d'écoute : `tools/audio/test_synth_manquants.py` (timbre par sol, quatre variantes
distinctes, attaque et fin muette, choc du pont-levis à 3,05 s, rythme des tambours à 72 par minute et du cliquet
à 0,5 s, raies du bourdonnement, bouclage). Sols par lieu : `data/deux_d/sons.json` (eau : gués, chenal, porte du
fleuve ; pierre : geôles, couloirs, crêtes ; métal : forge, fourneaux, mines, scories ; boue : rizières, digue de
Kossa, piste du limon ; sable : salines, rives) ; ambiances en `points` au centre du lieu, portée = tout le lieu.
Déclencheurs : pont-levis (`ch14_02_plaine`), bannière (`ch12_01_camp`), sceau (`ch13_04_chambre`), flèche et
bouclier (`fleche_fleuve`, `volee_fleuve`, `lever_bouclier`, `bouclier_allie`). Valeurs [D], à juger à l'oreille.
Chaque son livré : ligne au registre des droits, `mesure_niveaux.py`, entrée au catalogue, et sa ligne
retirée de la liste (le contrôle refuse un son déjà au catalogue resté dans la liste).

## 47 — Mixage

Aucun son nouveau n'est entré : `tools/check_audio.py` reste vert (96 sons, aucune crête au-dessus de
−1 dBTP). Les sons à venir ont déjà leur famille de mixage (`a_generer.json`, contrôlée) : à l'arrivée,
`python3 tools/audio/mesure_niveaux.py` puis `--corriger` (`docs/tech/mixage.md`). Cibles par famille
inchangées. L'écoute sur le S24 reste à faire.

## 48 — Transitions et fondus

| Transition | Avant | Maintenant |
|---|---|---|
| Voyage entre lieux 2D : voile | 0,5 s (`fondu_voyage`) | inchangé |
| Voyage : ambiance, feux et eaux du lieu quitté | **coupés net** à la libération du lieu, sous le voile | **s'éteignent pendant le voile**, 2D (`PlaceSound2D.fade_out`) et 3D (`Place.fade_out_sounds` → `AmbiencePlayer.fade_out` + `SoundFade` pour les braseros), durée `fondu_voyage` (0,5 s) |
| Musique d'un lieu à l'autre | fondu enchaîné 1,2 s (`fondu_s`) ; même morceau d'une région : continue | inchangé |
| Feux et eaux du lieu d'arrivée | montent en 1,2 s (`PlaceSound2D.FADE_S`) | inchangé, désormais contrôlé égal à `fondu_s` |
| Ambiance d'arrivée | monte en 3 s (`climat/sons.json`, `fondu_s`) | inchangé : lente exprès [D] |
| Entrée en combat | musique de combat en fondu 1,2 s ; ambiance du lieu continue sous le fond de combat | inchangé |
| Fin de combat | musique coupée en 1,2 s, jingle tout de suite ; musique du lieu reprise en 3 s | inchangé (reprise la plus lente, exprès) |
| Cinématique | musique de la bobine en fondu 1,2 s | inchangé |

Règles contrôlées par `tools/audit_son_2d.py` (CI) : le fondu de la musique n'est pas plus court que le
voile d'un voyage, la reprise après combat n'est pas plus rapide que le fondu ordinaire, `FADE_S` = `fondu_s`.
Le contrôle vérifie aussi que `boot.gd` (3D) et `boot_2d.gd` éteignent le lieu quitté sur `fondu_voyage`, la
durée du voile. Tests GUT : `test_ambience_mix.gd` (l'ambiance s'éteint, plus de ponctuel), `test_sound_fade.gd`
(feux 3D en fondu, jamais coupés net). En 3D les eaux sont la couche « milieu » de l'ambiance ; la musique n'est
pas coupée : elle se fond vers celle du lieu d'arrivée (1,2 s, plus longue que le voile) ou continue (même région).

## Sons jamais déclenchés

`tools/check_sons_utilises.py` (CI) : un son de `audio.json` (`sons`, `musiques`) ou de `climat/sons.json`
(`boucles`, `ponctuels`) doit être nommé par une donnée (hors définitions et `mixage.json`) ou une chaîne de
`game/`, `core/`. Audit du 20/12 : **les 119 sons du catalogue sont déclenchés, aucun orphelin** (la liste
d'exceptions `tools/sons_non_declenches.json` est vide, plafond 0 : elle ne peut que raccourcir ; une entrée inutile
échoue aussi). Limite : le contrôle voit qu'un son est *nommé*, pas qu'il sonne au bon moment.

## 49 — Fiche boutique

`docs/boutique.md` : titre, courte et longue description, FR et EN, avec les points à valider (prix, classement, captures).
Pas de bande-annonce.

## 50 — Droits

`tools/check_droits.py` (CI, test `tools/test_check_droits.py`) : chaque fichier de `assets/` (hors `.import`
et `.uid`) doit être couvert par un chemin entre apostrophes inverses de `docs/droits/registre.md`
(`*`, `**`, `{a,b}`, `<…>`, dossier). État au 19/12 : les 2 018 fichiers sont couverts (313 motifs), images
Kling comprises (cartes cibles du prologue et des chapitres 1 et 2, portraits des ennemis, textures du
chapitre 1, emblème de l'écran titre). Un nouvel asset sans ligne fait échouer la CI.
Limite : le contrôle vérifie la **présence** de la ligne, pas son exactitude ; il ne couvre pas
`docs/design/reference/fiches_2d/` (46 fiches) ni `dialogues_codex/`, hors du jeu livré, dont la provenance
n'est pas au registre : à renseigner par Kevin (outil et compte).

## Bruitages branchés (déclencheurs par la donnée)

`data/audio/declencheurs.json` + `SoundCues` (`core/audio/sound_cues.gd`) : **portes** (au voyage entre deux lieux, `boot_2d.gd`
et `boot.gd` : « ouvrir » au début du fondu, « fermer » à l'arrivée ; lieux rangés en familles `bois` — maisons, chambres,
appartements — ou `pierre` — grande cour, salle du trône, antichambre, chambre scellée, geôles ; la pierre l'emporte, aucun
son entre deux lieux de plein air) ; **cloche** des gardes qui repèrent Kamé (`GuardPosts2D.alert`, lieux listés dans
`alerte.garde`) et au début de la bataille du siège (étape `ch14_02_plaine`) ; **sceau** (`scelle_ouvre`, étape de
`ch13_04_ouvrir`) ; **`coup_masse` / `coup_lance`** : `son_impact` des familles `masse` et `lance` de
`data/battle/mises_en_scene.json` (le sabre garde `lame`). Nouvelle étape de récit `{"evenement": "son", "id": "…"}`.
Un son absent du catalogue ne joue rien. Test : `tests/unit/test_sound_cues.gd`. [D] familles de lieux et portée de la cloche,
à juger à l'oreille.

## Musique de tension en discrétion (20/12, `claude/son-tension-soustitres`)

Quand des gardes approchent ou cherchent Kamé, une couche grave monte **par-dessus** la musique du lieu,
puis redescend quand ils s'éloignent. **Couche** : `tension_discretion` (`assets/audio/sons/monde/`, 22 s,
boucle sans couture), synthétisée sans crédit (`tools/audio/synth_tension.py`, rendue par
`synthese_tension.py`, numpy) : bourdon dissonant (seconde mineure sur la tonique), cœur à 24 battements
par boucle, cristal aigu qui bat, frottements de métal. Au catalogue (`audio.json`, bus Musique : le réglage
du joueur la commande), famille de mixage `monde_boucle` (−26 LUFS, `volume_db` −2 posé par
`mesure_niveaux.py --corriger`), ligne au registre des droits, contrôlée par l'analyse
(`tools/audio/test_tension.py`, en CI : durée, bouclage, grave dominant, cœur à la période d'un battement).
**Logique** : `TensionMix` (`core/audio/`, pure) et `TensionLayer2D` (nœud « Tension » de chaque lieu 2D).
Chaque garde pèse de 0 à `debut_x_vue` × sa portée de vue à 1 à `plein_x_vue` × sa portée (smoothstep) ;
Kamé dans son regard = 1 ; un poste qui a perdu Kamé (répit) garde `plancher_recherche` ; la couche suit le
garde le plus pressant, monte en `montee_s`, retombe en `descente_s`, volume = niveau^`courbe`, arrêtée sous
`seuil_silence` ; Kamé caché ou voilé ×`cache_facteur`. Gardes lus : ronde du passage discret
(`StealthField2D`) et postes visibles (`GuardPosts2D`) ; la couche se tait pendant un combat et un récit.
Au voyage, elle s'éteint pendant le voile (`boot_2d.gd`, comme `PlaceSound2D`). Tous les réglages sont
dans `data/audio/tension.json` [D]. Tests : `test_tension_mix.gd`, `test_tension_2d.gd` (aucun son réel).
**Pas des gardes** : un garde en ronde qui marche à moins de `pas_garde_m` de Kamé fait entendre le pas du
sol du lieu à la cadence `pas_intervalle_s`, d'autant plus fort qu'il est proche (jusqu'à `pas_gain_db` plus
bas à la limite), et déclenche la légende « pas_garde ». Les postes (immobiles) n'en font pas.

## Sous-titres des sons importants (20/12)

Réglage « Sous-titres » existant (désormais « répliques en marchant et sons importants ») : une courte
mention `(La cloche d'alerte sonne)` en haut au centre, panneau NUIT à filet LAITON, texte 24 px (bible
UI/UX), fondu de 0,2 s (aucun fondu avec « mouvements réduits »), jamais de toucher, deux mentions au plus à
la fois. **Données** : `data/audio/legendes.json` (légendes : texte, durée, délai de grâce ; `sons` : son du
catalogue → légende), textes FR + EN (`data/i18n/en/audio/legendes.json`). `SoundCues.play` annonce la
légende en même temps que le son (cloche d'alerte, porte qui s'ouvre ou se referme au voyage, sceau,
pont-levis, bannière plantée) ; `pas_garde` vient de `TensionLayer2D`. `SoundCaptionBar` (`game/ui/`) est
attachée à `Boot2D` **et à `Boot` (3D, 21/12)** (elle survit au changement de lieu, sous le voile). Tests :
`test_sound_captions.gd`, `test_tension_2d.gd`, `test_tension_3d.gd`.
Rien de tout cela n'a été écouté ni joué sur téléphone (Godot absent) : validé par la CI seulement ; niveaux,
seuils et durées [D] à juger sur le S24.

## En 3D (21/12, `claude/son-3d-legendes`)

Mêmes moments, mêmes données, **rien de dupliqué** : `SoundCues`, `MusicCues`, `TensionMix`, `SoundCaptions` sont partagés.
- **Sous-titres** : `SoundCaptionBar.attach(self)` dans `Boot._ready` (nœud `SousTitresSons`, couche 10 sous le voile 20) ; elle
  survit à `_clear` et aux voyages ; le réglage « Sous-titres » est lu par `SoundCaptions` (inchangé).
- **Déjà partagés par le récit** (même `StoryEventRouter`, même `StoryDirector`) : étapes `son` (sceau, cloche du siège, pont-levis,
  bannière des scènes `ch12`–`ch14`), musiques de fin et jingle ; **portes** au voyage (`Boot.travel`) ; sons de combat
  (`mises_en_scene.json`, `battle_staging`). Rien à brancher.
- **Branché ce jour** : `TensionLayer3D` (nœud `Tension` du lieu, posé avec le passage discret `StealthField`) : même calcul que la 2D
  sur la ronde du soldat du couloir des servantes (seul passage discret 3D) ; pas du garde avec le sol du lieu (pas 3D, sinon ceux de sa fiche
  2D [D]) et légende `pas_garde` ; s'éteint au voyage (`Place.fade_out_sounds`). `StealthField._on_caught` joue la cloche d'alerte **si**
  `declencheurs.json › alerte.garde` nomme le lieu (le couloir n'y est pas : silence [D]). Test : `test_tension_3d.gd` (sans son réel).
- Validé par la CI seulement (Godot absent), rien écouté.

## À écouter sur S24 (session d'écoute de Kevin)

Cochez au fur et à mesure ; « [D] » = valeur par défaut à juger. Réglages : Sous-titres activés pour voir les mentions.

| Son / musique | Où l'entendre | À juger ([D]) |
|---|---|---|
| `siege_jour` / `siege_nuit` | plaine du siège (jour) ; brèche sud, porte du fleuve (nuit) | choix jour/nuit par lieu [D] ; boucle sans à-coup |
| `infiltration` | couloir sans lune, chambre scellée, geôles | tension trop forte ou pas assez |
| `duel_essomba_phase1/2/3` | duel d'Essomba (ch. 14) | seuils 66 % et 33 % [D] ; fondu 1,2 s |
| `boss_siege` | combats Modou, Bakary, Kouassi | choix des trois boss [D] |
| `fin_couronnement` / `fin_prix_fort` / `fin_exil` | début de l'épilogue de chaque fin | durée, pas de reprise de la musique de lieu |
| `jingle_chapitre` | fin d'un chapitre (sauf le 14) | longueur, musique de lieu baissée dessous |
| `tension_discretion` (couche) | passage discret : couloir des servantes (3D, prologue), postes de gardes et rondes 2D | montée 1,6 s, retombée 4,5 s, volume, courbe [D] |
| Pas de garde + « (Des pas de garde se rapprochent) » | à moins de 7 m d'un garde en ronde | cadence 0,6 s, gain −16 dB, une seule mention par 6 s |
| `cloche_alerte` + « (La cloche d'alerte sonne) » | gardes qui repèrent Kamé (geôles, faubourg des teinturiers), début du siège | portée, répétition (3 s) |
| `porte_bois_ouvrir/fermer`, `porte_pierre_grande` + « (Une porte s'ouvre / se referme) » | voyage entre un lieu intérieur et l'extérieur (bois : maisons, chambres ; pierre : palais, trône) | familles de lieux [D], pierre l'emporte |
| `scelle_ouvre` / `sort_glace_ou_sceau` + « (Le sceau s'ouvre dans un éclat) » | chambre scellée (ch. 13) ; glyphes | niveau, synchro avec l'image |
| `pont_levis` + « (Le pont-levis s'abat) » | duel de Modou | synchro avec l'image |
| `banniere_plantee` + « (Une bannière est plantée) » | Kamé au camp de l'Aube | |
| `coup_masse`, `coup_lance`, `coup_bouclier`, `fleche_passe` | combats : masse, lance, techniques du siège (bouclier, flèche) | impact, niveau face aux coups existants |
| `pas_eau`, `pas_pierre`, `pas_metal`, `pas_boue`, `pas_sable` (4 variantes) | gués et porte du fleuve ; geôles ; forge ; digue ; salines | naturel, répétition audible |
| `amb_foule_bataille`, `amb_cachot`, `amb_nuit_palais`, `amb_hum_ancien`, `amb_chaine_treuil` | plaine et brèche ; geôles ; couloir sans lune, chambre scellée ; chambre scellée ; tour de la chaîne et porte du fleuve | portée « tout le lieu » [D], boucle sans couture |
| Fondu du voyage | tout voyage : ambiance, feux et eaux s'éteignent sous le voile (0,5 s) | pas de coupure nette |
| Ducking du dialogue | toute réplique (2D et 3D) : musique −9 dB, ambiances −8 dB tant que la boîte est visible | attaque 0,4 s, retour 1,6 s, profondeurs [D] (`data/audio/ducking.json`) |
| Creux sous un son important | cloche, sceau, pont-levis, bannière (légendes `important`) : musique −5 dB, ambiances −4 dB pendant 1,5 s | durée, profondeur [D] ; actif même sans sous-titres |
| Menu de pause (Échap / retour d'un combat, dialogue) | musique −12 dB, effets et ambiances en pause, reprise au même endroit à la fermeture | atténuation, coupure nette ou non [D] |
| Arrière-plan de l'appli | tout se coupe (Master muet, lecteurs en pause) ; reprise au retour (accueil, écran verrouillé, notifications) | reprise sans à-coup, aucun son qui s'échappe |
| Réglages › Son | curseurs Général, Musique, Effets, Ambiances, Voix, Interface | l'Ambiances isole bien eaux, feux, faune, climat (nouveau bus) |
| Sous-titres | toute mention ci-dessus, 2D **et 3D** | lisibilité (24 px), position en haut, réglage coupé = aucune mention |

## Ducking, volumes par catégorie, pause et arrière-plan (21/12, `claude/son-ducking-bus`)

- **État avant** : un seul ducking existait (musique −14 dB sous le jingle de fin de chapitre, compresseur du bus Musique
  sous les coups en combat) ; volumes Musique/Effets/Voix/Interface seulement ; ambiances, eaux, feux et faune sur le
  bus Effets ; rien en pause ni en arrière-plan (la pause gelait l'arbre : les sons du lieu s'arrêtaient, la musique
  continuait à plein volume).
- **Bus `Ambiances`** (nouveau, `default_bus_layout.tres`) : ambiances du climat, faune, boucles d'eau et feux 2D, brasero 3D.
  Curseur **Général** (bus Master) et **Ambiances** dans Réglages › Son ; sauvegardés dans `reglages.json` (un ancien
  fichier reprend les défauts : général 1,0, ambiances 0,9 [D]).
- **Ducking** (`DuckMix`, `data/audio/ducking.json`, `AudioDuck`) : un effet Amplify « duck » par bus, piloté par raisons
  (`dialogue`, `sous_titre`, `pause`) ; la plus forte l'emporte par bus ; attaque et retour fondu en dB/s, sans toucher
  au réglage du joueur. `dialogue` : suit la visibilité de la boîte de réplique du récit partagé (2D, 3D, combats
  racontés). `sous_titre` : légendes marquées `important` (`legendes.json`), même sous-titres coupés.
- **Pause** (`PauseOverlay`) : raison `pause` ; les lecteurs d'Effets et d'Ambiances en cours sont mis en pause puis
  repris ([AudioSuspend], jamais un lecteur déjà en pause) ; la musique continue, atténuée. Libéré à la sortie du nœud :
  reprendre, écran titre, tout chemin.
- **Arrière-plan** : `NOTIFICATION_APPLICATION_PAUSED/FOCUS_OUT` → Master muet + tous les lecteurs en pause ;
  `RESUMED/FOCUS_IN` → reprise. Tests GUT sans son réel : `tests/unit/test_audio_duck.gd`. CI seulement, **rien écouté**.
