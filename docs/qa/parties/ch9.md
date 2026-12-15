# QA chapitre 9 (Grand Fleuve, crue : Itôndo, la Mangrove, les Îles basses, le Gué des hippopotames, l'île aux Palétuviers, le Campement des sauniers, les Vannes) : relecture des captures du parcours automatique

Source : `build/qa/chapitre9/` (66 PNG + `journal.txt` : ≈ 17 écrans vides de 3 Ko = rideau de transition, non jugés ; ≈ 49 images utiles). 46 images ouvertes : lieux 005, 008, 021, 031, 043, 051, 054 ; vues d'exploration/« dialogue » 004, 006, 007, 020, 030, 042, 044, 045, 050, 052, 053 ; combats 001, 003, 010, 011, 013, 014, 016, 017, 018, 019, 023, 024, 025, 027, 028, 029, 033, 034, 035, 037, 039, 040, 041, 048, 056, 057, 059 ; vraie boîte de dialogue : 049 seule. Les noms de fichier « dialogue » sont presque tous des vues d'exploration sans boîte. Combats jugés sans les défenses (IA). Le masque bleu nuit à liseré orange de 045 est le rideau d'encre : pas un défaut.

## Bloquant

1. **Planche manquante : « Nuée de moustiques » = silhouette bleu nuit neutre (poteau à tête ronde).** 003 (A, B, C : trois poteaux, B et C sous le bouton PARADE/ESQUIVE), 013 (une nuée à x≈835, y≈335-415), 037 (« Nuée de moustiques B », x≈1065, y≈335-415). Aucun insecte peint. Fichiers probables : `assets/deux_d/` (planche « nuee_moustiques »), `data/deux_d/` (ennemis du chapitre 9). Ennemi illisible : à corriger avant livraison.

## Majeur

