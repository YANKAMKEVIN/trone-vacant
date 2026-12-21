# Fiche boutique — Le Trône vacant / The Empty Throne

_Texte de la fiche Google Play, FR et EN (19/12/2026). Brouillon à valider par Kevin ; bande-annonce : voir la section en fin de fichier. Tout ce qui est écrit vient de `docs/design/vision.md` et des docs `docs/tech/` : rien n'est promis qui ne soit dans le jeu. Longueurs aux limites du Play Store (titre 30, courte description 80, description 4000)._

À arrêter avant la publication [D] : le prix (vision : essai gratuit puis achat unique, 9,99 € [D]), la classification (visée PEGI 12 [D], à confirmer par le questionnaire de la boutique), la liste exacte des chapitres de la version publiée, les captures (S24, paysage) et l'icône (`assets/icone/`).

## Français

**Titre (≤ 30)** : Le Trône vacant

**Courte description (≤ 80)** : Deux enfants, sept ans, une guerre. Ce que tu sauves te suivra.

**Description complète**

Une nuit, le roi d'Ekondo meurt et son trône reste vide. Kamé et Alma, deux enfants jumeaux, fuient le palais. Sept ans plus tard, ils reviennent pour le reprendre : non par la peur, comme Essomba qui tient le royaume, mais par la confiance de ceux qu'ils ont aidés.

Le Trône vacant est un RPG d'aventure narratif, original de bout en bout, pensé pour le téléphone et le jeu au pouce, en paysage.

**Ce que tu sauves te suivra**
Chaque village aidé, chaque promesse tenue, chaque frère convaincu revient à la fin, dans l'armée du siège ou contre toi. L'Allégeance, notre système signature, mesure la loyauté des provinces, des compagnons et des frères neutres : elle bouge avec tes actes, elle se lit dans le monde, et elle décide de la bataille finale et de la fin.

**Deux héros, un seul cœur**
Joue Kamé et Alma, chacun avec ses pouvoirs, ses amis et son ton, à travers les provinces du royaume : des Monts voilés aux Hautes Terres, du Grand Fleuve à la forêt des Racines.

**Des combats lisibles, joués au toucher**
Des combats d'équipe où l'on comprend toujours qui agit, sur qui et pourquoi. Tu attaques au bon moment, tu pares, tu esquives les coups annoncés ; les grandes batailles de la dernière partie mettent ton armée en jeu.

**Un monde peint, vivant**
Des lieux peints à la main dans une même direction artistique, de la lumière, du vent, des flammes, de la brume, des bêtes qui réagissent à ton passage. Musique originale et ambiances propres à chaque région, de jour comme de nuit.

**Pensé pour le mobile**
- Se joue au pouce, en paysage ; manette reconnue, jamais exigée.
- Séances de 10 à 20 minutes qui ont un sens ; sauvegarde automatique.
- Trois niveaux de graphismes pour s'adapter à ton téléphone.
- Textes et dialogues en français et en anglais.
- Mode photo pour garder tes plus beaux moments.

**Notre promesse**
Essai gratuit du prologue et de la première partie (environ 6 heures), puis un achat unique pour la suite (30 à 40 heures en tout). Aucune publicité. Aucun achat qui donne de la puissance.

Une histoire grave et épique : la violence se montre par l'ombre et la chute, jamais par le sang.

## English

**Title (≤ 30)**: The Empty Throne

**Short description (≤ 80)**: Two children, seven years, one war. What you save will follow you.

**Full description**

One night, the king of Ekondo dies and his throne stands empty. Kamé and Alma, twin children, flee the palace. Seven years later they return to take it back: not through fear, as Essomba holds the kingdom, but through the trust of the people they helped.

The Empty Throne is an original narrative adventure RPG, made from start to finish for phones and thumb play, in landscape.

**What you save will follow you**
Every village you help, every promise you keep, every brother you win over comes back at the end, in the army at the siege or against you. Allegiance, our signature system, tracks the loyalty of provinces, companions and neutral brothers: it moves with your actions, shows in the world, and decides the final battle and the ending.

**Two heroes, one heart**
Play Kamé and Alma, each with their own powers, friends and tone, across the provinces of the kingdom: from the Veiled Mountains to the Highlands, from the Great River to the Root Forest.

**Readable battles, played by touch**
Team battles where you always know who acts, on whom, and why. Strike at the right moment, parry, dodge telegraphed blows; the large battles of the final part put your army on the line.

**A painted, living world**
Places painted by hand in one art direction, with light, wind, flames, mist and animals that react as you pass. Original music and ambiences for each region, by day and by night.

**Built for mobile**
- Played with your thumbs, in landscape; controllers supported, never required.
- Sessions of 10 to 20 minutes that make sense; automatic saving.
- Three graphics levels to fit your phone.
- Text and dialogue in French and English.
- Photo mode to keep your best moments.

