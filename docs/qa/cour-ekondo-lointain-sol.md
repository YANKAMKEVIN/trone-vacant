# Cour d’Ekondo — lointain et lumière du sol

Même branche `codex/cour-ekondo-3d`, PR #340, sans fusion.

## Changements [D]

Trois reliefs boisés bosselés en vrais volumes, à 42, 68 et 108 m dans le repère de la
cour, du vert sombre au bleu-vert. Sommets existants conservés derrière ces plans.
Un lot opaque, 384 triangles, sans ombre ; matière mate recevant la lumière du moment
pour éviter un fond lumineux la nuit. Aucune collision dans l’espace jouable.
Feuillage lointain 100 → 80 feuilles par houppier : coût total de salle légèrement réduit,
58 appels /219 814 triangles, sous les plafonds antérieurs 160 /220 000.

L’arbre de contrechamp passe de [-3, 0, 11] à [-8, 0, 14] pour décaler son ombre hors
du centre du duel. Les branches du boisement lointain ne projettent plus d’ombre dans
la cour (ses feuilles étaient déjà exclues). Soleil 1,65 → 1,55, teinte moins orange ;
ambiance bleutée légèrement relevée pour conserver la lecture dans les zones ombragées.
Pas de lumière supplémentaire ni d’asset externe.

## Vérification

Tests locaux headless/Dummy, rendu distant Xvfb/Dummy ; pas de fenêtre locale ni son.
Résultats et images natives à compléter après les vérifications.

Revue de code avant livraison : sens des triangles du relief corrigé pour présenter
la face éclairée vers le ciel, contrôle ajouté dans le même commit. Le rendu de la
première source est remplacé par une nouvelle capture après cette correction.
