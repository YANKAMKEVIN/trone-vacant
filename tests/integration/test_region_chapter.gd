extends GutTest
## Le chapitre 5 posé sur le relief : chaque scène, combat et trouvaille se tient au sec, sur du plat.

const REGION := "savanes_region"
var layout: RoomLayout


func before_all() -> void:
	layout = RoomLayout.load_place(REGION)


## Écart de hauteur (m) autour de [param at], sur [param radius] mètres.
func _drop(at: Vector2, radius: float) -> float:
	var low := INF
	var high := -INF
	for k in 8:
		var p := at + Vector2.from_angle(k * TAU / 8.0) * radius
		var y := layout.ground_y(p.x, p.y)
		low = minf(low, y)
		high = maxf(high, y)
	return high - low


func test_every_scene_of_the_chapter_has_its_spot() -> void:
	for trigger: Dictionary in StoryCatalog.triggers(REGION):
		var at := Vector2(trigger.position[0], trigger.position[1])
		assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % trigger.recit), str(trigger.id))
		assert_lt(_drop(at, 0.8), 1.2, "%s est sur une pente" % trigger.id)


func test_fights_stand_on_flat_ground() -> void:
	for fight: Dictionary in DataFile.load_dict("res://data/battle/placements/%s.json" % REGION).rencontres:
		var c: Array = fight.terrain.centre
		assert_lt(_drop(Vector2(c[0], c[1]), 4.0), 1.0, str(fight.id))


func test_finds_are_apart_and_reachable() -> void:
	var finds: Array = layout.data.trouvailles
	assert_gt(finds.size(), 11)
	for find: Dictionary in finds:
		assert_lt(_drop(Vector2(find.position[0], find.position[1]), 0.6), 1.1, str(find.id))


func test_both_orders_are_open_after_the_fire() -> void:
	var flags := {"ch5.etape": "piste", "ch5.pas": 4, "recit.ch5_03_feu": true}
	var open: Array[String] = []
	for trigger: Dictionary in StoryCatalog.triggers(REGION):
		if StoryScene.holds(str(trigger.get("si", "")), flags):
			open.append(str(trigger.id))
	assert_has(open, "traces", "l'est")
	assert_has(open, "falaises", "l'ouest")


func _region_place(flags: Dictionary) -> Place:
	var state := Boot.debug_state("chapitre5_region")
	state.flags.merge(flags, true)
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func test_steps_follow_the_ground_and_the_bridge() -> void:
	var place := _region_place({})
	assert_eq(place.score.step_sound(Vector3(75.5, 0, 0)), "pas_bois", "le pont")
	assert_eq(place.score.step_sound(Vector3(0, 0, 141)), "pas_terre", "le chemin du col")


func test_layers_rise_in_the_village_and_near_a_threat() -> void:
	var place := _region_place({})
	var field := place.get_node("Rencontres") as EncounterField
	var layers: Array = place.score.story.couches
	place.player.global_position = Vector3(2, 3, 10)
	assert_eq(place.score.target_of(layers[0], field), 1.0, "le village")
	assert_eq(place.score.target_of(layers[1], field), 0.0, "aucun ennemi près")
	place.player.global_position = Vector3(20, 10, 82)
	assert_gt(place.score.target_of(layers[1], field), 0.8, "les hyènes")
	assert_eq(place.score.target_of(layers[2], field), 0.0, "les cristaux ne sont pas revenus")


func test_guards_follow_the_story_without_leaving() -> void:
	var place := _region_place({})
	var field := place.get_node("Rencontres") as EncounterField
	var ids := func() -> Array: return field.guards.map(func(g: Dictionary) -> String: return str(g.id))
	assert_does_not_have(ids.call(), "champ_lance")
	place.state.flags.merge({"ch5.etape": "piste", "ch5.pas": 4}, true)
	for i in 8:
		field.follow_story(Vector2(0, 8))
	assert_has(ids.call(), "champ_lance")
	assert_has(ids.call(), "hyenes_piste")
	assert_does_not_have(ids.call(), "hyenes_col", "les hyènes du matin sont parties")


func test_light_comes_back_as_a_wave() -> void:
	var place := _region_place({"ch5.etape": "serment", "ch5.pas": 11, "recit.ch5_11_massamba": true})
	var energy := place.get_node("Energie") as RegionEnergy
	assert_gte(energy.wave, 0.0, "la vague part")
	assert_true(place.state.flags["region.savanes.rallume"])
	energy._process(20.0)
	assert_lt(energy.wave, 0.0)
	assert_eq(KitWind.energy, 1.0)


