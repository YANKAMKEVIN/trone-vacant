# C8 — traversée native, revue initiale indépendante

Source **c3be731314b04c6d22530b43421993f32cf43564**, 12 352 fichiers figés, aucune dérive. Vraie fin QA C7 c3b (SHA `35f7321397f35b164427ee990a6c7d15cc191a43b242acadae093a838235fec6`), profil isolé, fenêtre minimisée dès création, Dummy. Aucun volume système changé.

## Fonctionnement

**340,098 s réelles / 3 304,133 s simulées**, **76 repères**, bot et session terminés, aucun problème signalé ni erreur / avertissement moteur. [Exécution](execution.json), [journal](film.log), [session](session.json). L'enveloppe de sauvegarde est **strictement identique au contrôle headless c3b**, temps compris : [comparaison](comparaison.json), [sauvegarde](chapitre8_region-save.json), [reconstruction du fichier identique](../reprise18-controle-c3b-ch8/reconstruction.json). Route du bois uniquement ; aucune validation nouvelle de la clairière.

## Ce qui a vraiment été regardé

Le parcours entier est joué et rendu à 8 Hz ; seuls les moments pendant un runner `ch8_*` et une courte queue sont enregistrés : **11 437 images / 1 429,625 s**. Les déplacements hors de ces fenêtres ne sont pas dans le film. [Ledger](capture.json), [empreinte du film local et débuts exacts des extraits](film-source.json), [conducteur](conducteur.py.txt). Les timecodes ci-dessous sont ceux du film filtré, pas ceux de toute la partie. Cadence fixe / capture à 8 Hz : aucune déduction de fluidité humaine ou mobile.

Vue initiale 0 / 20 / 40 / 60 / 80 / 100 / 120 s ; soin 105 / 110 / 115 s. Revue large 140 / 260 / 380 / 500 / 620 / 740 / 860 / 980 / 1100 / 1220 / 1340 s ; camp 300 / 340 / 380 / 420 s ; Zoa 1040 / 1060 / 1080 / 1100 s ; retour et départ 1390 / 1400 / 1410 / 1420 s. C'est une revue initiale, pas l'examen exhaustif de chaque mouvement du film.

- [Ekok avant correction](ekok-avant.mp4) : mère, enfant et Sika présents, mais la mère tourne le dos à l'échange ; le soin est décrit sur un plan de Sika seule, enfant hors champ. Le geste physique manque.
- [Camp avant correction](camp-avant.mp4) : Kassoum a déjà des prises interprétées, à conserver. Le piroguier parle alors que le plan filme Sika ; recherche de distribution confirmant l'absence de corps régional pour ce locuteur. Les blessés sont aussi soignés dans le texte sans geste joué. Le carton annonce la nuit, sans contraste nocturne convaincant dans les plans relus.
- [Zoa avant correction](zoa-avant.mp4) : Bakary arrive avec ses deux hommes, les plans existent et doivent être préservés. La densité du feuillage et les totems gênent parfois les silhouettes. Aucun constat exhaustif du contact de l'arrestation sur ces seuls échantillons.
- [Bakary avant correction](bakary-avant.mp4) : les répliques sont lisibles mais le corps du général, sa tenue et son visage très juvénile ne portent pas suffisamment l'autorité / la stature annoncées. Le profil utilise bien son asset `bakary.glb` ; pas de remplacement arbitraire par un autre personnage.

## Ordre de travail

1. Soin de l'enfant : approche, appuis, contacts, mère attentive, caméra dégagée et raccord au vrai panneau. [Vrai point de reprise](enfant-entree-save.json) conservé avant le soin ; aucun art livré déclaré abouti sur des mesures seules.
2. Donner un corps au piroguier pendant sa scène, contrôler cadrage / départ / reprise sans recrutement ni récompense ajoutés.
3. Revoir les blessés du camp et la cohérence du passage à la nuit, puis les contacts de l'arrestation.
Le dernier échange de Mâ Ekobo garde un pilier très proche du visage ; cadrage à reprendre. Le retour à Ekok puis le carton vers le fleuve sont fonctionnels.

4. Demande artistique séparée pour Bakary et les manques matériels de son apparition montée ; préserver identité et récit.

Aucune note 18/20 automatique. Les prototypes suivants restent hors du jeu livré tant que les contacts et les raccords ne sont pas revus.
