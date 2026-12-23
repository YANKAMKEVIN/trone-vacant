extends GutTest
## Ouvertures filmées des scènes de la région ([SceneOpening]) : données justes, un toucher suffit à passer,
## rien pour un robot, et ceux qui parlent sont là.

const REGION := "savanes_region"

var _names: Dictionary = {}
var _reduced: bool = false


func before_each() -> void:
	_names = HeroNames.flags.duplicate(true)
	_reduced = Settings.values.switch("mouvements_reduits")


## Le héros adulte de ces scènes ne doit pas déborder sur les tests suivants.
func after_each() -> void:
	HeroNames.flags = _names
	Settings.values.set_switch("mouvements_reduits", _reduced)


func _place(flags: Dictionary, filmed: bool) -> Place:
	var state := Boot.debug_state("chapitre5_region")
	state.flags.merge(flags, true)
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	place.shots_enabled = filmed
	add_child_autofree(place)
	return place


func test_every_opening_belongs_to_a_scene_and_uses_known_bodies() -> void:
	var data: Dictionary = DataFile.load_dict(SceneOpening.PATH).scenes
	for id: String in data:
		assert_true(FileAccess.file_exists("res://data/recit/scenes/%s.json" % id), id)
		var long := 0.0
		for shot: Dictionary in data[id].plans:
			long += float(shot.duree)
			assert_eq((shot.de as Array).size(), 3, id)
		assert_lt(long, 15.0, "%s : une ouverture reste courte" % id)
		for extra: Dictionary in data[id].figurants:
			if extra.has("corps"):
				assert_true(CharacterModel.has_model(str(extra.corps)), str(extra.corps))
			else:
				assert_true(ResourceLoader.exists(KitWind.DIR % str(extra.piece)), str(extra.piece))


func test_the_first_line_waits_for_the_film_and_a_tap_skips_it() -> void:
	var place := _place({"ch5.etape": "soir", "ch5.pas": 3}, true)
	await wait_physics_frames(4)
	place.story.play("ch5_03_feu")
	assert_not_null(place.get_node_or_null("Ouverture"))
	assert_false(place.story.panel.visible, "pas un mot pendant le film")
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	(place.get_node("Ouverture") as SceneOpening)._unhandled_input(tap)
	assert_true(place.story.panel.visible)


func test_a_bot_goes_straight_to_the_words() -> void:
	var place := _place({"ch5.etape": "soir", "ch5.pas": 3}, false)
	await wait_physics_frames(4)
	place.story.play("ch5_03_feu")
	assert_null(place.get_node_or_null("Ouverture"))
	assert_true(place.story.panel.visible)


func test_the_light_comes_back_even_if_the_film_is_skipped() -> void:
	var place := _place({"ch5.etape": "serment", "ch5.pas": 11, "recit.ch5_11_massamba": true, "moment": "nuit"}, true)
	var energy := place.get_node("Energie") as RegionEnergy
	assert_lt(energy.wave, 0.0, "le noir, d'abord")
	energy._process(RegionEnergy.HOLD + 1.0)
	assert_gte(energy.wave, 0.0)
	assert_true(place.state.flags["region.savanes.rallume"])


func test_those_who_speak_are_there() -> void:
	for case: Array in [["conseil", ["koffi", "ancien", "jeune", "assiatou", "chef_deserteurs", "nafi"]], ["serment", ["assiatou", "koffi", "nafi"]],
			["col", ["soldat_lance", "ancien"]], ["soir", ["tiemoko", "enfant_kelenga"]]]:
		var here: Array[String] = []
		for actor: Dictionary in StoryCatalog.actors(REGION):
			if StoryScene.holds(str(actor.get("si", "")), {"ch5.etape": case[0], "ch5.pas": 3}):
				here.append(str(actor.personnage))
		for who: String in case[1]:
			assert_has(here, who, "%s : %s" % [case[0], who])


func test_four_deserters_are_four_men() -> void:
	var profile: Dictionary = BattleCatalog.shared().fighters["deserteur"]
	var seen := {}
	for i in 3:
		var id := BattleFigure.pick("deserteur#%d" % (i + 1), profile)
		assert_true(CharacterModel.has_model(id), id)
		seen[id] = true
	assert_eq(seen.size(), 3)
	assert_eq(BattleFigure.pick("hyene#2", {"figure": "hyene"}), "hyene")


func test_skipping_the_tribute_leaves_the_cart_at_its_destination() -> void:
	var place := _place({"ch5.etape": "col", "ch5.pas": 1,
		"recit.ch5_01_col": true}, true)
	await wait_physics_frames(4)
	assert_true(place.story.play("ch5_02_convoi"))
	var opening := place.get_node("Ouverture") as SceneOpening
	var cart: Dictionary = {}
	for extra: Dictionary in opening._extras:
		if str(extra.spec.get("piece", "")) == "charrette":
			cart = extra
	assert_false(cart.is_empty(), "le Tribut transporte réellement des sacs")
	if cart.is_empty():
		return
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	opening._unhandled_input(tap)
	var destination: Array = cart.spec.a
	var body := cart.body as Node3D
	assert_almost_eq(Vector2(body.position.x, body.position.z),
		Vector2(destination[0], destination[1]), Vector2.ONE * 0.01,
		"passer le film ne laisse pas la charrette devant les interlocuteurs")
	assert_true(place.story.panel.visible, "on passe au dialogue, pas à l'étape suivante")
	assert_eq(str(place.state.flags["ch5.etape"]), "col")
	assert_false(place.state.flags.get("recit.ch5_02_convoi", false))
	var staging := place.story.staging
	assert_eq(str(staging.shot.qui), "ancien", "le dialogue revient à l’ancien")
	assert_almost_eq((staging.bodies.ancien.pose as DialoguePose).look_target,
		StagingCast.face_of(staging.bodies.soldat_lance, DialogueStaging.VOLUME_FACE),
		Vector3.ONE * 0.12, "l’ancien s’adresse au soldat, pas au héros témoin")


func test_opening_gestures_are_really_assigned_and_large_frames_finish_the_film() -> void:
	var place := _place({"ch5.etape": "soir", "ch5.pas": 3}, true)
	await wait_physics_frames(4)
	place.story.play("ch5_03_feu")
	var opening := place.get_node("Ouverture") as SceneOpening
	var working := false
	for extra: Dictionary in opening._extras:
		if extra.pose != null:
			working = true
			assert_eq((extra.pose as WorkPose).gesture, str(extra.spec.geste))
	assert_true(working, "la figurante ne reste pas figée malgré un geste écrit")
	opening._process(20.0)
	assert_eq(opening._shot, -1)
	assert_true(place.story.panel.visible, "un ralentissement ne décale pas la scène")


func test_reduced_motion_restores_the_village_without_a_camera_film_or_a_light_wave() -> void:
	Settings.values.set_switch("mouvements_reduits", true)
	var place := _place({"ch5.etape": "serment", "ch5.pas": 11,
		"recit.ch5_11_massamba": true}, true)
	await wait_physics_frames(4)
	assert_null(place.get_node_or_null("Ouverture"))
	assert_true(place.story.panel.visible)
	var energy := place.get_node("Energie") as RegionEnergy
	assert_lt(energy.wave, 0.0)
	assert_true(place.state.flags.get("region.savanes.rallume", false))
	assert_eq(KitWind.energy, 1.0)
