extends GutTest
## Les compagnons suivent Kamé dans les lieux peints, comme en 3D.


func after_each() -> void:
	Audio.stop_music()
	Audio.current_music = ""


func _place(active: Array[String], id: String = "cour_armes") -> Place2D:
	var state := GameState.new()
	state.place = id
	state.party.chief = "kame"
	state.party.active = active
	var place := Place2D.create(state)
	add_child_autofree(place)
	place.story.set_physics_process(false)
	return place


func _troop(place: Place2D) -> PartyFollowers2D:
	return place.get_node("Compagnons") as PartyFollowers2D


func test_companion_walks_behind_and_stops() -> void:
	var place := _place(["kame", "tidiane"] as Array[String])
	var troop := _troop(place)
	assert_eq(troop.followers.size(), 1)
	var body: Figure2D = troop.followers[0].body
	var start := body.position
	var walked := false
	place.hero.forced_input = Vector2(1, 0)
	for i in 70:
		await wait_physics_frames(1)
		walked = walked or body.walking
	place.hero.forced_input = Vector2.ZERO
	await wait_seconds(1.5)
	assert_true(walked, "il marche")
	assert_gt(body.position.distance_to(start), 50.0)
	assert_false(body.walking, "il s'arrête avec Kamé")
	var gap := place.hero.meters().distance_to(place.layout.to_m(body.position))
	assert_between(gap, 0.8, 2.2, "derrière lui, sans le toucher")
	assert_false(place.layout.blocked(body.position), "pas dans un mur")


func test_alone_or_without_art_nobody_follows() -> void:
	assert_eq(_troop(_place(["kame"] as Array[String])).followers.size(), 0)
	assert_eq(_troop(_place(["kame", "inconnu"] as Array[String])).followers.size(), 0)


func test_companion_joins_after_a_scene_and_hides_his_double() -> void:
	var place := _place(["kame"] as Array[String])
	place.state.party.active = ["kame", "tidiane"] as Array[String]
	place.story.scene_finished.emit("essai")
	var troop := _troop(place)
	assert_eq(troop.followers.size(), 1)
	var body: Figure2D = troop.followers[0].body
	troop._physics_process(0.016)
	assert_true(body.visible)
	var double := Figure2D.create(body.who, 100.0)
	place.world.add_child(double)
	place.cast.append({"si": "", "figure": double, "id": "double"})
	troop._physics_process(0.016)
	assert_false(body.visible, "le récit montre déjà ce personnage")


## Défaut vu le 14/12 : Tidiane disait « Reste près de moi » puis restait planté à l'entrée.
func test_tidiane_walks_with_kame_in_the_forest() -> void:
	var state := GameState.new()
	state.place = "foret_brumes"
	state.flags["ch1.etape"] = "foret"
	var place := Place2D.create(state)
	add_child_autofree(place)
	place.story.set_physics_process(false)
	var tidiane := place.member("tidiane_foret")
	assert_eq(_troop(place).followers.size(), 1)
	place.hero.position += Vector2(0, -500)
	await wait_physics_frames(5)
	assert_true(tidiane.visible)
	assert_lt(place.hero.meters().distance_to(place.layout.to_m(tidiane.position)), 3.0)
