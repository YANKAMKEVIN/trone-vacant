extends GutTest
## Consignes réellement proposées dans chaque langue ; aucun changement du jugement.

var _language: String


func before_each() -> void:
	_language = I18n.language()


func after_each() -> void:
	I18n.set_language(_language)


func _view(airy: bool = true) -> DefenseWindow:
	var view := DefenseWindow.new()
	view.airy = airy
	view.size = Vector2(1920, 1080)
	add_child_autofree(view)
	return view


func test_single_blow_shows_one_short_instruction_in_both_languages() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var view := _view()
		view.set_sequence(1, 1)
		view.tell = BattleMomentum.cue("frapper_garde", "coup", false)
		view.open([] as Array[Vector2], 0.1)
		assert_eq(view.visible_cues(), ["PAREZ À L’IMPACT" if lang == "fr" else "PARRY AT IMPACT"] as Array[String])


func test_ground_blow_is_explicit_and_does_not_repeat_the_ground_warning() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var view := _view()
		view.set_sequence(1, 1)
		view.tell = BattleMomentum.cue("frapper_garde", "sol", false)
		view.open([] as Array[Vector2], 0.1, 0.0, true)
		assert_eq(view.visible_cues(), ["SAUTEZ À L’IMPACT" if lang == "fr" else "JUMP AT IMPACT"] as Array[String])


func test_combo_and_feint_remain_visible_on_one_secondary_line() -> void:
	for lang in ["fr", "en"]:
		I18n.set_language(lang)
		var view := _view()
		view.set_sequence(2, 3)
		view.tell = BattleMomentum.cue("frapper_garde", "coup", true)
		view.open([] as Array[Vector2], 0.7, 0.5)
		var lines := view.visible_cues()
		assert_eq(lines.size(), 2)
		assert_string_contains(lines[1], "2 / 3")
		assert_string_contains(lines[1], "FEINTE" if lang == "fr" else "FEINT")
		assert_gt(view._ring_from_us, Time.get_ticks_usec() + 400_000)
		assert_ne(lines[0], lines[1])


func test_2d_keeps_the_three_original_announcements() -> void:
	var view := _view(false)
	view.set_sequence(1, 1)
	view.tell = BattleMomentum.cue("frapper_garde", "coup", false)
	view.open([] as Array[Vector2], 0.1)
	assert_eq(view.visible_cues(), [BattleTiming.text("defense"), view.sequence, view.tell] as Array[String])


func test_light_enemy_plate_keeps_health_preview_effects_and_the_same_touch_area() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var enemy := battle.side_of(Combatant.ENEMY)[0]
	enemy.effects = {"brulure": {"turns": 2}}
	var normal := EnemyPlate.new(enemy, battle.catalog)
	var airy := EnemyPlate.new(enemy, battle.catalog, true)
	add_child_autofree(normal)
	add_child_autofree(airy)
	normal.size = Vector2(250, 128)
	airy.size = normal.size
	await wait_process_frames(3)
	for on in [false, true]:
		normal.set_selected(on)
		airy.set_selected(on)
		normal.show_preview(0.25, I18n.t("Faible : "))
		airy.show_preview(0.25, I18n.t("Faible : "))
		assert_eq(airy._hp.ratio, normal._hp.ratio)
		assert_eq(airy._hp.preview_loss, 0.25)
		assert_true(airy._hint.visible)
		assert_eq(airy._effects.get_child_count(), normal._effects.get_child_count())
		# Masque tactile complet : le nouvel habillage ne retire aucun point accepté avant.
		for y in range(-24, 153, 8):
			for x in range(-24, 275, 8):
				if normal._has_point(Vector2(x, y)):
					assert_true(airy._has_point(Vector2(x, y)))
		assert_gte(airy.custom_minimum_size.y, UiTokens.size("cible_min"))
