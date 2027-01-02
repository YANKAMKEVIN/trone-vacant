class_name I18n
extends RefCounted
## Langue du jeu (docs/tech/traduction.md). Le français est la source : un texte de `data/` est
## identifié par son fichier et son texte français, et sa traduction se lit dans
## `data/i18n/<langue>/<même chemin>` ({ « texte français » : « traduction » }). [DataFile] passe
## chaque fichier lu par [method localize] ; le code passe ses textes par [method t] (table
## `_code.json`). Ce qui ne se traduit pas (clés, fichiers) : `data/i18n/regles.json`, même règle
## que `tools/i18n.py`. Un texte sans traduction reste en français (la CI l'interdit).

const RULES_PATH: String = "res://data/i18n/regles.json"
const DATA_ROOT: String = "res://data/"
const TABLES_ROOT: String = "res://data/i18n/"
const CODE_TABLE: String = "_code.json"
const SHOWN_TABLE: String = "_affichage.json"
const SOURCE: String = "fr"

## Caches de textes (script, variable) vidés au changement de langue : ils se relisent ensuite
## dans la nouvelle langue. `test_i18n` refuse un `static var` qui n'est ni ici ni dans
## [constant NO_TEXT].
const CACHES: Array[String] = [
	"res://core/battle/reaction_feedback.gd:_data",
	"res://core/battle/battle_momentum.gd:_data",
	"res://core/battle/battle_timing.gd:_data",
	"res://core/progression/progression.gd:_shared",
	"res://core/progression/mastery.gd:_shared",
	"res://core/craft/craft_catalog.gd:_shared",
	"res://core/world/journey.gd:_data",
	"res://core/world/journey.gd:_map",
	"res://core/world/journey.gd:_regions",
	"res://core/world/finds.gd:_texts",
	"res://core/story/chapters.gd:_data",
	"res://core/story/unlocks.gd:_data",
	"res://core/story/story_catalog.gd:_shared",
	"res://core/settings/player_settings.gd:_data",
	"res://core/menu/kingdom_menu_model.gd:_data",
	"res://core/menu/title_model.gd:_data",
	"res://core/chronicles/chronicles_model.gd:_data",
	"res://core/chronicles/chronicles_model.gd:_secrets",
	"res://core/chronicles/chronicles_model.gd:_lexicon",
	"res://core/bestiary/bestiary_model.gd:_data",
	"res://core/army/siege_battle.gd:_data",
	"res://core/army/army_force.gd:_data",
	"res://core/army/siege_ending.gd:_data",
	"res://core/climate/ambience_mix.gd:_data",
	"res://core/climate/climate_catalog.gd:_shared",
	"res://core/climate/sky_profile.gd:_render",
	"res://core/climate/sky_paint.gd:_data",
	"res://core/party/team_model.gd:_ui",
	"res://core/party/hero_switch.gd:_data",
	"res://core/party/bag_model.gd:_items",
	"res://core/party/bag_model.gd:_ui",
	"res://core/battle/battle_settings.gd:_presentation",
	"res://core/battle/battle_defense.gd:_data",
	"res://core/battle/battle_catalog.gd:_shared",
	"res://core/battle/battle_staging.gd:_shared",
	"res://game/ui/ui_skin.gd:_data",
	"res://game/characters/character_model.gd:_entries",
	"res://game/story/verb_labels.gd:_data",
	"res://core/menu/pause_rules.gd:_data",
	"res://core/menu/resume_recap.gd:_data",
	"res://core/audio/sound_captions.gd:_data",
]