func test_the_dark_village_does_not_darken_other_places() -> void:
	var place := _region_place({"ch5.etape": "kelenga"})
	assert_lt(KitWind.energy, 0.3)
	Graphics.apply_to_scene(place)
	for halo: Node3D in place.get_node(VillageGlow.NODE_NAME).get_children():
		assert_false(halo.is_visible_in_tree(), "les halos s'éteignent avec les cristaux")
	remove_child(place)
	assert_eq(KitWind.energy, 1.0)
	add_child(place)


func test_the_rope_ends_where_a_hero_can_stand_and_use_the_hatch() -> void:
	var place := _region_place({"ch5.etape": "grenier", "ch5.pas": 9})
	await wait_physics_frames(3)
	var rope: Dictionary = layout.data.passages.filter(func(p: Dictionary) -> bool: return p.id == "corde_grenier")[0]
	var at := Vector2(rope.b[0], rope.b[1])
	var shape := CapsuleShape3D.new()
	shape.radius = 0.35
	shape.height = 1.5
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = Vector3(at.x, layout.ground_y(at.x, at.y) + 1.1, at.y)
	query.exclude = [place.player.get_rid()]
	assert_eq(place.get_world_3d().direct_space_state.intersect_shape(query), [], "le bout de la corde est dégagé")
	var hatch: Dictionary = StoryCatalog.triggers(REGION).filter(func(t: Dictionary) -> bool: return t.id == "lucarne")[0]
	assert_lt(at.distance_to(Vector2(hatch.position[0], hatch.position[1])), 2.7)


## Bug vu au camp (23/12) : des cailloux flottaient à quatre mètres du sol.
func test_pebbles_lie_on_the_ground() -> void:
	var camp := Transform3D(Basis.IDENTITY, Vector3(106.5, 0, -47.6))
	var list: Array[Transform3D] = [camp]
	FootingDetail._seat(layout, list, 0.02)
	assert_almost_eq(list[0].origin.y, layout.ground_y(106.5, -47.6) + 0.02, 0.001)
	assert_lt(list[0].origin.y, -3.0, "le camp est dans un creux")


func test_repairing_the_well_restores_only_its_machine_without_reloading() -> void:
	var place := _region_place({"ch5.etape": "kelenga"})
	var energy := place.get_node("Energie") as RegionEnergy
	var well := place.get_node("Salle/Batisses/puits/Vent") as WindMotion
	assert_eq(well.local_energy, 0.0)
	place.state.flags["quete.puits"] = "finie"
	energy._settle()
	assert_gt(well.local_energy, 0.8)
	assert_lt(KitWind.energy, 0.3, "la province reste privée de cristaux")
	assert_false(place.state.flags.get("region.savanes.rallume", false))
	var restored := 0
	for mesh: MeshInstance3D in place.get_node("Salle/Batisses/puits").find_children("*", "MeshInstance3D", true, false):
		var material := mesh.material_override as ShaderMaterial
		if material != null and material.shader == KitWind.SHADER:
			assert_eq(float(mesh.get_instance_shader_parameter("secours")), 0.85)
			restored += 1
	assert_gt(restored, 0, "le cristal et la pompe retrouvent leur lumière")


func test_the_deserters_have_bodies_for_the_confession_and_yield_to_their_battle_doubles() -> void:
	var place := _region_place({"ch5.etape": "camp", "ch5.pas": 5})
	await wait_physics_frames(4)
	var cast := place.story.cast
	assert_true(cast.shows("chef_deserteurs"))
	assert_true(cast.shows("bouba"), "Bouba existe avant l'aveu, pas seulement après sa capture")
	var field := place.get_node("Rencontres") as EncounterField
	cast.suspend_for_battle(field.group("camp"))
	assert_false(cast.shows("chef_deserteurs"))
	assert_false(cast.shows("bouba"), "aucun double narratif pendant le combat")
	cast.restore_after_battle()
	assert_true(cast.shows("chef_deserteurs"))
	assert_true(cast.shows("bouba"), "ils sont là pour répondre après la reddition")


func test_tiemoko_is_at_the_trial_when_he_speaks_about_the_wind() -> void:
	var place := _region_place({"ch5.etape": "falaises", "ch5.pas": 6,
		"recit.ch5_03_feu": true, "secret.savanes_inscription": true})
	await wait_physics_frames(4)
	var visible := 0
	for member in place.story.cast.members:
		if str(member.who) == "tiemoko" and (member.body as Node3D).visible:
			visible += 1
			assert_lt((member.body as Node3D).global_position.x, -120.0)
	assert_eq(visible, 1, "un seul Tiémoko, au sommet plutôt qu'à soixante mètres")


