extends GutTest
## Le chapitre 1 (dossier 01) dans ses lieux peints : le foyer (repos, SE REPOSER),
## les systèmes fermés dans les combats sur place, le duel d'entraînement perdu sans retour à la
## sauvegarde, le carton du saut de 7 ans, lieux peints, rien de solide sur un point de passage
## ni sur une place de combat, budget de chaque niveau. Le bot (tools/bot.sh chapitre1 --depart=chapitre1) le joue de bout en bout.

const PLACES: Array[String] = ["sentier_brumes", "refuge_maitres", "ecole_monts", "cour_armes",
	"cercle_rois", "foret_brumes"]
const CLEARANCE: float = 0.3
## Places des combattants autour du centre du terrain (BattleStage.layout : trois alliés, trois
## ennemis devant, deux derrière), et la place qu'il leur faut.
const BATTLE_SLOTS: Array[Vector2] = [Vector2(-2.1, 1.2), Vector2(-3.0, -0.2), Vector2(-3.9, -1.6),
	Vector2(2.1, 1.4), Vector2(3.0, 0.0), Vector2(3.9, -1.4), Vector2(3.7, -0.4), Vector2(4.6, -1.8)]
const FIGHTER_RADIUS: float = 0.6


func after_each() -> void:
	Engine.time_scale = 1.0
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(place_id: String, flags: Dictionary, at := Vector3.ZERO) -> Place:
	var state := GameState.new()
	state.place = place_id
	state.position = at
	state.flags = flags
	ChapterCards.mark_seen(state.flags)  # le carton du chapitre a son propre test
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _read_to_end(place: Place, option := 0) -> void:
	var guard := 0
	while place.story.is_playing() and guard < 200:
		guard += 1
		if place.story.choices.visible:
			place.story.choices.tap(option)
			place.story.choices.tap(option)
		elif place.story.panel.visible:
			place.story.panel.tap()
			place.story.panel.tap()
		await wait_process_frames(1)


func test_climb_starts_at_night_in_the_mountains() -> void:
	var place: Place = await _place("sentier_brumes", {"prologue.fini": true, "ch1.etape": "montee"},
		Vector3(0, 0, 27))
	assert_true(place.story.is_playing())
	assert_eq(place.story.runner.scene.id, "ch1_01_montee")
	assert_eq(str(place.climate.get("region", "")), "monts_voiles")


func test_hearth_heals_the_party_and_is_offered_by_the_fire() -> void:
	var place: Place = await _place("refuge_maitres", {"prologue.fini": true, "ch1.etape": "cour",
		"recit.ch1_02_foyer": true, "recit.ch1_03_lance": true}, Vector3(0, 0, 1.4))
	place.state.party.set_member_value("kame", "pv", 12)
	place.player.set_facing(0.0)
	await wait_physics_frames(2)
	assert_eq(place.story.offered_id(), "foyer")
	assert_eq(place.story.button.verb, "SE REPOSER")
	assert_true(place.story.act())
	await wait_process_frames(2)
	var screen := place.camp.screen as FoyerScreen
	assert_not_null(screen, "l'écran du foyer s'ouvre")
	screen.rest_button.pressed.emit()
	screen.leave_button.pressed.emit()
	await _read_to_end(place)
	assert_null(place.state.party.member_value("kame", "pv"), "PV pleins après le repos")
	assert_false(place.state.flags.has("recit.ch1_foyer"), "le foyer sert à chaque fois")


func test_story_fights_close_what_the_story_has_not_opened() -> void:
	var place: Place = await _place("cour_armes", {"prologue.fini": true, "deblocage.lance": true,
		"recit.ch1_03_cour": true}, Vector3(0, 0, 7))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	assert_eq(field.guards.size(), 0, "les leçons attendent la scène")
	field.engage(field.group("poteau"), "normal")
	assert_has(field.battle_scene.battle.locked, "defendre")
	assert_has(field.battle_scene.battle.locked, "objets")
	assert_does_not_have(field.battle_scene.battle.locked, "arme.lance")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 60.0)


## Le premier duel se perd : le monde ne revient pas à la sauvegarde et l'histoire continue.
func test_training_loss_does_not_reload() -> void:
	var place: Place = await _place("cour_armes", {"prologue.fini": true, "deblocage.lance": true,
		"recit.ch1_03_cour": true}, Vector3(0, 0, 7))
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	var reloaded := []
	field.on_defeat = func() -> void: reloaded.append(true)
	field.engage(field.group("tidiane_1"), "normal")
	Engine.time_scale = 8.0
	await wait_for_signal(field.resolved, 90.0)
	assert_eq(reloaded.size(), 0)
	assert_eq(place.state.flags.get("issue.tidiane_1"), "defaite")
	assert_true(place.state.flags.get("combat.tidiane_1", false), "la leçon ne revient pas")
	assert_true(place.state.flags.get("tombe.tidiane_1.kame", false))
	assert_false(field.busy)


func test_seven_years_card_ends_the_chapter() -> void:
	var place: Place = await _place("ecole_monts", {"prologue.fini": true, "ch1.etape": "saut",
		"trace.misericorde": true}, Vector3(0, 0, -11))
	assert_eq(place.story.runner.scene.id, "ch1_07_saut")
	var guard := 0
	while not place.story.card.is_showing() and guard < 60:
		guard += 1
		place.story.panel.tap()
		place.story.panel.tap()
		await wait_process_frames(1)
	assert_true(place.story.card.is_showing())
	assert_eq(place.story.card.line.text, "Sept ans plus tard.")
	await wait_for_signal(place.story.card.done, 8.0)
	await _read_to_end(place)
	assert_true(place.state.flags.get("chapitre1.fini", false))


