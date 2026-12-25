extends GutTest
## Vie des Hautes Savanes ([VillageLife]) : corps connus, habitants au moment voulu, limite du niveau,
## enfant qui suit, voilier qui s'envole et revient, troupeau à l'enclos le soir.

const PLACE: String = "savanes_region"


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func test_kossa_bystanders_clear_the_arena_and_return_after_the_fight() -> void:
	Graphics.apply("haut")
	var state := Boot.debug_state("chapitre4_region")
	state.flags.merge({"ch4.etape": "rempart", "recit.ch4_05_rempart": true}, true)
	state.position = Vector3(97, 0, 54)
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	var life := place.life
	life.set_process(false)
	var field := place.get_node("Rencontres") as EncounterField
	field.set_physics_process(false)
	var carrier: Dictionary = life.people.filter(func(p: Dictionary) -> bool: return p.id == "kossa_porteuse")[0]
	var distant: Dictionary = life.people.filter(func(p: Dictionary) -> bool: return p.id == "kossa_pecheur")[0]
	carrier.at = Vector2(97, 54)
	distant.at = Vector2(115, 54)
	life.choose(Vector2(97, 54))
	assert_true(carrier.body.visible)
	assert_true(distant.body.visible)
	assert_true(place.story.cast.shows("soldat_lance"), "les soldats du dialogue sont présents avant le combat")
	field.engage(field.group("soldats_kossa"), "normal")
	await wait_process_frames(2)
	life.choose(Vector2(97, 54))
	assert_false(carrier.body.visible, "la porteuse ne traverse pas les attaques")
	assert_eq(carrier.at, Vector2(97, 54), "sa ronde ne la fait pas réapparaître pendant le combat")
	assert_true(distant.body.visible, "le village reste vivant en arrière-plan")
	assert_true(place.story.cast.shows("cheffe_kossa"), "les personnages de la scène restent présents")
	assert_false(place.story.cast.shows("soldat_lance"), "les corps du dialogue cèdent leur place aux combattants")
	field.battle_scene.finished.emit({"resultat": "fuite"})
	life.choose(Vector2(97, 54))
	assert_false(field.busy)
	assert_true(carrier.body.visible, "le choix normal de population reprend à la sortie")
	assert_true(place.story.cast.shows("soldat_lance"), "le dialogue peut reprendre après une fuite")


func _place(moment: String) -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/savanes_region.json"))
	state.moment = moment
	var place := Place.create(state)
	add_child_autofree(place)
	return place


func test_every_villager_has_a_body_a_known_gesture_and_flat_ground() -> void:
	var layout := RoomLayout.load_place(PLACE)
	var gestures: Dictionary = WorkPose.data().gestes
	for h: Dictionary in DataFile.load_dict(VillageLife.PATH % PLACE).habitants:
		assert_true(CharacterModel.has_model(str(h.corps)), str(h.id))
		for key: String in ["geste", "geste_marche"]:
			var gesture := str(h.get(key, ""))
			assert_true(gesture.is_empty() or gestures.has(gesture), "%s : %s" % [h.id, gesture])
		var stops: Array = h.trajet if h.has("trajet") else [h.position]
		for p: Array in stops:
			assert_almost_eq(layout.ground_y(p[0] + 0.5, p[1]), layout.ground_y(p[0], p[1]), 0.5, str(h.id))


func test_day_and_night_differ_and_the_tier_caps_the_crowd() -> void:
	Graphics.apply("moyen")
	var evening := _place("soir").life
	var night := _place("nuit").life
	var ids := func(life: VillageLife) -> Array: return life.people.map(func(p: Dictionary) -> String: return p.id)
	assert_has(ids.call(evening), "vendeuse_mil")
	assert_does_not_have(ids.call(night), "vendeuse_mil")
	assert_has(ids.call(night), "veilleur_nord")
	evening.choose(Vector2(8, 8))
	var shown := evening.people.filter(func(p: Dictionary) -> bool: return (p.body as Node3D).visible).size()
	assert_between(shown, 5, VillageLife.CROWD.moyen)
	for beast in evening.herd:
		assert_lt((beast.mind as FaunaMind).home.distance_to(Vector2(-20, -22)), 4.0, "à l'enclos le soir")


func test_a_child_follows_then_goes_home() -> void:
	var life := _place("jour").life
	var child: Dictionary = life.people.filter(func(p: Dictionary) -> bool: return p.id == "enfant_1")[0]
	var hero := Vector2(-4, 6)
	child.body.visible = true
	child.at = Vector2(-6, 3)
	life._live(child, 0.1, hero)
	assert_gt(float(child.chase), 0.0)
	for i in 160:
		life._live(child, 0.1, hero + Vector2(0, i * 0.05))
	assert_lt(float(child.chase), 0.0, "il souffle")


