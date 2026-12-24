extends GutTest
## Le lointain posé dans les lieux du chapitre 1 (voie C, lot C1) : présent en plein air, sans
## collision ni ombre, caméra qui voit assez loin, budget des trois niveaux tenu (le budget est
## aussi vérifié lieu par lieu dans test_chapitre1).

const PLACES: Array[String] = ["sentier_brumes", "ecole_monts", "cour_armes", "cercle_rois", "foret_brumes"]


var _reduced: bool


func before_each() -> void:
	_reduced = Settings.values.switch("mouvements_reduits")
	Settings.values.switches["mouvements_reduits"] = false


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = _reduced
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(id: String, moment := "") -> Place:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	state.position = RoomLayout.load_place(id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_process_frames(3)
	return place


func test_outdoor_places_show_their_distance_and_indoors_do_not() -> void:
	for id in PLACES:
		var place := await _place(id)
		assert_not_null(place.far, "%s a son lointain" % id)
		assert_not_null(place.far.sea, "%s : mer de nuages" % id)
		assert_not_null(place.far.panorama, "%s : panorama peint" % id)
		assert_eq(place.far.rings.size(), (FarLayout.region_data("monts_voiles").anneaux as Array).size())
		assert_gte(get_viewport().get_camera_3d().far, FarScenery.CAMERA_FAR, "%s : la caméra voit loin" % id)
		place.free()
	var inside := await _place("refuge_maitres")
	assert_null(inside.far, "pas de lointain dans le refuge")
	inside.free()


## Chaque lieu a son bord naturel (lèvre puis falaise), sans collision.
func test_every_place_has_a_natural_edge() -> void:
	for id in PLACES:
		var place := await _place(id, "jour")
		var edge := place.far.get_node_or_null("Bord") as MeshInstance3D
		assert_not_null(edge, "%s : bord naturel" % id)
		assert_eq(edge.mesh.get_surface_count(), 2, "%s : lèvre et falaise" % id)
		place.free()


func test_distance_has_no_collision_and_casts_no_shadow() -> void:
	for id in PLACES:
		var place := await _place(id, "jour")
		for body in place.far.find_children("*", "CollisionObject3D", true, false):
			assert_eq((body as CollisionObject3D).collision_layer, 0, "%s : %s" % [id, body.name])
		assert_eq(place.far.find_children("*", "CollisionShape3D", true, false).size(), 0, id)
		for mesh in place.far.find_children("*", "GeometryInstance3D", true, false):
			assert_eq((mesh as GeometryInstance3D).cast_shadow,
				GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s : %s" % [id, mesh.name])
		place.free()


func test_landmark_glows_at_night_and_smokes_by_day() -> void:
	var night := await _place("sentier_brumes", "nuit")
	assert_not_null(night.far.landmarks.get_node_or_null("Lueur"), "lueur de la Forge la nuit")
	assert_not_null(night.far.landmarks.get_node_or_null("Fumee"))
	night.free()
	var day := await _place("cercle_rois", "jour")
	assert_null(day.far.landmarks.get_node_or_null("Lueur"), "pas de lueur le jour")
	assert_not_null(day.far.landmarks.get_node_or_null("Fumee"), "la fumée monte le jour")
	day.free()


func test_distance_stays_light() -> void:
	var place := await _place("sentier_brumes", "jour")
	var stats := SceneStats.collect(place.far)
	assert_lt(int(stats.get("triangles", 0)), 20000, "lointain : %s" % stats)
	# Un appel par anneau, la mer, le pic, la fumée et les bâtisses de l'École (une surface par matériau) [D].
	assert_lt(int(stats.get("draw_calls", 0)), 60, "lointain : %s" % stats)
	place.free()


## Plans de voyage (lot C3) : jamais hors du jeu lancé par une personne (bot, tests, captures) ;
## sinon la découverte se joue une fois, rend la caméra et l'interface, et un toucher la passe.
func test_travel_shots_play_once_and_hand_back_the_camera() -> void:
	var place := await _place("sentier_brumes", "jour")
	var follow := get_viewport().get_camera_3d()
	await place.shots.play_arrival()
	assert_false(place.state.flags.has(ShotPlan.seen_flag("sentier_brumes")), "désactivé : rien ne se joue")
	place.shots_enabled = true
	place.shots.play_arrival()
	await wait_until(func() -> bool: return place.shots.camera != null, 2.0)
	assert_true(place.shots.playing, "le plan se joue")
	assert_ne(get_viewport().get_camera_3d(), follow, "caméra du plan")
	assert_eq(place.player.process_mode, Node.PROCESS_MODE_DISABLED, "Kamé attend")
	var tap := InputEventMouseButton.new()
	tap.pressed = true
	place.shots._unhandled_input(tap)
	assert_false(place.shots.playing, "un toucher passe le plan")
	assert_eq(get_viewport().get_camera_3d(), follow, "la caméra de jeu revient")
	assert_eq(place.player.process_mode, Node.PROCESS_MODE_INHERIT)
	assert_true(place.state.flags.get(ShotPlan.seen_flag("sentier_brumes"), false), "lieu vu")
	await place.shots.play_arrival()
	assert_false(place.shots.playing, "une seule fois")



## Répliques en marchant (lot C4) : en passant au bon endroit, la phrase s'affiche en sous-titre,
## Kamé ne s'arrête pas, et elle n'est dite qu'une fois.
func test_walking_line_shows_without_stopping() -> void:
	var place := await _place("foret_brumes", "jour")
	place.state.flags["chapitre1.fini"] = true
	var director := place.find_children("*", "StoryDirector", true, false)[0] as StoryDirector
	place.player.global_position = Vector3(7.5, place.layout.ground_y(7.5, -14.5), -14.5)
	await wait_physics_frames(3)
	assert_true(place.state.flags.get(WalkingLines.said_flag("foret_ecole"), false), "réplique dite")
	assert_true(director.subtitle.is_showing(), "sous-titre affiché")
	assert_false(director.is_playing(), "aucune scène : Kamé marche")
	assert_string_contains(director.subtitle.line_label.text, "flotte")
	# Bug du lot C4 : le sous-titre avait une taille nulle, donc invisible.
	var area := director.subtitle.line_label.get_global_rect()
	assert_gt(area.size.x, 400.0, "réplique assez large pour se lire")
	assert_gt(area.position.y, 300.0, "réplique en bas de l'écran")
