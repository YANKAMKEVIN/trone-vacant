#!/bin/zsh
# Chaîne complète de Kamé enfant (docs/tech/kame_enfant.md) : sortie dans $1, vues préfixées $2.
# Silencieuse : Blender en arrière-plan, sans son ni fenêtre.
set -e
S=$1; P=$2
B=(blender -b --factory-startup --threads 2 -noaudio)
$B --python tools/assets/mpfb/kame_enfant.py -- $S 2>&1 | grep -E "KAME_ENFANT|Traceback|Error" -A3
$B $S/kame_enfant.blend --python tools/assets/mpfb/tenue.py -- $S 2>&1 | grep -E "TENUE|Traceback|Error" -A3
cp $S/kame_enfant_habille.blend $S/habille_sans_cheveux.blend
$B $S/habille_sans_cheveux.blend --python tools/assets/mpfb/cheveux.py -- $S 2>&1 | grep -E "CHEVEUX|Traceback|Error" -A3
$B $S/kame_enfant_habille.blend --python tools/assets/mpfb/textures.py -- $S 2>&1 | grep -E "TEXTURES|Traceback|Error" -A3
# visage HD : vues de la tête (identiques d'une fois sur l'autre), puis recollage de la repeinture
$B $S/kame_enfant_texture.blend --python tools/assets/mpfb/visage_vues.py -- $S 2>&1 | grep -E "Traceback|Error" -A3 || true
$B $S/kame_enfant_texture.blend --python tools/assets/mpfb/visage_recolle.py -- $S art/personnages/kame_enfant/visage_repeint.jpg 2>&1 | grep -E "RECOLLE|Traceback|Error" -A3
$B $S/kame_enfant_texture.blend --python tools/assets/mpfb/vues_enfant.py -- $S $P 2>&1 | grep -E "Traceback|Error" -A3 || true
