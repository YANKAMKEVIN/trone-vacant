# Garde-fous QA — profil avant autoload et erreurs de rendu

Le test reproduisant `ERROR: timeout waiting for fence` était rouge avant correction : le vérificateur acceptait le film après un succès du bot. Il le refuse maintenant, avec le même jeu de balises moteur / QA que `reference_audit`. Six tests du vérificateur passent, dont la conservation d’un résultat fonctionnel avec un simple avertissement de fermeture. Les vrais journaux C4 `c3a837ac` et C5 `fdc42833` ont été contrôlés : C4 accepté, film C5 refusé.

Trois tests du lanceur de compilation vérifient que l’override isolé existe avant le processus, que Dummy / headless sont imposés, qu’une erreur avec sortie 0 est refusée, et qu’une configuration d’un autre travail reste intacte. Smoke test réel sur le probe facial : compilation réussie sous profil isolé. Les 15 régressions Python des audits existants passent aussi, soit **24 tests Python** sur ce lot.

[Consigne et incident d’isolation](../../../../tech/qa-profils-captures.md). Le contrôle non isolé a été exclu et signalé, sans prétendre avoir prouvé l’absence d’écriture par une relecture du fichier personnel. Aucun son ni volume système modifié. Ce lot renforce le banc ; il n’augmente pas une note artistique du jeu.
