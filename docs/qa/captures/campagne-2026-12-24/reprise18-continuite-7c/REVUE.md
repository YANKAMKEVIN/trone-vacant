# C4 continu — contrôle du soin dans la campagne

Source **7ccec2d7**, depuis la vraie sauvegarde QA de fin C3 sur 1cb6938d (SHA-256 `56f1bc7a942981ebc13aeeb787ce309b4a084c72a6fc85bbbd03d00f8c52a06f`). Profil isolé, audio Dummy, fenêtre minimisée dès la création, aucun volume système modifié.

## Traversée complète, revue ciblée

C4 atteint sa fin puis les premières scènes des Savanes : **321,161 s réelles**, **93 repères**, aucune cinématique passée, 13 863 fichiers figés **sans dérive**. Le vérificateur de session valide progression, vitesses, repères et journal. Le rendu produit **19 536 images à 8 images/s**, simulation à 24 Hz : cette cadence ne permet pas de noter la fluidité réelle. Fermeture native : **7 textures GPU**, défaut déjà reproduit avant ce lot et non corrigé. [Exécution](execution.json), [session](session.json), [journal](film.log).

La sauvegarde finale est **identique à C6 hors `play_time`**, augmenté de **8,5 s**. Aucun autre champ ne diffère. L’enveloppe et GameState sont relus dans Godot : demi-clé conservée, Sika niveau 13 dans son équipe rangée, Kamé actif dans les Savanes. [Comparaison](comparaison-c6.json), [reconstruction](sauvegardes-reconstruites.json). La présence visuelle des témoins ne modifie pas les recrutements prévus par le scénario.

Le contrôle **2D natif** sur le même commit termine C4, relit **40 sauvegardes**, en **35,603 s réelles**, sans erreur de matériau ni de script et sans dérive des 13 863 fichiers. Fenêtre minimisée et audio Dummy ; rendus rares, pas de revue artistique 2D exhaustive ni de validation sur téléphone. [Rapport](2d-execution.json), [journal](2d-moteur.log). Les erreurs historiques du moteur Dummy sans rendu sont documentées séparément dans le lot mère de Kossa.

## Ce que montre réellement la revue

![Adjo est bien soignée dans le vrai parcours](c4-02160.jpg)
![La mère adulte reste lisible après l’ajout des compagnons](c4-02525.jpg)
![Ndèye est présente lorsque la mère est soignée en dernier](c4-02610.jpg)

Le conducteur soigne Adjo **avant** les deux autres malades. L’arrivée et le contact sont bien joués dans cet ordre réel ; retour à l’exploration, puis les quêtes suivantes continuent. La réplique de Ndèye intervient alors chez la mère, soignée en dernier : elle a maintenant son vrai corps. Le regard fin de la prise Adjo est garanti quand Adjo est la troisième malade ; les deux autres prises restent à créer pour obtenir une réaction aussi précise dans tous les ordres. Leurs effets narratifs restent identiques.

Le fils et la sœur malades restent absents de l’image, leurs soins seulement décrits : **défauts du jeu confirmés**, pas défauts du conducteur. La mère conserve le corps adulte corrigé ; les témoins ne masquent pas son dialogue. La protection de l’enfant sur la natte existe déjà au Rempart : ne pas la refaire en croyant l’enfant absent. Les deux images jointes montrent cette scène existante et son raccord.

![Protection existante au Rempart](c4-07390.jpg)
![Départ d’Aya encore raconté face à Sika](c4-10050.jpg)

Au tombeau, l’indice indigo et sa reprise par Aya restent décrits, sans objet ou départ lisible dans les images examinées. C’est le prochain manque de mise en scène après les deux autres malades. La revue de ce lot cible Kossa, la présence de l’enfant au Rempart et le tombeau ; **elle n’est pas une revue exhaustive de chacun des 19 536 photogrammes**. La traversée est complète, la validation artistique de toute la campagne reste ouverte. Aucune note 18/20 automatique.
