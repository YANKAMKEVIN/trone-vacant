# C9 — chute de Pa Eboa sur la berge

## Portée livrée

Source jeu `a36d716ee2711f61c0e3579e80f37d3a95e9f944`, même branche et PR #431, sans fusion. La chute entière joue avant le dernier tableau : le clip de 2,73 s était auparavant interrompu à 1,96 s. La vitesse locale 1,13 permet sa fin naturelle. Le support de peau est opt-in, sans étirement du squelette. Un palétuvier et son collider assorti sont retirés ; une seule clairière d’herbes dégage la berge. Le générateur possède la même correction locale idempotente, sans régénération globale.

## Vérifications réellement exécutées

- Commit figé : **24 tests / 270 assertions**, 6 scripts, **20,017 s moteur / 24,629 s réelles**, headless et audio Dummy. [Résultat](fleuve-bank-a36.json), [journal](fleuve-bank-a36.log). Premier lancement refusé : hook de fermeture QA absent, avant les tests ; [journal conservé](fleuve-bank-a36-conducteur-refuse.log). Hook rétabli dans la copie isolée uniquement.
- Candidat final identique aux cinq fichiers de jeu committés : **24 / 270** en haut et en moyen. Les deux qualités utilisent ici le même GLB de Sekou. Mesure des vrais maillages torse/tête sur 21 temps, et contrôles passage rapide / mouvements réduits / reprise. [Correspondance des fichiers](candidat-final/correspondance-commit.json).
- Contrôles partagés antérieurs au dernier réglage caméra/vitesse : **45 tests / 1 199 assertions**, quatre avertissements numériques GUT connus, aucune erreur moteur. Ne pas les présenter comme une seconde exécution sur a36.
- Deux tests Python du dégagement local réussis. Générateur complet non exécuté : numpy indisponible ; pas de régénération non contrôlée des décors existants.
- Parcours C9 natif complet sur a36 : **254,147 s réelles**, 12 370 sources sans dérive, audio Dummy, fenêtre minimisée dès sa création, journal propre. Départ : vraie fin QA C8 paix a897. Sauvegarde finale **identique octet par octet** à celle du parcours 19c, déjà reconstruite v8 ; aucune modification des conséquences ni statistiques. [Exécution](continuite-a36/execution.json), [comparaison](continuite-a36/comparaison-sauvegardes.json).

## Preuves visuelles et refus

[Film rive, aveu et funérailles](continuite-a36/rive-aveu-funerailles.mp4) : 143 s, 572 images à 4 Hz, sans piste audio. Tout C9 est rendu ; seules ces trois scènes sont enregistrées, après le vrai combat. Le film concatène ces segments : ce n’est pas un film sans coupe de toute la traversée. [Bornes exactes](continuite-a36/capture.json). À 20–25 s, chute et tableau final dégagés ; à 30 s, raccord vers Ekwalla. Revue échantillonnée 0–30 s tous les 5 s, puis 65, 80, 95, 110, 125 et 140 s. Les films ciblés finaux à 24 Hz, 1170/960, ont aussi été relus aux moments critiques ; voir `candidat-final/`. Aucune déduction de fluidité réelle depuis le film à 4 Hz.

Les essais de correction constante du sol à 0,12 puis 0,16 m ont échoué sur des sommets de peau intermédiaires et sont refusés. La première correction de support passait les contacts mais sautait encore la fin du clip : le test ajouté échouait **269/270**, avant réglage final. Les dossiers `avant/` et `candidat/` gardent ces états, distincts du `candidat-final/`. La collecte des 31 points de support n’est pas une validation indépendante : celle-ci vient des maillages entiers testés et de la revue native.

## Critique restante

La chute et son cadre sont corrigés ; la scène entière n’est pas aboutie. La main de Pa Eboa pousse encore dans le vide, la coque demeure immobile, la perche change de pose sans chute physique suivie, la lance de Modou ne produit pas encore un contact convaincant, et les mains d’Ekwalla ratent la hampe. Le film continu confirme aussi la pirogue funéraire absente et Étondè debout malgré le texte. Prochains lots : coque / mains / pagaie, puis funérailles et gestes relationnels. Aucun 18/20 automatique.
