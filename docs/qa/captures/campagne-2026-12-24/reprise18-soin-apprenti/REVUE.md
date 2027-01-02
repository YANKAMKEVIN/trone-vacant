# Soin de l'apprenti — deux appuis réels sur l'herbe

Source **`c3be731314b04c6d22530b43421993f32cf43564`**, 12 352 fichiers non documentaires figés sans dérive. Même branche `codex/kelenga-arrivee-tribut`, aucune fusion. [Sources](sources.json).

## Ce qui change pour le joueur

L'apprenti présente l'herbe dans sa paume. Abena se tourne avant de rejoindre son côté libre, approche la main par-dessus, presse les feuilles avec l'index et le majeur puis se retire. Le regard rejoint ensuite le visage de l'enfant. L'insert garde les deux appuis visibles sans panneau ; la réplique « Ça… ça ne brûle plus. » revient avec le vrai panneau, sans redire une action déjà montrée. Le texte complet reste dans l'historique ; 2D, passage rapide et mouvements réduits conservent la didascalie.

La simplification à deux doigts évite les traversées du pouce et des derniers doigts qu'une simple convergence des centres de paume ne détectait pas. Les pulpes sont les barycentres de vrais triangles avec leurs liaisons de peau, pas des positions d'os approximées. [Origine](pulpes-origine.json), [contrat technique](../../../../tech/soin-apprenti.md).

## Preuves ciblées

[Film complet de la forge, 42,208 s, 24 images/s, sans audio](soin-complet-c3b.mp4). Deux captures natives 1170×540 / 960×540, **1 013 images chacune**, **21,025 / 21,215 s réelles**, codes zéro et journaux finaux propres : [1170](execution-1170.json), [960](execution-960.json), [journaux 1170](natif-1170.log) / [960](natif-960.log). Profil QA isolé avant lancement, fenêtre minimisée dès création, pilote Dummy, volume système inchangé. Pas de validation sur téléphone.

Le départ utilise le véritable snapshot QA de la forge sur 28ab, avec l'herbe et les quatre membres obtenus dans le parcours. Le conducteur efface uniquement le repère de reprise en mémoire pour rejouer le début de **cette même scène** ; il ne rejoue pas les quêtes précédentes ni le voyage. Choix zéro par les vraies cartes avec confirmation ; scène canonique entièrement achevée et contrôle rendu. [Résultats 1170](resultat-1170.json) / [960](resultat-960.json), [conducteur](conducteur.py.txt).

Le premier essai c3b gardait quatre objets / une ressource à la fermeture : [journal refusé](essai-fermeture.log). Le conducteur final laisse son worker se terminer et se libérer avant que l'entrée SceneTree ferme Godot ; les deux derniers essais sont propres. Aucune correction de mémoire du jeu n'est revendiquée sur cette seule observation.

## Revue et limites

La vue générale est relue de 0 à 10 s toutes les 2 s ; l'approche des doigts de 3,5 à 4,25 s toutes les 0,25 s. Les images natives d'approche / pression / retrait / dialogue aux deux formats sont conservées. [Contact 1170](contact-1170.jpg), [retrait](retrait-1170.jpg), [dialogue 960](dialogue-960.jpg).

Les deux doigts atteignent les feuilles et les autres restent dégagés ; les regards suivent le geste puis l'interlocuteur. La scène est compréhensible sans sa didascalie. La texture des bras et gants d'Abena reste inégale, les expressions sont encore modestes, Nafi est peu engagée dans l'échange suivant et les éclairs du décor modifient la luminosité. L'herbe est stylisée. Le soufflet et la lame de Seydou restent des chantiers distincts. Aucun 18/20 automatique.

Le conducteur avance les longues répliques en 2,5 s environ : ce film sert au geste et au raccord, pas à une mesure de lecture humaine. La cadence fixe et le coût de capture ne permettent pas de conclure au débit réel du jeu sur appareil.

## Tests et conséquences

**71 tests / 1 105 assertions**, 11 scripts, **68,275 s moteur / 73,411 s réelles**, source c3b sans dérive : [résultat](regressions.json), [journal](regressions.log). Aucun échec, aucune erreur moteur ni fuite de fermeture. Quatre avertissements GUT préexistants Float/Int dans les tests de sauvegarde sont distingués d'un journal sans avertissement.

Les tests contrôlent la peau des deux pulpes, leurs appuis sur les feuilles (**3,52 mm pour l'index / 0,53 mm pour le majeur** sur la pose mesurée), la portée des bras, les appuis au sol, l'absence de traversée détectée pendant le geste échantillonné à 8 Hz et aux points supplémentaires d'activation, l'absence d'herbe, les anciennes et nouvelles reprises, la 2D, les mouvements réduits et les récompenses différées. Les contacts Tamo / Ngono / Essomba / Mbanda et les transferts d'objets existants sont couverts par la même suite.

Le soin attribue toujours deux remèdes et 80 Cauris après la réplique. Le total de 200 Cauris dans le conducteur comprend aussi les 120 du soufflet. L'herbe est consommée, la main est finie et le choix de forge est conservé. Le contrôle headless 93b avait conservé toutes les conséquences, avec seulement +7,5 s de temps de jeu par rapport à 28ab.

## Traversée C7 et compatibilité 2D finales

Traversée native complète depuis la vraie fin QA C6 : **236,436 s réelles / 4 503,850 s simulées**, **81 repères**, source c3b sans dérive, journal propre. Sauvegarde enveloppée **strictement identique au témoin headless 93b, temps compris**, puis reconstruite dans Godot v8 : chapitre terminé, main soignée, lame acquise, soufflet rendu, choix lame fêlée et gibet décroché. [Exécution](continuite-c3b/execution.json), [session](continuite-c3b/session.json), [journal](continuite-c3b/film.log), [comparaison](continuite-c3b/comparaison.json), [reconstruction](continuite-c3b/reconstruction.json).

[Film de la forge dans le vrai parcours](continuite-c3b/forge-contexte.mp4) : **644 images / 80,5 s à 8 Hz**. Le reste du chapitre est joué et rendu mais n'est pas enregistré dans cet extrait. Début de capture moteur 61 283 ; raccord aux repères du parcours par `(image − 61283) / 24`. Le geste est relu à 0 / 2 / 4 / 6 / 8 / 10 s et les dialogues à 20 / 40 / 60 / 80 s ; fondu de sortie noir à 80 s. Appuis sur les feuilles et retrait confirmés en contexte ; le soufflet et le martelage restent décrits, pas encore joués. [Ledger](continuite-c3b/capture.json). Le premier essai continu avait une erreur de recorder à la fermeture et reste [refusé](continuite-essai-refuse/NOTE.md) ; l'arrêt du recorder avant libération du boot rend la relance propre, sans correction moteur revendiquée.

C7 2D complet avec rendu natif minimisé / Dummy : **36,614 s**, bot réussi, code zéro, aucune erreur ni avertissement, sources c3b sans dérive. [Exécution](2d-native-execution.json), [journal](2d-native.log). L'essai headless précédent atteint sa fin mais comporte 22 erreurs `material is null` dans le stockage du rendu Dummy et reste [non admis](2d-headless-refuse.json). La relance native est propre ; cela ne prouve pas à elle seule la cause complète des erreurs headless ni une nouvelle qualité artistique 2D.