1. **Tous les humains hostiles partagent le même corps** (tunique rouge à bandoulière, lance) : « Harponneur de la Lance » (010, 011, 013), « Archer de la Lance A/B » (013, 014, 056-059), « Garde de Modou » (048, 056, 059). Un archer tient une lance ; seul Modou (048) est distinct. Idem ch8 (Majeur 1). Fichier : planches ennemis humains.
2. **Ennemi de droite caché ou coupé par PARADE/ESQUIVE** : 003 (nuées B et C), 016 (crocodiles sous PARADE), 017 (crocodile sous PARADE), 027 (grand crocodile et plaque sous les boutons). Idem ch5/ch7/ch8 (« déjà corrigé » : à confirmer).
3. **Plaques de nom éloignées des ennemis et en escalier** : 010 (plaques à y≈135-160 pour des têtes à y≈210-240), 013 (4 plaques en marches, une collée sur la nuée), 016 (plaque « Hippopotame furieux » à x≈815-935, bien au-dessus et à droite du corps ; « Crocodile A/B » flottent loin de leurs bêtes), 023 (plaque « Crocodile C » à x≈1005-1125, y≈220 pour un crocodile à y≈400), 027/029 (« Le Grand Crocodile d… » tronquée, loin de l'animal). Idem ch8 (Majeur 3).
4. **Crocodiles minuscules** (001, 003-025 : ≈ 100 px de long, ≈ 25 px de haut, contre ≈ 220 px pour un héros ; 001, 018, 023, 024) : à peine visibles, plaques disproportionnées. Le « Grand Crocodile » (027-029) est correct. Taille d'ennemi incohérente d'un animal à l'autre (hippopotame énorme en 016/034). Fichier : échelle des planches « crocodile ».
5. **Éclats noirs parasites dans l'arène** : petit triangle/éclat noir posé au sol à x≈278, y≈320-400 devant Tidiane, présent de 037 à 059 (039 : deux éclats ; 048-059 : un seul) ; 017 : disque noir plein x≈475, y≈290 plus trois éclats noirs entre les alliés (x≈210-285, y≈300-400). Ressemble à des restes de projectile ou de planche d'arme (lance de Pa Eboa/Ekwalla ?). À vérifier ; fichiers probables : planche d'attaque de Tidiane ou de Pa Eboa, effets `data/deux_d/` de contre-attaque.
6. **Crue peu ou pas visible** : 030 (« Le gué. La crue monte. ») mais 031 et tous les combats de gué (033-041) montrent un sol sec et sablonneux, un gué à pierres bien dégagées et un petit bassin de boue ; les Îles basses (021) ont de l'eau mais pas de montée visible entre captures ; les Vannes (053/054) montrent une cascade, pas de crue. La mécanique « crue » (annoncée par 007 : « Si l'eau monte, tu recules d'un pas ») n'a aucune marque visuelle (niveau d'eau, flaque qui avance, état de terrain). À vérifier : intentionnel ou voile non appliqué. Fichier : `data/climat/` (grand_fleuve), `data/deux_d/ambiances/gue_hippopotames.json`.

## Mineur

1. **Zones rouges de vision visibles** : 053, 054 (Les Vannes : grand triangle/éclat rouge translucide autour de la tête de colonne, x≈460-790, y≈20-200 ; en plus un rectangle d'eau plus clair à bord net x>815, y≈170 : bord de calque d'écume visible). Idem ch8.
2. **Plaque « Garde de Modou » et plaque de l'Archer en escalier et collées au bord** (056 : « Archer de la Lance B » x≈980-1105 y≈200 coupée par le bord droit ; 059 : « Harponneur de la Lan… » tronquée, x≈1040-1165). Idem.
3. **Texte de narration attribué au buste de Kamé** : 049 (seule vraie boîte : buste de Kamé à gauche, nom « Kamé », texte « (Au campement de… » en cours de frappe). Le texte entre parenthèses est une didascalie du narrateur, pas une réplique de Kamé ; l'autre côté du journal montre la même chose en 004 (« (Au bout du marché, Sahko… »). Boîte : buste lisible, regard vers la droite, héros à gauche non gênés, boîte haute ≈ 130 px, scène encore visible : mise en scène correcte, à part l'attribution.
4. **Incohérence jour/nuit** : 045 et 048 sont de nuit (île aux Palétuviers, rideau puis combat nocturne), mais 050-052 (Campement des sauniers) sont en plein jour orangé alors que le journal parle de « ce soir » (050) et de « de nuit, sans lanterne » (053, Vannes en jour bleu). 056-059 (Vannes) sont au crépuscule. La suite jour → nuit → jour → crépuscule n'est pas annoncée. À vérifier : moment réglé par lieu.
5. **Personnages minuscules en exploration** (004-008, 020, 021, 031, 043, 050-054 : trois sprites de ≈ 60-90 px, 1/6 de la hauteur d'écran) et colonne verticale superposée (corps qui se recouvrent, 005, 007, 021, 031, 043). 053/054 : seule la tête de colonne est lisible. Idem ch5/ch8.
6. **Barre noire en bas sur l'exploration** : 004 (≈ 50 px noirs sous l'image, y>487) ; barres de cinématique irrégulières (005, 006 sans barre). Idem ch8 (Mineur 3). Vérifier qu'elles disparaissent en fin de scène.
7. **Titre de lieu peu lisible** : « ITÔNDO » blanc fin sur planches claires (004, 005), « LA MANGROVE » sur feuillage (007, 008), « LE CAMPEMENT DES SAUNIERS » sur sel et pierres (050-052), sous-titre « Le Grand Fleuve » ≈ 10 px illisible. Idem ch5/ch8.
8. **Étincelles et « PARFAIT ! » trop fournis ou flous en combat** : 033 (≈ 40 étincelles sur les hippopotames), 039, 056 (≈ 30), 019 ; « PARFAIT ! » et « CONTRE-ATTAQUE » en blanc transparent sur le ponton (013, 017). Idem ch8 (Mineur 6/7).
9. **Frise d'ordre de tour et boutons PARADE/ESQUIVE à opacité variable** (013, 014, 016, 017 : PARADE à ≈ 30 %) : probablement animation. Idem ch7/ch8.
10. **Rangs d'ennemis en file, mêmes poses (effet clones)** : 010/011 (deux harponneurs identiques), 056/059 (trois gardes alignés), 034 (deux hippopotames collés, un cache à moitié l'autre), 023/024 (trois crocodiles en file). Idem ch8 (Majeur 4).
11. **Hippopotame rouge brique en 037** (teinte rouge pleine) : peut être l'état « furie » ; à vérifier, rien ne l'explique à l'écran.
12. **Lieux sans vie** : Îles basses (021, 020), Gué (031), Campement des sauniers (050-052), Les Vannes (053-054) : aucun PNJ, tas de sel ou activité visibles en dehors du groupe ; la fumée/lucioles légères sont présentes. 005 Itôndo : 4 PNJ minuscules (dont un sans visage lisible) sur un grand marché. À vérifier : `data/deux_d/lieux/*.json` (PNJ placés).
13. **Journal vs captures** : `journal.txt` annonce 042 « dialogue » alors que 042-044 sont le fondu vers la nuit d'Itôndo (pas de boîte) ; les dialogues jugés se limitent à 049.

## Ce qui est bien

- **Aucun contour ou liseré blanc** autour des personnages ni des ennemis peints (humains, hippopotames, silure, crocodiles) ; aucun héros coupé.
- **Fonds de combat superbes et cohérents avec le lieu** : ponton et mangrove verte (010-019), village de pêcheurs sur pilotis avec marigot (023-029), gué doré aux pierres plates et baobab (033-041), mangrove de nuit aux lucioles (048), vannes en pierre et cascades au crépuscule (056-059).
- **Lieux très soignés** : Itôndo (marché sur pilotis, filets, pirogues, tissus, reflets animés), La Mangrove, Les Îles basses (nénuphars, roseaux), Le Campement des sauniers (carrés de sel, pierres, eau animée) et Les Vannes (cascade, vannes en bois).
- **Bestiaire grand format réussi** : hippopotame (016, 033-034), Grand Crocodile (027-029), Grand Silure (039-041) bien peints et lisibles.
- **Interface de combat nette** : cartes Kamé/Tidiane/Nafi/Abena (puis Pa Eboa et Ekwalla) PV/énergie lisibles, états (Ralenti, Paralysie, Bouclier), objectif « REJOINDRE LES PIROGUES 1/3 » (048), jauge « TIENT SA PLACE DANS LE GUÉ » (037) ; transitions par rideau sobres (042-045).
- **Boîte de dialogue (049) correcte** : buste net, nom en cartouche, texte lisible, scène visible au-dessus.

## Résumé

1. Un bloquant : la « Nuée de moustiques » est une silhouette bleu nuit neutre (003, 013, 037), planche ennemie manquante.
2. Majeurs : humains hostiles tous identiques, ennemi de droite masqué par PARADE/ESQUIVE, plaques en escalier loin des corps, crocodiles minuscules, éclats noirs parasites dans l'arène (037-059, 017) à vérifier, crue invisible.
3. Mineurs : zones rouges et bord de calque aux Vannes, jour/nuit incohérent (sauniers en plein jour alors que c'est « ce soir »), sprites minuscules en colonne, barre noire, titres peu lisibles, particules denses, lieux sans vie.
4. Aucun contour blanc ; fonds de combat et lieux superbes (Itôndo, Gué, Vannes) ; bestiaire de rivière très réussi.
5. Une seule vraie boîte de dialogue (049) : correcte, mais didascalie attribuée au buste de Kamé.
6. À vérifier côté code : planche « nuee_moustiques », échelle des crocodiles, éclats noirs d'arène, marque visuelle de la crue.
