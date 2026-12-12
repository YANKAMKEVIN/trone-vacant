shader_type spatial;
// Mèches plates peintes des coiffures (docs/tech/coiffure.md) : même matériau que les
// personnages (character_skin.gdshaderinc), vu des deux côtés, découpé selon la transparence
// de la texture (seuil, sans tri ni mélange : rien de plus cher sur mobile).
render_mode blend_mix, depth_draw_opaque, cull_disabled;

#define CARTES
#include "res://game/characters/character_skin.gdshaderinc"