**Our promise**
A free trial of the prologue and the first part (about 6 hours), then a single purchase for the rest (30 to 40 hours in all). No ads. No purchase that gives power.

A grave, epic story: violence is shown through shadow and falling, never through blood.

## Captures (Le Trône vacant 2D)

Tirées du vrai jeu, paysage 1920×1080, JPEG ~q88 < 400 Ko, en CI (Xvfb, son coupé) : `tools/capture_boutique_2d.sh` + `tools/boutique_jpeg.py`, lancés par le workflow CI à la main (`boutique_captures`) qui committe les images sur la branche. Dossiers : `docs/boutique/captures/fr/` et `docs/boutique/captures/en/` (mêmes noms). Les stick tactile et aides de début de lieu sont ceux du jeu. Remarque [D] : la carte du royaume (06) montre un panneau sombre, lisible. **Défauts levés (21/12, `claude/defauts-captures`)** : le bouton « HISTORIQUE » du dialogue restait en français en anglais (désormais `I18n.t("Historique")`, table `_code.json`, contrôle `tools/i18n.py` des textes en dur et des `I18n.t(<expression>)`, test `test_i18n_texte_en_dur.py`) ; l'étiquette « La crête des Paratonnerres » de la carte touchait le bord (marge minimale de 12 px entre étiquette et cadre, `JourneyMap.label_left`, `test_journey.gd`). Captures à relancer (`boutique_captures`) pour relire les images corrigées.

| # | Fichier | Moment | Légende FR | Caption EN |
|---|---|---|---|---|
| 1 | `01_exploration_jour` | exploration de jour, bassin de la Source | Un monde peint, vivant | A painted, living world |
| 2 | `02_exploration_nuit` | exploration de nuit, jardins du fleuve | Le palais, la nuit | The palace by night |
| 3 | `03_discretion_regard` | discrétion, cônes de regard des gardes | Glisse-toi hors de leur regard | Slip out of their sight |
| 4 | `04_dialogue_buste` | dialogue avec bustes (Alma, appartements) | Deux enfants, une promesse | Two children, one promise |
| 5 | `05_combat` | combat d'équipe avec interface | Des combats lisibles, joués au toucher | Readable battles, played by touch |
| 6 | `06_carte_voyage` | carte du royaume et voyage | Rallie les provinces | Rally the provinces |
| 7 | `07_camp_aube` | camp de l'Aube, bannières | Ce que tu sauves te suivra | What you save will follow you |
| 8 | `08_lieu_cercle_des_rois` | le Cercle des Rois, lieu spectaculaire | Le royaume t'attend | The kingdom awaits |

## Bande-annonce (21/12)

`docs/boutique/bande_annonce/bande_annonce_fr.mp4` et `bande_annonce_en.mp4` : 1920×1080, 30 i/s, H.264 + AAC, ~40 s, < 30 Mo, musique à -16 LUFS intégrés. Tirée du vrai jeu 2D : huit prises de 5 à 6 s (exploration de jour, de nuit, discrétion, dialogue, combat, arrivée au camp de l'Aube, le Cercle des Rois) filmées en CI par Godot Movie Maker sous Xvfb, sans son (pilote Dummy ; la piste du moteur n'est pas gardée), sans aides contextuelles. Cartons titre dans le style de l'interface (Marcellus et Barlow, jetons `data/ui/tokens.json`) : « Le Trône vacant » / « The Empty Throne », accroche de la fiche au début, « Ce que tu sauves te suivra » à la fin. Plans : `data/boutique/bande_annonce.json` ; tournage `tools/boutique_bande_annonce.sh`, montage `tools/boutique_montage.py` ; CI manuelle `bande_annonce` (+ `bande_annonce_publier` pour commiter les vidéos ; sinon seulement les planches de relecture `docs/boutique/bande_annonce/revue/`). **[D]** : musique `capitale_jour` (palais du royaume), cartons de 3,2 s, fondus de 0,5 s, manette tactile visible comme dans le jeu. La carte du royaume n'y est pas : son panneau reste sobre (voir « Reportés »). Musique non écoutée (aucun son ici), niveau mesuré seulement.

## Points à vérifier avant publication

- « Aucune publicité » : conforme à la vision (achat unique), à garder vrai.
- « Trois niveaux de graphismes », « mode photo », « manette » : présents dans `docs/tech/` ; à revalider sur la version publiée.
- Noms de régions en anglais : Monts voilés = Veiled Mountains, Hautes Terres = Highlands, Grand Fleuve = Great River, forêt des Racines = Root Forest (glossaire de `data/i18n/en/` à suivre si la boutique doit citer les mêmes noms que le jeu).
- Le 2D (seconde appli) n'est pas mentionné : c'est une version à part, hors de cette fiche.
