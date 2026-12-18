extends GutTest
## Deux vrais inputs et deux vrais contacts de Sabre, positions finales observées à l’écran.

var _flags: Dictionary
var _language: String
var _fps: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_language = I18n.language()
	_fps = Engine.max_fps
	HeroNames.flags = {"chapitre1.fini": true}
	Engine.max_fps = 120


func after_each() -> void:
	HeroNames.flags = _flags
	I18n.set_language(_language)
	Engine.max_fps = _fps


func _check(lang: String, width: int, four_allies: bool) -> void:
	I18n.set_language(lang)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(width, 1080)
	viewport.own_world_3d = true
	add_child_autofree(viewport)
	var scene := BattleScene.create("essai_gardes", 17, "avantage", false, 1.0)
	scene.battle.find("kame").weapon = "sabre"
	scene.defense_mode = "normale"
	if not four_allies:
		var guard := scene.battle.side_of(Combatant.ENEMY)[0]
		guard.max_hp = 900
		guard.hp = 900
		scene.battle.fighters.assign([scene.battle.find("kame"), guard])
	if four_allies:
		for ally in scene.battle.side_of(Combatant.ALLY, true):
			if ally.uid != "kame":
				scene.battle.fighters.erase(ally)
		for id in ["alma", "fatou", "tidiane"]:
			scene.battle.fighters.append(Combatant.from_profile(id, scene.battle.catalog.fighters[id],
				Combatant.ALLY, scene.battle.side_of(Combatant.ALLY, true).size()))
	viewport.add_child(scene)
	await wait_until(func() -> bool: return scene.hud._actor != null and scene.hud.actions.visible, 3.0)
	await wait_process_frames(1)
	# Tidiane est réellement plus rapide : jouer sa garde au lieu de voler son tour à Kamé.
	for frame in 600:
		if scene.hud.actions.visible and scene.hud._actor != null:
			if scene.hud._actor.uid == "kame":
				break
			scene.hud._emit(BattleAction.make("defendre", scene.hud._actor.uid))
		await wait_process_frames(1)
	assert_eq(scene.battle.current.uid, "kame")
	assert_string_contains(AuthoredCombat3D.body(scene.stage.figure("kame")).model_path, "kame_adulte")
	if not four_allies:
		assert_true(AdultSabreDuel3D.matches(scene.stage, scene.battle), "ce cas couvre les nouveaux clips du vrai duel adulte")
	var enemy := scene.battle.side_of(Combatant.ENEMY)[0]
	var skeleton := BattleEquipment.skeleton_of(scene.stage.figure(enemy.uid))
	var inputs := [0]
	var grades: Array[String] = []
	var on_hit := func(actor: String, _targets: Array, _beat: int, _at: int) -> void:
		if actor == "kame":
			inputs[0] += 1
			scene.attack_view.press()
	var on_grade := func(result: Dictionary) -> void: grades.append(str(result.resultat))
	scene.director.impact_reached.connect(on_hit)
	scene.attack_view.judged.connect(on_grade)
	scene.hud._emit(BattleAction.make("technique", "kame", "frapper_sabre", [enemy.uid]))
	var pair_frames := 0
	for frame in 840:
		await wait_process_frames(1)
		var numbers: Array[Label] = []
		for label: Label in scene.hud._float_layer.get_children():
			if label.text.is_valid_int() and str(label.get_meta("float_uid", "")) == enemy.uid:
				numbers.append(label)
		if numbers.size() < 2:
			if pair_frames > 0:
				break
			continue
		pair_frames += 1
		# Oracle indépendant : torse lu sur le vrai squelette, pas le helper de placement.
		var chest := skeleton.to_global(skeleton.get_bone_global_pose(DialoguePose.bone_of(skeleton, "Spine2")).origin)
		var target_x := scene.stage.camera.unproject_position(chest).x
		var side := numbers[0].get_rect().get_center().x > target_x
		for label in numbers:
			assert_eq(label.get_rect().get_center().x > target_x, side, "les deux dégâts restent du même côté de la vraie cible")
			var ink := label.get_rect().grow(label.get_theme_constant("outline_size"))
			assert_true(Rect2(Vector2.ZERO, scene.hud.size).encloses(ink))
			for plate: EnemyPlate in scene.hud._plates.values():
				if plate.visible:
					assert_false(ink.intersects(plate.card_rect().grow(24)))
			for control: Control in [scene.hud._card_column, scene.hud.order_bar, scene.hud.actions]:
				if control.visible:
					assert_false(ink.intersects(control.get_rect().grow(24)), "HUD dégagé")
			assert_false(ink.intersects(scene.attack_view.button_rect().grow(24)), "timing dégagé")
			for fighter in scene.battle.fighters:
				var sk := BattleEquipment.skeleton_of(scene.stage.figure(fighter.uid))
				if sk != null:
					var spine := DialoguePose.bone_of(sk, "Spine2")
					if spine >= 0:
						var chest_point := sk.to_global(sk.get_bone_global_pose(spine).origin)
						assert_false(ink.grow(24).has_point(scene.stage.camera.unproject_position(chest_point)), "torse réel dégagé")
			for other in numbers:
				if label != other:
					assert_false(ink.intersects(other.get_rect()))
	assert_gte(pair_frames, 3, "plusieurs images réelles avec les deux dégâts")
	assert_eq(inputs[0], 2)
	assert_eq(grades, ["parfait", "parfait"] as Array[String])
	assert_true(scene.attack_view.airy, "variante activée par le vrai AttackTurn 3D")
	scene.director.impact_reached.disconnect(on_hit)
	scene.attack_view.judged.disconnect(on_grade)
	viewport.queue_free()
	await wait_process_frames(2)


func test_real_two_hit_sabre_in_both_languages() -> void:
	for lang in ["fr", "en"]:
		await _check(lang, 1920, false)


func test_real_two_hit_sabre_with_four_allies_at_both_widths() -> void:
	for width in [1920, 2340]:
		await _check("en", width, true)