func test_every_place_is_painted() -> void:
	for id in PLACES:
		var place := await _place(id, {}, RoomLayout.load_place(id).spawn)
		var data := place.layout.data
		assert_eq(place.get_node("Salle/Objets").get_child_count(), data.get("props", []).size(),
			"%s : un objet par ligne" % id)
		assert_eq(place.get_node("Salle/Batisses").get_child_count(), data.get("batisses", []).size(),
			"%s : une bâtisse par ligne" % id)
		var floor_mesh := place.get_node("Salle/Sol").get_child(0) as MeshInstance3D
		# Sol plat (matériau peint), terrain d'un lieu tracé, ou arête ([RidgeGround] : herbe et roche peintes).
		var paint := floor_mesh.material_override
		var texture: Texture2D
		if paint is StandardMaterial3D:
			texture = (paint as StandardMaterial3D).albedo_texture
		elif (paint as ShaderMaterial).shader == RidgeGround.SHADER:
			texture = (paint as ShaderMaterial).get_shader_parameter("herbe_image")
			assert_not_null((paint as ShaderMaterial).get_shader_parameter("roche_image"), "%s : la roche est peinte" % id)
		else:
			texture = (paint as ShaderMaterial).get_shader_parameter("flat_texture")
		assert_not_null(texture, "%s : le sol est peint" % id)
		assert_false(data.has("columns"), "%s : plus de colonnes neutres" % id)
		place.free()


func test_nothing_solid_on_a_passage_point() -> void:
	for id in PLACES:
		var place := await _place(id, {}, RoomLayout.load_place(id).spawn)
		var points := _passage_points(id)
		points.append(Vector2(place.layout.spawn.x, place.layout.spawn.z))
		for shape in _solid_shapes(place):
			for point in points:
				assert_false(_overlaps(shape, point, CLEARANCE), "%s : %s sur le point %s" % [id,
					shape.get_parent().name, point])
		place.free()


## Rien de solide sur les places des combattants, autour de chaque terrain de combat sur place.
func test_battle_slots_are_clear() -> void:
	for id in PLACES:
		var path := "res://data/battle/placements/%s.json" % id
		if not FileAccess.file_exists(path):
			continue
		var place := await _place(id, {}, RoomLayout.load_place(id).spawn)
		var shapes := _solid_shapes(place)
		for encounter: Dictionary in DataFile.load_dict(path).get("rencontres", []):
			var field: Dictionary = encounter.terrain
			var centre := _xz(field.centre)
			var yaw := deg_to_rad(float(field.get("yaw_deg", 0.0)))
			for slot in BATTLE_SLOTS:
				var at := centre + slot.rotated(-yaw)
				for shape in shapes:
					assert_false(_overlaps(shape, at, FIGHTER_RADIUS), "%s, %s : %s sur la place %s"
						% [id, encounter.id, shape.get_parent().name, at])
		place.free()


func test_places_fit_every_tier_budget() -> void:
	var budget := PerfBudget.load_default()
	for id in PLACES:
		var state := GameState.new()
		state.place = id
		var place := Place.create(state)
		add_child_autofree(place)
		for tier in Graphics.tiers.order:
			Graphics.apply(tier)
			Graphics.apply_to_scene(place)
			var stats := SceneStats.collect(place)
			assert_eq(budget.overruns(tier, stats), [] as Array[String], "%s, %s : %s" % [id, tier, stats])
		place.free()


func _passage_points(id: String) -> Array[Vector2]:
	var points: Array[Vector2] = []
	for trigger in StoryCatalog.triggers(id):
		points.append(_xz(trigger.get("position", [0.0, 0.0])))
	for actor in StoryCatalog.actors(id):
		points.append(_xz(actor.get("position", [0.0, 0.0])))
	for point in Harvest.points(RoomLayout.load_place(id).data):
		points.append(_xz(point.position))
	for step: Dictionary in DataFile.load_dict("res://data/bot/chapitre1.json").get("etapes", []):
		if step.get("place", "") != id:
			continue
		for waypoint: Variant in step.get("waypoints", []):
			points.append(_xz(waypoint.position if waypoint is Dictionary else waypoint))
	return points


func _xz(at: Array) -> Vector2:
	return Vector2(float(at[0]), float(at[1]))


## Les collisions des objets posés et des bâtisses du lieu.
func _solid_shapes(place: Place) -> Array[CollisionShape3D]:
	var shapes: Array[CollisionShape3D] = []
	for group in ["Salle/Objets", "Salle/Batisses"]:
		for body in place.get_node(group).get_children():
			for child in body.get_children():
				if child is CollisionShape3D:
					shapes.append(child)
	return shapes


## Vrai si le point (x, z), élargi de [param margin], touche la collision [param collider].
func _overlaps(collider: CollisionShape3D, point: Vector2, margin: float) -> bool:
	var local := collider.global_transform.affine_inverse() * Vector3(point.x,
		collider.global_position.y, point.y)
	if collider.shape is CylinderShape3D:
		var radius := (collider.shape as CylinderShape3D).radius
		return Vector2(local.x, local.z).length() < radius + margin
	var half := (collider.shape as BoxShape3D).size / 2.0
	return absf(local.x) < half.x + margin and absf(local.z) < half.z + margin
