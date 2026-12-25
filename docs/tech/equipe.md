# L'équipe d'agents et la critique croisée

Kevin est le directeur créatif : la vision, le ressenti en main, le dernier mot sur l'image,
l'émotion et le son. Les agents de `.claude/agents/` tiennent les autres postes. Règle de
départ : **celui qui critique n'est jamais celui qui a fabriqué**, sinon il se note trop bien.

## Les postes

| Agent | Fabrique | Critique | Modèle [D] |
|---|---|---|---|
| `directeur-artistique` | rien (aucun droit d'écriture) | toute image : décors, personnages, lumière, scènes, gestes | Fable jusqu'au 28/12, puis Opus |
| `metteur-en-scene` | plans, placements, regards, humeurs, rythme des scènes | les gestes de l'animateur vus par la caméra ; les verdicts du DA | Sonnet |
| `animateur` | gestes, raccords, réactions, visages, bêtes | les plans du metteur en scène vus par les corps ; les verdicts du DA | Fable jusqu'au 28/12, puis Sonnet |
| `architecte-godot` | structure du code, plans techniques | le code | Opus |

Fable : exception de Kevin du 25/12, valable jusqu'au lundi 28/12, pour les deux postes qui y gagnent
le plus (l'œil du DA, le métier de l'animateur). Lundi, leurs fiches repassent à Opus et Sonnet.
Pour un chantier difficile, on force Opus à l'appel. Postes à ajouter ensuite, sur le même
modèle : game designer combat, QA, scénariste et traducteur, lumière et effets, son.

## Le circuit

La session qui mène le lot est le **chef d'orchestre** : un agent ne peut pas en appeler un
autre, c'est elle qui fait circuler les pièces.

1. **Intention.** Le fabricant écrit en une phrase ce que la scène, le geste ou l'image doit
   faire ressentir, puis fabrique et rend ses **pièces** : capture, planche avant/après, planche
   image par image, film court.
2. **Critique croisée.** Les deux autres postes sont lancés **en même temps, chacun de son côté**
   (aucun ne lit l'avis de l'autre), avec les pièces et l'intention seulement : ni le code, ni le
   récit que le fabricant fait de son travail. Chacun juge avec sa propre liste de contrôle.
3. **Réponse du fabricant.** Pour chaque défaut : **corrigé** (nouvelle pièce à l'appui) ou
   **contesté** (preuve à l'appui : document validé, budget, règle de jeu). Il ne peut pas
   ignorer une remarque.
4. **Second tour**, seulement sur ce qui a changé et sur ce qui est contesté. Les critiques
   lisent cette fois l'avis de l'autre et disent s'ils le suivent : c'est là que le DA peut se
   faire reprendre par l'animateur ou le metteur en scène, et l'inverse.
5. **Arbitrage.** Deux tours au plus. Ce qui reste en désaccord va à Kevin sous la forme d'une
   question courte : les deux avis, la pièce, et la recommandation du chef d'orchestre. Un
   désaccord de goût n'est jamais tranché par un agent.

Le travail part chez Kevin quand il n'a plus de défaut **bloquant**, que chaque critique le note
au moins **14/20**, et que les « à corriger » sont faits ou explicitement reportés.

## Format du verdict

```
Verdict : accepté | accepté avec corrections | refusé        Note : N/20
Pièces regardées : <fichiers>
Réussi, à ne pas casser : …
Défauts
- [bloquant] <où dans l'image ou à quel instant> — <ce qui ne va pas> — <règle, image cible ou
  document qui le prouve> — <une correction concrète>
- [à corriger] …
- [à noter] …
Pas vérifié : <ce que les pièces ne montrent pas : téléphone, son, mouvement réel…>
```

- **Bloquant** : on ne montre pas cela à Kevin (personnage provisoire, pied qui flotte, saut
  d'axe, visage masqué, peau grise, geste illisible).
- **À corriger** : à faire dans le lot, ou reporté par écrit dans `docs/etat-projet.md`.
- **À noter** : une idée d'amélioration, sans obligation.

Une remarque sans endroit précis, sans preuve ou sans correction proposée ne compte pas. Une
critique qui ne trouve rien à redire doit dire ce qu'elle a regardé et ce qu'elle n'a pas pu voir.

## Ce que la critique ne décide pas

- **Le game design** (texte d'une réplique, règles de combat, dégâts, ordre des scènes) : à Kevin.
- **Le goût** en dernier ressort : à Kevin, sur téléphone.
- **Le budget du S21, les droits, la sauvegarde** : ils l'emportent sur toute demande d'un agent.
- Les agents jugent des images fixes et des planches : ils voient mal le rythme réel, n'entendent
  rien et ne sentent pas la commande. Leur accord ne vaut pas validation ; il garantit seulement
  que Kevin ne perd pas son temps sur un défaut évident.

## Où va la trace

Dans la PR, section « Revue croisée » : la note de chaque critique, les défauts corrigés, ceux
qui sont reportés, les désaccords portés à Kevin. Pas de fichier de revue empilé dans le dépôt.