## `static var` qui ne gardent aucun texte du jeu (matériaux, polices, état, réglages techniques).
const NO_TEXT: Array[String] = [
	"res://game/story/lake_vision_key.gd:_chest_depths",
	"res://game/story/lake_vision_key.gd:_meshes",
	"res://game/story/lake_vision_set.gd:_reflections",
	"res://core/world/region_story.gd:_all",
	"res://game/characters/work_pose.gd:_data", "res://game/characters/face_life.gd:_data",
	"res://game/characters/performance_finger_contact.gd:_data",
	"res://game/characters/performance_foot_surface.gd:_data",
	"res://game/characters/performance_palm.gd:_data",
	"res://game/world/kit_wind.gd:energy",
	"res://core/audio/duck_mix.gd:_data",
	"res://core/audio/sound_captions.gd:duck_sink",
	"res://game/battle/combat_ui.gd:_text_scrim",
	"res://game/battle/combat_ui.gd:_defense_scrim",
	"res://game/characters/authored_combat_clips.gd:_data",
	"res://game/characters/authored_combat_clips.gd:_sources",
	"res://game/deux_d/spear_reference_2d.gd:_data",
	"res://game/world/wind_sway.gd:_data", "res://game/world/place_smoke.gd:_data", "res://game/world/footing_detail.gd:_data", "res://game/player/foot_dust.gd:_data", "res://game/player/foot_dust.gd:_splash", "res://core/climate/color_grading.gd:_data",
	"res://game/world/kit_village.gd:_paint_material", "res://game/world/kit_wind.gd:_material",
	"res://game/battle/armament_mesh.gd:_data",
	"res://game/battle/armament_mesh.gd:_meshes",
	"res://core/battle/battle_motions.gd:_data",
	"res://game/deux_d/figure_2d.gd:_data", "res://game/deux_d/figure_2d.gd:_gaps", "res://game/deux_d/ambience_2d.gd:_glow_texture",
	"res://game/deux_d/battle_echo_2d.gd:_leaf", "res://game/deux_d/weather_2d.gd:_cloud", "res://game/deux_d/weather_2d.gd:_ring",
	"res://game/deux_d/body_life_2d.gd:_data", "res://game/deux_d/place_light_2d.gd:_data", "res://game/deux_d/place_light_2d.gd:_clouds", "res://game/deux_d/exposure_2d.gd:_data", "res://core/deux_d/portrait_data_2d.gd:_data",
	"res://core/audio/sound_cues.gd:_data", "res://core/audio/sound_cues.gd:sink",
	"res://core/audio/sound_captions.gd:sink", "res://core/audio/sound_captions.gd:clock", "res://core/audio/sound_captions.gd:enabled", "res://core/audio/sound_captions.gd:_last", "res://core/audio/tension_mix.gd:_data",
	"res://core/audio/music_cues.gd:music_sink", "res://core/audio/music_cues.gd:jingle_sink", "res://game/deux_d/place_sound_2d.gd:_data", "res://game/deux_d/terrain_mark_2d.gd:_data",
	"res://game/deux_d/fauna_2d.gd:_data",
	"res://game/deux_d/battle_stage_2d.gd:_silhouette", "res://game/deux_d/painted_2d.gd:_tops", "res://game/deux_d/painted_2d.gd:_shadow",
	"res://game/deux_d/painted_2d.gd:_bounds",
	"res://core/cinematic/chapter_cards.gd:_data",
	"res://game/characters/secondary_motion.gd:_data",
	"res://game/characters/idle_life.gd:_data",
	"res://game/characters/secondary_motion.gd:_prepared",
	"res://core/movement/swim_rules.gd:_shared", "res://core/story/dialogue_cut.gd:_shared",
	"res://game/deux_d/battle_fx_2d.gd:_fire_mat", "res://game/deux_d/battle_fx_2d.gd:_fade", "res://game/deux_d/battle_fx_2d.gd:_dust_mats",
	"res://game/battle/fx_painted.gd:_data",
	"res://game/battle/fx_painted.gd:_loaded",
	"res://game/battle/fx_painted.gd:_particle_mats",
	"res://game/battle/fx_painted.gd:_shape_mats",
	"res://game/characters/exploration_clips.gd:_data",
	"res://game/characters/exploration_clips.gd:_source",
	"res://game/characters/exploration_clips.gd:_built",
	"res://core/ui_tokens.gd:_data", "res://core/ui_tokens.gd:text_scale", "res://core/ui_tokens.gd:_overrides",
	"res://core/story/story_text.gd:_pattern",
	"res://core/party/party_state.gd:_start",
	"res://core/party/hero_names.gd:flags",
	"res://core/characters/character_age.gd:_data",
	"res://core/i18n/i18n.gd:_language",
	"res://core/i18n/i18n.gd:_rules",
	"res://core/i18n/i18n.gd:_tables",
	"res://game/ui/ui_skin.gd:_cache",
	"res://game/ui/ui_palace.gd:_textures",
	"res://game/ui/ui_style.gd:_fonts",
	"res://game/ui/ui_style.gd:skin",
	"res://game/ui/ui_glass.gd:_cache",
	"res://game/battle/fx_particles.gd:_particle_mat",
	"res://game/battle/fx_particles.gd:_ramps",
	"res://game/battle/turn_order_bar.gd:_mask_material",
	"res://game/battle/battle_fx.gd:_shape_mat",
	"res://game/battle/fx_meshes.gd:_cache",
	"res://game/battle/battle_threat_ring.gd:_texture",
	"res://game/battle/battle_threat_ring.gd:_material",
	"res://game/battle/battle_actor_marker.gd:_texture",
	"res://game/battle/fx_residue.gd:_texture",
	"res://game/battle/fx_residue.gd:_material",
	"res://game/battle/encounter_field.gd:bot_defeats",
	"res://core/world/far_layout.gd:_cache",
	"res://game/characters/skin_look.gd:_data",
	"res://game/characters/skin_look.gd:_shader",
	"res://game/characters/skin_look.gd:_cards_shader",
	"res://game/characters/skin_look.gd:_fog_frame",
	"res://game/characters/skin_look.gd:_rim",
	"res://game/characters/skin_look.gd:_materials",
	"res://game/characters/skin_look.gd:_hair_mask",
	"res://game/characters/skin_look.gd:_flat_masks",
	"res://game/characters/combat_clips.gd:_data",
	"res://core/battle/battle_defense.gd:_partitions",
	"res://game/characters/combat_clips.gd:_source",
	"res://game/characters/combat_clips.gd:_bodies", "res://game/world/built_meshes.gd:_kept",
	"res://game/world/party_followers.gd:_natural",
	"res://game/battle/swarm_body.gd:_entries",
	"res://core/world/fauna_catalog.gd:_shared",
	"res://game/world/fauna/fauna_meshes.gd:_cache",
	"res://core/world/fauna_calls.gd:_data",
	"res://core/battle/battle_difficulty.gd:_data",
	"res://game/battle/battle_scene.gd:forced_difficulty",
	"res://game/characters/weapon_grip.gd:_data",
]

