extends GutTest
## Le vrai modèle et les deux portraits du HUD suivent le même âge ; le 2D reste intact.

const CHILD := "res://assets/ui/portraits/kame.webp"
const ADULT := "res://data/ui/portraits/kame_adulte.tres"
const SOURCE := "res://assets/ui/portraits/kame_adulte_source.webp"
const ORIGINAL := "res://assets/deux_d/portraits/kame_adulte.webp"

var _flags: Dictionary


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)


func after_each() -> void:
	HeroNames.flags = _flags


func test_real_model_and_both_hud_portraits_keep_the_prologue_and_switch_after_chapter_one() -> void:
	for adult in [false, true]:
		HeroNames.flags = {"chapitre1.fini": adult}
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		var stage := BattleStage.new()
		add_child_autofree(stage)
		stage.build(battle)
		await wait_process_frames(2)
		var model := AuthoredCombat3D.body(stage.figure("kame"))
		assert_eq(model.model_path.contains("kame_adulte"), adult, "vrai asset chargé")
		var fighter := battle.find("kame")
		var bar := TurnOrderBar.new()
		bar.airy = true
		autofree(bar)
		var medallion := bar._medallion(fighter, true)
		autofree(medallion)
		var card := TeamCard.new(fighter, true)
		add_child_autofree(card)
		var rail := medallion.get_node("Portrait") as TextureRect
		var portrait := card.find_children("*", "TextureRect", true, false)[0] as TextureRect
		var expected := ADULT if adult else CHILD
		assert_eq(rail.texture.resource_path, expected)
		assert_eq(portrait.texture.resource_path, expected)
		assert_eq(TurnOrderBar.portrait_texture(fighter).resource_path, CHILD, "chemin 2D inchangé même adulte")
		for other in battle.side_of(Combatant.ENEMY) + battle.side_of(Combatant.ALLY):
			if other.base_id != "kame":
				var texture := TurnOrderBar.portrait_texture(other, true)
				if texture != null:
					assert_eq(texture.resource_path, other.portrait)
		if adult:
			assert_eq(rail.material.get_shader_parameter("crop_scale"), 1.0, "région explicite non recadrée une seconde fois")
			assert_eq(rail.material.get_shader_parameter("atlas_origin"), Vector2(0.2, 0.0))
			assert_eq(rail.material.get_shader_parameter("atlas_extent"), Vector2(0.6, 0.6))


func test_reused_bitmap_is_identical_and_the_atlas_source_is_exported_in_the_3d_app() -> void:
	assert_eq(FileAccess.get_sha256(SOURCE), FileAccess.get_sha256(ORIGINAL), "réemploi sans réécriture bitmap")
	var atlas := load(ADULT) as AtlasTexture
	assert_not_null(atlas)
	assert_eq(atlas.atlas.resource_path, SOURCE)
	assert_true(Rect2(Vector2.ZERO, atlas.atlas.get_size()).encloses(atlas.region))
	assert_gte(atlas.region.size.x, 100.0, "région native supérieure au plus grand médaillon")
	assert_lte(maxf(atlas.atlas.get_width(), atlas.atlas.get_height()), 2048.0)
	var config := ConfigFile.new()
	assert_eq(config.load("res://export_presets.cfg"), OK)
	for path in [SOURCE, ADULT]:
		for pattern in str(config.get_value("preset.0", "exclude_filter", "")).split(","):
			assert_false(path.trim_prefix("res://").match(pattern.strip_edges()), path + " reste exporté")