func test_leaving_a_place_before_the_cast_is_attached_does_not_leak_the_cast() -> void:
	var place := Place.create(Boot.debug_state("chapitre5_region"))
	add_child(place)
	var cast_ref: WeakRef = weakref(place.story.cast)
	remove_child(place)
	place.free()
	await wait_process_frames(2)
	assert_null(cast_ref.get_ref(), "l'ajout différé libère le cast si son lieu a disparu")


func test_assiatou_faces_the_arrival_camera_instead_of_showing_her_back() -> void:
	var actor: Dictionary = StoryCatalog.actors(REGION).filter(func(a: Dictionary) -> bool: return a.id == "assiatou")[0]
	var shot: Dictionary = DataFile.load_dict(SceneOpening.PATH).scenes.ch5_02_assiatou.plans[0]
	var at := Vector2(actor.position[0], actor.position[1])
	var eye := Vector2(shot.de[0], shot.de[2])
	var forward := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(float(actor.orientation_deg)))
	assert_gt(Vector2(forward.x, forward.z).dot((eye - at).normalized()), 0.5,
		"la doyenne regarde vers la place et la caméra, pas vers son mur")


func test_wind_running_unlocks_without_reloading_the_continuous_region() -> void:
	var place := _region_place({"ch5.etape": "falaises", "ch5.pas": 6})
	await wait_physics_frames(3)
	assert_false(place.player.wind_run)
	place.state.flags["deblocage.vent"] = true
	await wait_physics_frames(2)
	assert_true(place.player.wind_run, "le retour de l'épreuve profite immédiatement de la course du Vent")


func test_council_and_oath_do_not_leave_the_same_person_at_two_places() -> void:
	var place := _region_place({"ch5.etape": "conseil", "ch5.pas": 7, "quete.potiere": "finie"})
	await wait_physics_frames(3)
	for phase in ["conseil", "nuit", "serment"]:
		place.state.flags["ch5.etape"] = phase
		place.story.cast.refresh()
		for who in ["koffi", "kadi", "assiatou"]:
			var visible := 0
			for member in place.story.cast.members:
				if member.who == who and (member.body as Node3D).visible: visible += 1
			assert_eq(visible, 1, "%s pendant %s : un seul corps narratif" % [who, phase])


func test_the_stair_guard_yields_to_the_fight_then_leaves_when_defeated() -> void:
	var place := Place.create(Boot.debug_state("chapitre5_grenier"))
	place.shots_enabled = false
	add_child_autofree(place)
	await wait_physics_frames(4)
	var cast := place.story.cast
	assert_true(cast.shows("soldat_lance"), "celui qui interdit l'escalier a un corps")
	var field := place.get_node("Rencontres") as EncounterField
	cast.suspend_for_battle(field.group("tour"))
	assert_false(cast.shows("soldat_lance"), "pas de double narratif pendant l'affrontement")
	place.state.flags["combat.tour"] = true
	cast.restore_after_battle()
	assert_false(cast.shows("soldat_lance"), "il ne se remet pas à garder l'escalier après sa défaite")


func test_nafi_is_present_for_her_lines_even_when_she_is_not_in_the_active_party() -> void:
	var place := _region_place({"ch5.etape": "conseil", "ch5.pas": 7, "nafi.compagne": true})
	await wait_physics_frames(4)
	for phase in ["conseil", "nuit", "serment"]:
		place.state.flags["ch5.etape"] = phase
		place.story.cast.refresh()
		var body := StagingCast.find(place, place.story.cast, "nafi")
		assert_false(body.is_empty(), "%s : Nafi a un corps, même en réserve" % phase)
		if not body.is_empty():
			assert_lt((body.frame as Node3D).global_position.distance_to(Vector3(2,
				place.layout.ground_y(2, 7.5), 7.5)), 5.0, "elle reste dans le cercle de parole")
			var actor := body.body as Node3D
			var toward := Vector3(2, actor.global_position.y, 7.5) - actor.global_position
			assert_gt((-actor.global_basis.z).dot(toward.normalized()), 0.6,
				"%s : Nafi est tournée vers Kamé, pas vers son dos" % phase)