static var _language: String = SOURCE
static var _rules: Dictionary = {}
## Tables lues : chemin relatif → { français : traduction } (langue en cours seulement).
static var _tables: Dictionary = {}


static func language() -> String:
	return _language


static func languages() -> Array[String]:
	var out: Array[String] = []
	for l: Variant in rules().get("langues", [SOURCE]):
		out.append(str(l))
	return out


## Nom d'une langue dans sa propre langue (« Français », « English »).
static func language_name(lang: String) -> String:
	return str(rules().get("noms", {}).get(lang, lang))


## Langue d'un premier lancement : celle du téléphone si le jeu la connaît, sinon l'anglais [D].
static func from_locale(locale: String) -> String:
	var lang := locale.get_slice("_", 0).to_lower()
	return lang if languages().has(lang) else "en"


## Change la langue ; une langue inconnue reprend le français. Vrai si elle a changé (les caches
## de textes sont alors vidés et se relisent dans la nouvelle langue).
static func set_language(lang: String) -> bool:
	var wanted := lang if languages().has(lang) else SOURCE
	if wanted == _language:
		return false
	_language = wanted
	_tables.clear()
	reset_caches()
	return true


static func reset_caches() -> void:
	for entry in CACHES:
		var cut := entry.rfind(":")
		var script := load(entry.left(cut)) as Script
		var var_name := entry.substr(cut + 1)
		if script == null:
			continue
		var current: Variant = script.get(var_name)
		if current is Dictionary:
			script.set(var_name, {})
		elif current is Array:
			script.set(var_name, [])
		elif current is Object:
			script.set(var_name, null)


## Texte du code [param text] (français) dans la langue en cours.
static func t(text: String) -> String:
	if _language == SOURCE:
		return text
	var tr: Variant = _table(CODE_TABLE).get(text)
	return str(tr) if tr is String and not str(tr).is_empty() else text


## Texte gardé en français dans la partie (l'objectif en cours, `cles_a_l_affichage` des règles)
## dans la langue en cours : à appeler au moment de l'afficher.
static func shown(text: String) -> String:
	if _language == SOURCE:
		return text
	return _translate(text, _table(SHOWN_TABLE))


## Textes de [param data] (lu depuis [param path]) remplacés par leur traduction, sur place.
static func localize(path: String, data: Dictionary) -> Dictionary:
	if _language == SOURCE or not path.begins_with(DATA_ROOT):
		return data
	var rel := path.trim_prefix(DATA_ROOT)
	if _file_excluded(rel):
		return data
	var table := _table(rel)
	if not table.is_empty():
		_walk(data, table)
	return data


static func rules() -> Dictionary:
	if _rules.is_empty():
		_rules = _read(RULES_PATH)
		var compiled: Array[RegEx] = []
		for pattern: Variant in _rules.get("motifs_cles_exclues", []):
			compiled.append(RegEx.create_from_string(str(pattern)))
		_rules["_motifs"] = compiled
	return _rules


static func _file_excluded(rel: String) -> bool:
	for pattern: Variant in rules().get("fichiers_exclus", []):
		if rel.match(str(pattern)):
			return true
	return false


static func key_excluded(key: String) -> bool:
	if rules().get("cles_exclues", []).has(key) or rules().get("cles_a_l_affichage", []).has(key):
		return true
	for pattern: RegEx in rules().get("_motifs", []):
		if pattern.search(key) != null:
			return true
	return false


static func _walk(node: Variant, table: Dictionary) -> void:
	if node is Dictionary:
		var d := node as Dictionary
		for k: Variant in d.keys():
			if key_excluded(str(k)):
				continue
			var v: Variant = d[k]
			if v is String:
				d[k] = _translate(v, table)
			else:
				_walk(v, table)
	elif node is Array:
		var a := node as Array
		for i in a.size():
			if a[i] is String:
				a[i] = _translate(a[i], table)
			else:
				_walk(a[i], table)


static func _translate(text: String, table: Dictionary) -> String:
	var tr: Variant = table.get(text)
	return str(tr) if tr is String and not str(tr).is_empty() else text


static func _table(rel: String) -> Dictionary:
	if not _tables.has(rel):
		var path := TABLES_ROOT + _language + "/" + rel
		_tables[rel] = _read(path) if FileAccess.file_exists(path) else {}
	return _tables[rel]


static func _read(path: String) -> Dictionary:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
