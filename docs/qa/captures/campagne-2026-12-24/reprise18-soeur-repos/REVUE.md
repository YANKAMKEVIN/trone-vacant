# Sœur de Kossa — repos avant / après guérison

Source livrée : `28828f8c` (candidat testé strictement identique aux quatre fichiers du commit).

La sœur décrite par le villageois possède désormais un corps au repos, distinct de celui de son frère, et un couchage persistant. Le rôle emploie le modèle adulte existant Coumba sans modifier l’identité du personnage nommé : le texte ne donne pas d’âge à la patiente. Aucun recrutement, compteur, récompense ou règle du récit ajouté.

Le modèle reste couché après le soin ; seuls les yeux s’ouvrent. Les drapeaux existants reconstruisent le même état au rechargement. Le tableau cède correctement son corps / accessoires au récit et disparaît au départ de Kossa ; collision basse, un seul JeuCorps.

## Vérification

- **11 tests / 194 assertions**, 2 scripts, **9,706 s**, journal final propre : [tests](tests.log). Sauvegarde/rechargement, transmission au récit, retrait, non-duplication, préservation de l’équipe / drapeaux et régression du fils.
- Contrôle sur la peau réelle : appui de tête à moins de 6 mm du coussin, aucune traversée d’arêtes dans les deux sens, avant et après guérison. Le banc de calibrage mesure environ 0,6 mm ; ce chiffre n’est pas une garantie sur tout le corps.
- **14 015 fichiers figés**, aucune dérive pendant tests et capture ; base `84b6e22a` + [candidat explicite](candidat.json).
- Capture native **960×540**, 120 images / 5 s à simulation imposée 24 images/s : [fièvre](repos-fievre.jpg), [après guérison](repos-gueri.jpg), [états](scene.json). Fenêtre minimisée dès création, audio Dummy, profil isolé. [Exécution](capture-source.json), [journal](capture.log).

## Critique et suite

Ce lot livre le repos, **pas encore le soin joué**. La tisane et les mains sur le front restent en prototype. Le frère tourne encore le dos en exploration : la scène doit le réorienter vers sa sœur / Sika. Les poses, mains au repos, matières et le réveil restent sobres et génériques. La différence d’ouverture des yeux est discrète à ce cadrage ; le futur plan rapproché doit la rendre lisible.

Un premier banc avait des noms de méthodes mal adaptés, puis un type d’arbre de triangles erroné. Ces défauts du conducteur ont été corrigés avant la validation figée ; aucun résultat vert avec script ignoré n’est compté. Ces captures construites ne remplacent ni un parcours continu, ni une validation humaine de fluidité, ni un téléphone. Aucun 18/20 automatique.
