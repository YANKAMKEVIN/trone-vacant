extends GutTest
## Entrée en combat et retour à l'exploration sans coupure sèche : les gardes qui ont vu Kamé
## montrent un « ! » avant le rideau, les gardes battus s'effacent, Kamé vu en discrétion repart
## derrière le rideau d'encre.

const GUET: Dictionary = {"portee": 5.0, "demi_angle_deg": 35.0, "balayage_deg": 0.0,
	"contact": 1.4, "dos_deg": 110.0, "repit": 4.0}


func after_each() -> void:
	Settings.values.switches["mouvements_reduits"] = false


func _place(id: String = "jardins_fleuve") -> Place2D:
	var state := GameState.new()
	state.place = id
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_05": true}
	var place := Place2D.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


func _post(place: Place2D) -> Dictionary:
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.settings = GUET
	return field.posts.post({"id": "essai", "rencontre": "prologue_jardins", "regard_deg": 0.0,
		"terrain": {"centre": [0.0, 0.0]}})


func test_each_guard_shows_an_alert_mark_and_the_gaze_lights_up() -> void:
	var place := await _place()
	var g := _post(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.alert("essai")
	for body: Figure2D in g["figures"]:
		var mark := body.get_node_or_null("Alerte") as AlertMark2D
		assert_not_null(mark, "« ! » sur chaque garde")
		assert_lt(mark.position.y, -body.height_px, "au-dessus de sa tête")
	assert_almost_eq((g["cone"] as Polygon2D).vertex_colors[0].a, GuardPosts2D.ALERT_ALPHA, 0.001)


func test_the_alert_is_a_short_beat_before_the_curtain() -> void:
	var place := await _place()
	_post(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.with_curtain = true
	field.autoplay = true
	field.engage(field.posts.find("essai"), "normal")
	assert_true(field.busy)
	assert_false(place.hero.is_physics_processing(), "Kamé s'arrête tout de suite")
	assert_null(field.curtain, "le rideau attend la fin de l'alerte")
	await wait_seconds(GuardPosts2D.ALERT_SECONDS + 0.2)
	assert_not_null(field.curtain, "puis le rideau tombe")
	await wait_for_signal(field.engaged, 3.0)
	for body: Figure2D in field.posts.find("essai")["figures"]:
		assert_null(body.get_node_or_null("Alerte"), "les « ! » partent derrière le rideau")


func test_a_fight_without_posted_guards_skips_the_alert() -> void:
	var place := await _place()
	var field := place.get_node("Rencontres") as EncounterField2D
	field.with_curtain = true
	field.autoplay = true
	field.engage({"id": "ailleurs", "rencontre": "prologue_jardins"}, "normal")
	await wait_physics_frames(2)
	assert_not_null(field.curtain, "pas de garde posté : le rideau tombe sans attendre")


func test_calm_mode_shortens_the_alert_and_drops_the_pop() -> void:
	Settings.values.switches["mouvements_reduits"] = true
	var place := await _place()
	var g := _post(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	field.posts.alert("essai")
	var mark := ((g["figures"] as Array)[0] as Figure2D).get_node("Alerte") as AlertMark2D
	assert_eq(mark.scale, Vector2.ONE, "sans rebond")
	assert_lt(GuardPosts2D.ALERT_CALM_SECONDS, GuardPosts2D.ALERT_SECONDS)


func test_beaten_guards_fade_out_instead_of_vanishing() -> void:
	var place := await _place()
	var g := _post(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	var bodies: Array = (g["figures"] as Array).duplicate()
	field.posts.remove("essai", true)
	assert_true(field.posts.find("essai").is_empty(), "plus de poste")
	for body: Figure2D in bodies:
		assert_true(is_instance_valid(body) and not body.is_queued_for_deletion(), "encore là, en fondu")
	await wait_seconds(GuardPosts2D.FADE_SECONDS + 0.3)
	for body in bodies:
		assert_false(is_instance_valid(body), "puis effacés")


func test_removal_without_fade_is_immediate() -> void:
	var place := await _place()
	var g := _post(place)
	var field := place.get_node("Rencontres") as EncounterField2D
	var bodies: Array = (g["figures"] as Array).duplicate()
	field.posts.remove("essai")
	await wait_physics_frames(2)
	for body in bodies:
		assert_false(is_instance_valid(body))


func test_seen_while_sneaking_goes_back_behind_the_ink_curtain() -> void:
	var place := await _place("couloir_servantes")
	assert_not_null(place.stealth)
	place.stealth.with_curtain = true
	var guard: Dictionary = place.stealth.stealth.guards[0].state_at(0.0)
	var from := place.layout.to_px((guard.at as Vector2) + (guard.look as Vector2) * 2.0)
	place.hero.position = from
	await wait_physics_frames(3)
	assert_false(place.hero.is_physics_processing(), "Kamé s'arrête sous le rideau")
	assert_almost_eq(place.hero.position.distance_to(from), 0.0, 4.0, "il n'a pas encore bougé : l'écran n'est pas couvert")
	await wait_seconds(1.3)
	var start := place.layout.to_px(place.stealth.stealth.start)
	assert_almost_eq(place.hero.position.distance_to(start), 0.0, 2.0, "reparti du début")
	assert_true(place.hero.is_physics_processing(), "la main revient")
