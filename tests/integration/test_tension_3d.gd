extends GutTest
## Sous-titres des sons et tension de la discrétion en 3D : la barre est attachée au boot (elle survit
## aux voyages) et la couche de tension suit le soldat du couloir des servantes, avec le même
## [TensionMix] que la 2D. Aucun son réel : `with_sound` est faux.

var captions: Array[String] = []


func before_each() -> void:
	captions = []
	SoundCaptions.sink = func(text: String, _seconds: float) -> void: captions.append(text)
	SoundCaptions.clock = func() -> float: return 100.0
	SoundCaptions.enabled = func() -> bool: return true
	SoundCaptions._last = {}


func after_each() -> void:
	SoundCaptions.sink = Callable()
	SoundCaptions.clock = Callable()
	SoundCaptions.enabled = Callable()
	SoundCaptions._last = {}
	Engine.time_scale = 1.0


func _corridor(at: Vector3) -> Place:
	var state := GameState.new()
	state.place = "couloir_servantes"
	state.position = at
	state.flags = {"eclairage": "nuit", "prologue.en_cours": true, "recit.prologue_05": true}
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	place.tension.with_sound = false
	# Temps maîtrisé par le test : ni ronde ni tension ne tournent d'elles-mêmes (pas de « vu » surprise).
	place.tension.set_physics_process(false)
	place.get_node("Discretion").set_physics_process(false)
	return place


func test_the_boot_attaches_the_caption_bar_and_keeps_it_when_the_place_is_cleared() -> void:
	var boot: Boot = load("res://game/boot/boot.tscn").instantiate()
	boot.slot_override = "test_sous_titres_3d"
	add_child_autofree(boot)
	await wait_physics_frames(2)
	var bar := boot.get_node_or_null("SousTitresSons") as SoundCaptionBar
	assert_not_null(bar, "la barre est au boot 3D")
	assert_true(SoundCaptions.sink.is_valid(), "les légendes ont un afficheur")
	boot._clear()
	await wait_physics_frames(2)
	assert_not_null(boot.get_node_or_null("SousTitresSons"), "elle survit au lieu quitté")
	Saves.open("partie")


func test_the_caption_setting_is_respected_in_3d() -> void:
	var bar := SoundCaptionBar.attach(self)
	autofree(bar)
	await wait_physics_frames(2)
	Settings.values.switches["mouvements_reduits"] = true
	SoundCaptions.enabled = func() -> bool: return false
	assert_false(SoundCaptions.announce("alerte"), "réglage coupé : rien")
	assert_eq(bar.stack.get_child_count(), 0)
	SoundCaptions.enabled = func() -> bool: return true
	assert_true(SoundCaptions.announce("alerte"))
	assert_eq(bar.stack.get_child_count(), 1)


func test_the_corridor_guard_raises_the_tension_then_it_falls_back() -> void:
	var place := await _corridor(Vector3(0, 0, 12.5))
	var layer := place.tension
	assert_not_null(layer, "le passage discret a sa couche de tension")
	assert_eq(layer.guards().size(), 1)
	var guard := layer.guards()[0] as Dictionary
	place.player.global_position = Vector3((guard.at as Vector2).x + 1.0, 0, (guard.at as Vector2).y)
	for i in 120:
		layer.tick(0.05)
	assert_gt(layer.mix.level, 0.5, "le soldat tout près : la tension monte")
	place.player.global_position = Vector3(0, 0, 40.0)
	for i in 400:
		layer.tick(0.05)
	assert_lt(layer.mix.level, 0.05, "loin de lui : elle retombe")


func test_the_guard_steps_show_one_caption_near_hero() -> void:
	var place := await _corridor(Vector3(0, 0, 12.5))
	var layer := place.tension
	var guard := layer.guards()[0] as Dictionary
	place.player.global_position = Vector3((guard.at as Vector2).x + 2.0, 0, (guard.at as Vector2).y)
	# Le soldat marche pendant ses pauses seulement par intervalles : on avance l'horloge de ronde.
	var heard := 0
	for i in 200:
		place.get_node("Discretion").stealth.time += 0.1
		layer.tick(0.1)
		heard = layer.steps_heard
		if heard > 0:
			break
	assert_gt(heard, 0, "un garde en ronde qui marche près de Kamé fait entendre ses pas")
	assert_eq(captions.count("Des pas de garde se rapprochent"), 1, "une seule mention (délai de grâce)")


func test_the_tension_is_silent_once_the_passage_is_done() -> void:
	var place := await _corridor(Vector3(0, 0, 12.5))
	var layer := place.tension
	place.get_node("Discretion").stealth.time = 0.0
	place.state.flags["prologue.couloir_traverse"] = true
	for i in 40:
		layer.tick(0.1)
	assert_eq(layer.mix.level, 0.0, "passage fini : couche muette")
	assert_true(layer.guards().is_empty())


func test_caught_rings_the_bell_only_where_the_data_says_so() -> void:
	var played: Array[String] = []
	SoundCues.sink = func(id: String) -> void: played.append(id)
	var place := await _corridor(Vector3(0, 0, 12.5))
	var field := place.get_node("Discretion") as StealthField
	field._on_caught()
	assert_eq(played, [] as Array[String], "couloir_servantes n'a pas de cloche dans declencheurs.json")
	SoundCues.sink = Callable()