func test_sail_bird_leaves_and_comes_back() -> void:
	var spots: Array[Vector3] = [Vector3(0, 8, 0), Vector3(60, 8, 0)]
	var bird := TowerBird.create(spots, null, 2)
	add_child_autofree(bird)
	bird.set_process(false)
	bird.perch = spots[0]
	for i in 20:
		bird.advance(0.1, Vector3(200, 0, 0))
	assert_eq(bird.state, TowerBird.State.PERCHED)
	bird.advance(0.1, Vector3(5, 0, 5))
	assert_eq(bird.state, TowerBird.State.LEAVING)
	var landed := false
	for i in 1500:
		bird.advance(0.05, Vector3(-60, 0, 0))
		assert_gt(bird.position.y, 3.0)
		landed = landed or bird.state == TowerBird.State.PERCHED
	assert_true(landed, "il se repose")


func test_borrowed_bodies_wear_their_own_cloth() -> void:
	for id: String in ["assiatou", "tiemoko", "kadi", "lamine", "enfant_kelenga", "issa", "massamba", "femme_puits"]:
		var body := CharacterModel.create(id)
		assert_not_null(body, id)
		add_child_autofree(body)
		var own := CharacterModel.create(str(body.entry.corps))
		add_child_autofree(own)
		assert_ne(str(body.entry.tenue), "", id)
		for piece: Dictionary in body.entry.get("accessoires", []):
			assert_not_null(body.skeleton.get_node_or_null("Accessoire_" + str(piece.piece)), id)


## Bug vu à l'enclos (23/12) : le zébu broutait le museau en l'air.
func test_a_grazing_zebu_lowers_its_head() -> void:
	var zebu := LivingPiece.create("zebu", 3)
	add_child_autofree(zebu)
	var head := zebu.parts["tete"].node as Node3D
	var mesh := head.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var height := func() -> float: return (mesh.global_transform * mesh.get_aabb().get_center()).y
	var rest: float = height.call()
	zebu.pose("tete", Vector3(0.95, 0, 0))
	assert_lt(height.call(), rest - 0.1)
	var low := INF
	for i in 600:
		zebu.walk(0.1, 0.0)
		low = minf(low, height.call())
	assert_lt(low, rest - 0.1, "elle broute vers le bas")


## Les mains flottaient à côté du pilon (23/12) : il passe maintenant entre elles.
func test_the_pestle_goes_through_both_hands() -> void:
	var body := Node3D.new()
	add_child_autofree(body)
	var model := CharacterModel.create("pileuse")
	body.add_child(model)
	var pose := WorkPose.attach(model.skeleton, "pileuse_1")
	pose.gesture = "piler"
	var pestle := HeldPestle.attach(body, model.skeleton)
	await wait_process_frames(40)
	var middle := (pestle._hands[0].global_position + pestle._hands[1].global_position) * 0.5
	var axis := pestle.global_basis.y.normalized()
	var off := middle - pestle.global_position
	assert_lt((off - axis * off.dot(axis)).length(), 0.08)
	assert_gt(middle.y, 0.8, "les mains sont levées")


func test_activities_change_in_place_after_the_well_and_the_liberation() -> void:
	var place := _place("jour")
	place.state.flags["ch5.etape"] = "kelenga"
	var life := place.life
	var carrier: Dictionary = life.people.filter(func(p: Dictionary) -> bool: return p.id == "porteuse_eau")[0]
	var child: Dictionary = life.people.filter(func(p: Dictionary) -> bool: return p.id == "enfant_1")[0]
	life.choose(Vector2(-8, 8))
	assert_true(carrier.activity.arrete, "la porteuse attend au puits vide")
	assert_false(child.activity.suit, "l'enfant ne joue pas pendant le Tribut")
	place.state.flags["quete.puits"] = "finie"
	life.choose(Vector2(-8, 8))
	assert_false(carrier.activity.get("arrete", false), "elle reprend sa tournée sans recharger le lieu")
	assert_false(child.activity.suit, "réparer le puits n'a pas libéré tout le village")
	place.state.flags["region.savanes.rallume"] = true
	life.choose(Vector2(-8, 8))
	assert_true(child.activity.suit, "l'enfant recommence à jouer après la libération")


func test_the_dry_well_has_no_pumping_sound_until_its_crystal_returns() -> void:
	var place := _place("jour")
	var life := place.life
	place.state.flags["ch5.etape"] = "kelenga"
	life._follow_sounds()
	assert_eq(life._sounds.size(), 1)
	var pump := life._sounds[0].player as AudioStreamPlayer3D
	assert_false(pump.playing)
	place.state.flags["quete.puits"] = "finie"
	life._follow_sounds()
	assert_true(pump.playing, "la pompe repart même si l'on n'a pas quitté la carte")
