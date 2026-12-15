extends GutTest
## Défauts relevés par Kevin et au contrôle du Mac (14/12) dans les combats du jeu 2D : seconde
## flamme sur le corps de Kamé, disque jaune à la place du projectile, textes l'un sur l'autre,
## nom d'ennemi coupé, sous-titre et objectif restés à l'écran pendant le combat.


func _field() -> EncounterField2D:
	var state := GameState.new()
	state.place = "jardins_fleuve"
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true}
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.autoplay = true
	return field


func _torch(field: EncounterField2D) -> BattleStage2D:
	var stage := field.battle_scene.stage as BattleStage2D
	var body := stage.figure("kame")
	var old := body.get_node("Peint") as Sprite3D
	var spec: Dictionary = Figure2D.data().figures.kame.combat.torche
	old.texture = load(str(spec.planche))
	old.hframes = int(spec.get("colonnes", 6))
	old.vframes = 2 * CombatPoses2D.lines(spec)
	old.set_meta("planche_combat", spec)
	return stage


func test_painted_torch_is_the_only_flame_and_shots_leave_it() -> void:
	var field := await _field()
	field.engage(field.group("soldats_porte"), "normal")
	var stage := _torch(field)
	var sprite := stage.figure("kame").get_node("Peint") as Sprite3D
	for pose in 6:
		sprite.frame = pose
		assert_true(stage.has_flame("kame"), "geste %d : la flamme peinte est connue" % pose)
	sprite.frame = 2
	var from := BattleEmission.origin(field.battle_scene.director, "kame")
	assert_almost_eq(from, stage.flame_point("kame"), Vector3.ONE * 0.001)
	assert_gt(from.distance_to(field.battle_scene.director._chest("kame")), 0.2, "pas depuis le torse")


func test_fireball_is_a_painted_flame_not_a_plain_disc() -> void:
	var fx := BattleFx2D.new()
	add_child_autofree(fx)
	var orb := fx._orb("boule_de_feu", 0.2, Color.ORANGE)
	autofree(orb)
	assert_true(orb.mesh is QuadMesh, "une image peinte, pas une bille")
	var mat := orb.material_override as StandardMaterial3D
	assert_eq(mat.albedo_texture, BattleFx2D.FLAME)
	assert_eq(mat.blend_mode, BaseMaterial3D.BLEND_MODE_MIX, "les couleurs peintes, sans addition")


func test_walking_texts_leave_the_screen_when_a_fight_starts() -> void:
	var field := await _field()
	var story := field.place.story
	story.banner.paused = false
	story.title.hide_now()
	story.banner.queue.clear()
	story.banner.announce_objective("Essai")
	story.banner._process(0.0)
	assert_not_null(story.banner.current, "l'objectif est à l'écran")
	story.subtitle.say("Tidiane", "Reste près de moi.", 5.0)
	field.engage(field.group("soldats_porte"), "normal")
	assert_false(story.subtitle.is_showing(), "le sous-titre s'efface")
	assert_null(story.banner.current, "l'objectif se range")
	assert_eq(story.banner.queue.size(), 1, "et reviendra après le combat")
	story.banner._process(0.0)
	assert_null(story.banner.current, "rien ne s'affiche pendant le combat")


func test_objective_waits_for_the_place_name_to_fade() -> void:
	var field := await _field()
	var story := field.place.story
	story.banner.paused = false
	story.banner.queue.clear()
	story.title.show_place("Jardins", "")
	story.banner.announce_objective("Essai")
	story.banner._process(0.0)
	assert_null(story.banner.current, "le nom du lieu d'abord")
	story.title.hide_now()
	story.banner._process(0.0)
	assert_not_null(story.banner.current, "puis l'objectif")


func test_dawn_counter_hides_behind_the_defence_cues() -> void:
	var counter := HoldCounter.new()
	var cues := Control.new()
	add_child_autofree(counter)
	add_child_autofree(cues)
	counter.cues = cues
	counter._process(0.0)
	assert_eq(counter.modulate.a, 0.0)
	cues.visible = false
	counter._process(0.0)
	assert_eq(counter.modulate.a, 1.0)


func test_enemy_name_keeps_its_own_line() -> void:
	var scene := BattleScene.create("ch1_leopard", 3, "normal", false, 60.0)
	add_child_autofree(scene)
	await wait_physics_frames(2)
	var shown := 0
	for plate: EnemyPlate in scene.hud._plates.values():
		var c := scene.battle.find(plate.uid)
		plate.refresh(c, ["feu"])
		assert_eq(plate._name.text, c.display_name)
		assert_true(plate._weak.visible)
		var font := plate._name.get_theme_font("font")
		var wide := font.get_string_size(c.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1,
			plate._name.get_theme_font_size("font_size")).x
		assert_lt(wide, UiTokens.size("combat_plaque_largeur") - 16.0, "%s tient en entier" % c.display_name)
		shown += 1
	assert_gt(shown, 0)


func test_plate_clears_the_centre_banner() -> void:
	var scene := BattleScene.create("ch1_leopard", 3, "normal", false, 60.0)
	add_child_autofree(scene)
	await wait_physics_frames(2)
	var ids: Array[String] = []
	ids.assign(scene.hud._plates.keys())
	var banner := scene.hud._banner
	banner.text = "CONTRE-ATTAQUE"
	banner.modulate.a = 1.0
	banner.visible = true
	var plate: EnemyPlate = scene.hud._plates[ids[0]]
	var under: Array[Rect2] = [Rect2(banner.position + Vector2(banner.size.x * 0.5, 10), plate.size)]
	var away: Array[Rect2] = [Rect2(Vector2(0, 0), plate.size)]
	ids = [ids[0]]
	EnemyPlate.settle(scene.hud._plates, ids, under, banner)
	assert_almost_eq(plate.card.modulate.a, 0.0, 0.01, "le bandeau se lit seul")
	EnemyPlate.settle(scene.hud._plates, ids, away, banner)
	assert_eq(plate.card.modulate.a, 1.0)


func test_dust_is_painted_not_added_as_light() -> void:
	var fx := BattleFx2D.new()
	add_child_autofree(fx)
	var puff := fx._burst("poussiere", Vector3.ZERO, Color.WHITE)
	var mat := (puff.mesh as QuadMesh).material as StandardMaterial3D
	assert_eq(mat.blend_mode, BaseMaterial3D.BLEND_MODE_MIX)
