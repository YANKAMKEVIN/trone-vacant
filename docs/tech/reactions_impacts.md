# Réactions directionnelles aux impacts

Le haut du corps des humains reçoit maintenant le choc loin de sa source : flexion répartie
sur les trois os de colonne, petite torsion sur un coup latéral, rotation du cou et de la tête.
La racine, les hanches et les jambes ne se déplacent pas. Le clip joué continue : une riposte
ne remplace plus l’attaque en cours par le clip complet `coup_recu`, ni sa prise à deux mains.
Les armes restent attachées aux mains. Une rafale repart de la déformation courante ; elle
ne cumule pas les angles sans limite. Une chute ou une victoire désactive la couche.

`BattleHitReaction` est un correcteur de squelette, placé avant les tissus et limité à cinq
os. Inactif hors impact. Les bêtes, objets et figures peintes gardent leur réaction existante.
Les dégâts et fenêtres de timing ne changent pas. L’événement `degats` porte maintenant la
clé `source` quand il a un attaquant, y compris les contres ; une brûlure sans attaquant ne
reçoit pas de source fictive. Les contacts actifs et les échecs de défense transmettent aussi
la vraie origine au correcteur, avant le bilan des dégâts. Sans origine, recul du porteur.

Réglages [D] : `data/battle/ressenti.json`, section `corps`. Coup : flexion 12°, torsion 5°,
absorption 0,055 s, retenue 0,025 s, reprise 0,28 s. Critique connu au déclenchement : 21°/9°,
0,07 + 0,045 + 0,4 s. Les contacts offensifs avant résolution logique restent des coups
ordinaires : pas de critique anticipé à tort. Un retour amorti très léger accompagne la
reprise, puis la couche se coupe. Les durées suivent la vitesse du combat. Mouvements réduits :
35 % des angles, sans translation ni secousse de la racine pour ces humains.

Validation : direction réelle de la tête sur Kamé enfant et adulte, terrain tourné et
translaté ; pieds et racine stables, clip et prise de lance conservés, rafale raccordée,
chute prioritaire, récupération et mouvements réduits. Tests locaux uniquement headless et
audio Dummy : 2 024 tests / 143 394 assertions passent, dont 33 tests ciblés / 4 856 assertions.
`tools/capture/capture_impacts.gd` vérifie huit cas ; sa version rendue et son
film sont produits sous Xvfb en CI, puis encodés sans piste audio. Les sources des images
sont les vrais modèles du dépôt, sans nouvel asset ni animation externe.

Limites : direction depuis le centre du lanceur, pas depuis une collision localisée de lame ;
pas de simulation physique ni de ragdoll. Les réactions des bêtes ne sont pas refaites dans ce
lot. Coût sur S21 non mesuré, aucune validation téléphone pendant ce chantier.
