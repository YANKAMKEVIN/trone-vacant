extends GutTest
## Proximité vérifiée sur un vrai coup et ses vrais os ; pas sur la formule de placement.

var _flags: Dictionary
var _language: String
var _fps: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_fps = Engine.max_fps
	Engine.max_fps = 120
	_language = I18n.language()
	HeroNames.flags = {"chapitre1.fini": true}


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _fps
	I18n.set_language(_language)


func _scene(encounter: String, width: int = 1920, four_allies: bool = false) -> BattleScene:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(width, 1080)
	viewport.own_world_3d = true
	add_child_autofree(viewport)
	var scene := BattleScene.create(encounter, 17, "avantage", false, 1.0)
	scene.defense_mode = "auto"
	if four_allies:
		for ally in scene.battle.side_of(Combatant.ALLY, true):
			if ally.uid != "kame":
				scene.battle.fighters.erase(ally)
		for id in ["alma", "fatou", "tidiane"]:
			scene.battle.fighters.append(Combatant.from_profile(id, scene.battle.catalog.fighters[id],
				Combatant.ALLY, scene.battle.side_of(Combatant.ALLY, true).size()))
	viewport.add_child(scene)
	return scene


func _assert_final_geometry(scene: BattleScene) -> void:
	for label: Label in scene.hud._float_layer.get_children():
		var ink := Rect2(label.position, label.get_combined_minimum_size()).grow(label.get_theme_constant("outline_size"))
		assert_true(Rect2(Vector2.ZERO, scene.hud.size).encloses(ink), "encre dans le cadre")
		for plate: EnemyPlate in scene.hud._plates.values():
			if plate.visible:
				assert_false(ink.intersects(plate.card_rect().grow(24)), "24 px avec la plaque réelle")
		for other: Label in scene.hud._float_layer.get_children():
			if other != label:
				assert_false(ink.intersects(other.get_rect()), "flottants distincts")


func test_real_adult_strike_creates_damage_near_the_target_torso_not_the_roof() -> void:
	var scene := _scene("essai_gardes")
	await wait_until(func() -> bool: return scene.hud._actor != null and scene.hud.actions.visible, 3.0)
	await wait_process_frames(1)
	var enemy := scene.battle.side_of(Combatant.ENEMY)[0]
	var hero := AuthoredCombat3D.body(scene.stage.figure("kame"))
	assert_not_null(hero)
	assert_string_contains(hero.model_path, "kame_adulte", "vrai asset adulte chargé")
	var skeleton := BattleEquipment.skeleton_of(scene.stage.figure(enemy.uid))
	assert_not_null(skeleton)
	scene.hud.decided.emit(BattleAction.make("technique", "kame", "frapper_lance", [enemy.uid]))
	var seen := false
	for frame in 600:
		await wait_process_frames(1)
		for label: Label in scene.hud._float_layer.get_children():
			if not label.text.is_valid_int() or str(label.get_meta("float_uid", "")) != enemy.uid:
				continue
			if not seen:
				# Oracle : les os du vrai modèle, relus indépendamment du helper d’ancrage.
				var head := skeleton.to_global(skeleton.get_bone_global_pose(DialoguePose.bone_of(skeleton, "Head")).origin)
				var hips := skeleton.to_global(skeleton.get_bone_global_pose(DialoguePose.bone_of(skeleton, "Hips")).origin)
				var center := label.get_rect().get_center()
				assert_gte(center.y, scene.stage.camera.unproject_position(head).y, "au niveau du corps, sous la tête")
				assert_lte(center.y, scene.stage.camera.unproject_position(hips).y, "au-dessus du bassin")
				seen = true
		_assert_final_geometry(scene)
		if seen and scene.hud._float_layer.get_child_count() == 0:
			break
	assert_true(seen, "un vrai dégât a été affiché au contact")


func test_bilingual_groups_and_four_allies_keep_final_gaps_at_both_landscape_widths() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		for width in [1920, 2340]:
			var scene := _scene("essai_gardes", width, true)
			await wait_process_frames(8)
			assert_eq(scene.battle.side_of(Combatant.ALLY).size(), 4)
			for enemy in scene.battle.side_of(Combatant.ENEMY):
				scene.hud.float_text(enemy.uid, "68")
				scene.hud.float_text(enemy.uid, "Weakness!" if lang == "en" else "Faiblesse !", "faiblesse")
			for frame in 8:
				await wait_process_frames(1)
				_assert_final_geometry(scene)
			scene.get_parent().queue_free()
			await wait_process_frames(2)
