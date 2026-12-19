# Garde vivante de Kamé enfant (candidat, non activé)

Boucles d'attente armée et transferts de pas pour le duel à la lance, posées sur les contrôleurs
de `../kame_lance/rig.py` (deux mains en IK sur un même `lance_ctrl`, pieds en IK au sol) puis
cuites os par os. Le candidat `art/animation/kame_garde_vivante/kame_gardes.glb` ne remplace
aucun GLB actif ; le jeu ne lit pas encore ces boucles (contrat d'intégration : Codex).

| Lot | Clip | Durée | Prise | État |
|---|---|---:|---|---|
| A | `kame_garde_frapper` | 3,20 s | poing | livré pour revue de Codex |
| B | `kame_garde_percee`, `kame_garde_balayage` | 3,20 s | creux | attend la revue de A |
| C | `kame_{avance,retrait}_{frapper,percee,balayage}` | 1,00 s | selon technique | attend la revue de A |

## Refaire (sans fenêtre ni son)

```bash
B=build/kame_garde_vivante
BL="blender -b --factory-startup --threads 2 -noaudio"
$BL -P tools/animation/kame_garde_vivante/cuire.py -- $B            # clés, cuisson, mesures, .blend
$BL -P tools/animation/kame_garde_vivante/exporter.py -- $B/cuisson.json $B/kame_gardes.glb
tools/animation/kame_garde_vivante/verifier.sh $B/kame_gardes.glb $PWD/$B/verif_godot.json   # Godot --headless, audio Dummy
cp $B/kame_gardes.glb $B/kame_gardes_travail.blend art/animation/kame_garde_vivante/
tools/animation/kame_garde_vivante/preuves.sh kame_garde_frapper <python avec Pillow>          # film muet + planches
python3 tools/animation/kame_garde_vivante/manifeste.py $B art/animation/kame_garde_vivante/manifeste.json <commit_depart> [commit_livraison]
```

## Fonctionnement

- `gardes.json` : chaque clip part de la **clé t=0 de son attaque** (`gestes.json`) et lui ajoute
  des décalages par canal. Un canal additionne des signaux périodiques (`souffle`, `poids`,
  `reprise`) avec leur amplitude et leur retard : bassin d'abord, sternum et épaules ensuite,
  lance en dernier ; chaque contribution est nulle à t=0, donc première et dernière poses sont
  exactement la pose d'entrée de l'attaque.
- La lance suit le sternum (`lance_suit` : facteur 0,75, retard 0,08 s) : les mains restent
  liées au manche et le buste bouge sous la contrainte ; la tête garde le regard vers l'avant.
- `cuire.py` : maillage **actif** `kame.glb` sans `jupe.corriger` (pas de preuve trompeuse
  sur le pagne), clés à chaque image, cuisson 60 i/s, mesures par image (`mesures.py`).
- `analyse.py` : maxima avec l'image où ils apparaissent, boucle (pose et vitesse au raccord),
  semelles réelles (sommets déformés), enfoncement de la hampe dans la chair des mains.
- `verifier_godot.gd` : relecture Godot du candidat dans un projet minimal isolé ; paumes contre
  l'axe du manche équipé par l'attache du jeu, aux images et demi-images.

## Limites connues (lot A)

- La prise « poing » de l'estoc enfonce la hampe de 4,5 mm dans la main droite et de 5,0 mm dans
  la gauche (7 et 11 sommets à plus de 1 mm) **dès la pose source** : la respiration ne la change
  pas. Prise conservée comme demandé ; à reprendre dans une passe de prise distincte.
- Poignets : variation de +1,1° (droit) et +0,7° (gauche) autour de la pose source (5,2° / 11,4°),
  conséquence du buste qui bouge sous les mains, pas un moyen d'animer.
- Les enveloppes [D] limitent fortement l'amplitude : la lecture dans la caméra de combat n'est
  pas mesurée ici.