func test_the_granary_insert_stays_inside_the_room_and_sees_its_stack() -> void:
	var state := Boot.debug_state("chapitre5_grenier")
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	place.shots_enabled = false
	add_child_autofree(place)
	await wait_physics_frames(4)
	var written: Dictionary = place.story.staging.shot
	assert_false(written.is_empty(), "la scène d'arrivée demande effectivement son insert")
	if not written.is_empty():
		var actual: Vector3 = written.oeil
		assert_lt(absf(actual.x), place.layout.size.x / 2.0, "le plan initial reste aussi dans la salle")
		assert_lt(absf(actual.z), place.layout.size.z / 2.0, "pas seulement un recalcul après l'arrivée")
	var stack := place.get_node("Salle/Objets/sacs_0") as Node3D
	var pose := DialogueLens.insert_pose(place, DataFile.load_dict("res://data/recit/mise_en_scene.json"),
		"sacs_0", place.player.global_position + Vector3.UP * 1.65)
	assert_false(pose.is_empty())
	if pose.is_empty(): return
	var eye: Vector3 = pose.oeil
	assert_lt(absf(eye.x), place.layout.size.x / 2.0, "caméra à l'intérieur des murs latéraux")
	assert_lt(absf(eye.z), place.layout.size.z / 2.0, "caméra à l'intérieur des murs du fond")
	assert_true(DialogueLens._insert_ray(place, stack, DialogueInsert.live_focus(stack).centre, eye).is_empty(),
		"trajet vers l'objet dégagé")


func test_rescued_issa_has_a_body_for_his_line_after_the_rooftop_fight() -> void:
	var state := Boot.debug_state("chapitre5_massamba")
	ChapterCards.mark_seen(state.flags)
	state.flags["recit.ch5_11_massamba"] = true  # isoler les présences sans lancer l'affrontement
	var place := Place.create(state)
	place.shots_enabled = false
	add_child_autofree(place)
	await wait_physics_frames(4)
	assert_false(place.story.cast.shows("issa"), "Issa attend à l'abri pendant le combat")
	var field := place.get_node("Rencontres") as EncounterField
	field.engage(field.group("massamba"), "normal")
	field.battle_scene.finished.emit({"resultat": "victoire"})
	assert_true(place.story.cast.shows("issa"), "présent dès la reprise du récit, avant la fin de scène")
	place.story.staging._on_started("ch5_11_massamba")
	place.story.staging._on_line({"dit": "issa", "texte": "C’est fini ? On peut rentrer ?"})
	assert_eq(str(place.story.staging.shot.get("qui", "")), "issa", "la caméra filme Issa, pas Kamé")


func test_massamba_faces_the_hero_in_the_rooftop_arrival() -> void:
	var actor: Dictionary = StoryCatalog.actors("toit_tour").filter(
		func(a: Dictionary) -> bool: return a.id == "massamba")[0]
	var spawn := RoomLayout.load_place("toit_tour").spawn
	var toward := Vector3(spawn.x - actor.position[0], 0, spawn.z - actor.position[1]).normalized()
	var forward := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(float(actor.orientation_deg)))
	assert_gt(forward.dot(toward), 0.9, "le percepteur regarde Kamé pendant son défi, pas la machine derrière lui")


func test_key_speakers_face_their_authored_meeting_partners() -> void:
	var actors := StoryCatalog.actors(REGION)
	var triggers := StoryCatalog.triggers(REGION)
	var route := DataFile.load_dict("res://data/bot/chapitre5_region.json")
	var koffi: Array = route.etapes[0].waypoints.back()
	var fire: Array = route.etapes[1].waypoints.back()
	var cases := {"koffi": Vector2(koffi[0], koffi[1]), "tiemoko": Vector2(fire[0], fire[1])}
	for pair in [["tiemoko_falaises", "falaises"], ["tiemoko_epreuve", "epreuve"], ["camp_chef", "camp"]]:
		var trigger: Dictionary = triggers.filter(func(t: Dictionary) -> bool: return t.id == pair[1])[0]
		cases[pair[0]] = Vector2(trigger.position[0], trigger.position[1])
	var assiatou: Dictionary = actors.filter(func(a: Dictionary) -> bool: return a.id == "conseil_assiatou")[0]
	cases["conseil_ancien"] = Vector2(assiatou.position[0], assiatou.position[1])
	for id: String in cases:
		var actor: Dictionary = actors.filter(func(a: Dictionary) -> bool: return a.id == id)[0]
		var toward := ((cases[id] as Vector2) - Vector2(actor.position[0], actor.position[1])).normalized()
		var forward := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(float(actor.orientation_deg)))
		assert_gt(Vector2(forward.x, forward.z).dot(toward), 0.6,
			"%s : l'interlocuteur reste dans l'angle où la tête peut se tourner" % id)
