# C7 — nouveau témoin continu pour la revue

Source `e0e0df08`, 12 348 fichiers non documentaires figés sans dérive. Reprise de la vraie fin QA C6 sur e0e, issue de la chaîne C5→C6→C7. Aucun état de debug construit pour cette traversée. Profil isolé, fenêtre minimisée dès création, Dummy, volume système intact.

**488,136 s réelles / 4 496,4 s simulées**, 81 repères, **35 976 images** enregistrées à 8 Hz, moteur à 24 Hz, vitesse 1. Code zéro et journal propre. [Exécution](execution.json), [journal](film.log), [session](session.json), [recorder](capture.json). Admission fonctionnelle par `check_session.py` réussie : la revue artistique reste distincte. Sauvegarde finale identique à la chaîne headless hors temps −17,503333 s : [différence](differences-vs-headless.json).

## Première revue — arrivée / Abena / Kalla

Extrait absolu 270–410 s revu toutes les dix secondes : menace de Bilé, retour au groupe, échange avec Abena, demande de l'apprenti, départ aux mines et premier combat. Cette grille ne permet ni de valider la gifle entre ses échantillons, ni d'inférer la fluidité à 8 Hz.

Trois défauts visibles refusés :

1. [Kamé sur le foyer](abena-foyer.jpg), à l'arrivée du soir. La redirection régionale lui donne `[10,9]`, dans le vrai collider du foyer `[9.5,9]`. Ce n'est pas un défaut d'image basse cadence.
2. [La réplique de l'apprenti filme Kamé](apprenti-cadre-kame.jpg) : aucun acteur `apprenti` n'est posé pour `ch7.etape=soir`. Son corps existe pourtant lors de l'arrivée et au serment.
3. [Ouverture de Kalla obstruée](kalla-masque.jpg) : un wagon domine le plan large, le mineur reste marginal.

L'éclairage chaud et la silhouette industrielle caractérisent mieux cette province que Mbanda. En revanche, la lame / le chiffon d'Abena sont encore décrits sans geste visible ; l'apprenti ne cache pas sa main, la première ouverture est trop distante et les figurants peuvent distraire. Ne pas transformer la réussite du parcours en note artistique.

Première correction en cours : arrivée hors du foyer, apprenti présent le soir et cadrage des vrais interlocuteurs. Le reste du film attend une revue plus dense, notamment coup de Bilé, main soignée, forge, registre et serment. Aucun 18/20.

## Deuxième fenêtre revue — retour à la forge

Extrait absolu 2 545–2 645 s, revu à 0 / 10 / 20 / 30 / 40 / 50 / 60 / 70 / 80 / 90 s  : fin du combat de crête, main soulagée, soufflet, lame finie et débat du quota. Le premier plan de soin filme encore Kamé : le même défaut d'acteur absent existe aussi pendant `ch7.etape=forge`. Soufflet et lame sont décrits sans objet manipulé, le quota reste un échange statique. Correction du corps de l'apprenti au retour et de son humeur blessée préparée séparément ; les contacts du soin et de la forge restent à réaliser. Cette grille complète la fenêtre par échantillonnage, sans valider chaque mouvement. À 80 s, le convoyeur est lui aussi décrit hors champ ; à 90 s, l'enquête des sacs reprend.

## Troisième fenêtre — Colosse, registre et serment

Extrait absolu 4 395–4 497 s revu toutes les dix secondes : fin de combat, victoire, Colosse incliné devant la clé, Bilé retenu par ses témoins, puis retour à Sombe. Ces deux mises en scène de fin de combat existent et sont à préserver ; leurs contacts nécessitent une grille plus dense avant validation fine. À Sombe, les échantillons de la déclaration sur le registre, du marteau du Doyen et de la corde d'Abena restent des conversations : aucun de ces objets / gestes n'est lisible dans les plans examinés. Le gibet reste hors de l'action au moment de la réplique. La formation de compagnons encombre les arrière-plans et les regards ne font pas sentir la gravité de la scène. La fin de chapitre réussit fonctionnellement, mais l'émotion reste surtout écrite.
