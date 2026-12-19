# Référence jouable — session de découverte

Lot du 17 décembre 2026, branche `codex/kame-garde-approche`, PR #339 sans fusion.
Ce dossier rassemble le parcours existant et sa réception. Il ne prétend pas ajouter
une demi-heure de récit neuf ni avoir fait jouer des personnes.

## Deux sessions distinctes

**Découverte :** nouvelle partie 2D, français ou anglais, pendant 20 à 30 minutes réelles.
Ne pas accélérer les dialogues, ne pas guider vers un combat, ne pas charger une sauvegarde
avancée. Arrêter au temps choisi même si le prologue n'est pas fini. Conserver le point atteint.
La durée du prologue et des étapes suivantes n'est pas encore mesurée chez des joueurs.

Le parcours disponible suit : appartements de l'Aube → grande cour → salle du trône →
couloir des servantes → jardins et soldats de la porte → forêt et séparation →
sentier des Brumes → refuge → lance du père et cour d'armes.
Le chapitre 1 mène ensuite à la désobéissance, l'aveu, le Cercle et l'épreuve de la brume.
Les jumeaux ont douze ans ; le saut de sept ans arrive à la fin de ce chapitre.

**Combat préparé :** seulement après la découverte. Dans la version 2D :
Réglages → onglet Jeu → Terrain d’entraînement → S’entraîner.
Jouer « Trois usages de la lance », puis « Le conduit détourné ». Demander au joueur
ce qu'il comprend avant de lui expliquer les règles. Cette session ne mesure pas
l'apprentissage naturel du prologue et n'en change pas les déblocages.

## Ce que l'on observe

| Moment atteint | Question à documenter sans souffler la réponse |
|---|---|
| Première commande | Sait-il se déplacer et interagir ? |
| Couloir / forêt | Lit-il la cachette, le danger et le chemin ? |
| Premier combat | Identifie-t-il l'acteur, la cible, le menu à droite et le contact ? |
| Séparation | Peut-il raconter ce qui vient d'arriver et ce qu'il veut faire ? |
| Refuge | Trouve-t-il repos et sauvegarde ; la reprise conserve-t-elle sa situation ? |
| Lance / apprentissage | Comprend-il pourquoi une défaite d'entraînement continue l'histoire ? |
| Aveu, si atteint | A-t-il perçu une conséquence à son comportement ? |
| Exercice de lance | Distingue-t-il économie d'énergie, défense et cibles voisines ? |
| Porte-conduit | Repère-t-il cible, charge, interruption possible et tour de purge ? |

## Figer une version

Avant la première session humaine : remplir le SHA exact, le numéro du run CI, le nom
et l'empreinte du build dans `sessions.csv`. Une modification jouable implique un nouvel
identifiant de build. Ne pas mélanger les résultats de plusieurs builds sous une moyenne.
Les captures natives vérifient le rendu ; les bots vérifient un parcours automatisé.
Aucun de ces contrôles ne constitue un avis de joueur ou une note sur vingt.

Les essais de ce chantier restent sans fenêtre locale et avec pilote audio Dummy.
Les vidéos de preuve doivent avoir zéro piste audio. Aucune invitation envoyée et aucun
test sur téléphone réalisé. Le protocole complet reste dans
[`../essai-reference-2d-3d.md`](../essai-reference-2d-3d.md).

## Critères de sortie

- CI verte et rendu natif relu sur le SHA livré ; indiquer tout contrôle encore en cours.
- Aucun blocage ouvert sur le parcours automatisé retenu.
- Captures de jour, nuit, vitesse ×2 et parade ; silhouettes, pieds et menu lisibles.
- Sessions humaines consignées séparément, durée et étapes réellement atteintes relevées.
- Les trois défauts les plus fréquents déterminent le lot suivant ; aucune note 18/20 automatique.
