shader_type spatial;
// Matériau des personnages : charte des peaux (docs/tech/peaux.md). Le corps du matériau est
// dans character_skin.gdshaderinc, partagé avec les mèches plates (character_hair_cards).
render_mode blend_mix, depth_draw_opaque, cull_back;

#include "res://game/characters/character_skin.gdshaderinc"
