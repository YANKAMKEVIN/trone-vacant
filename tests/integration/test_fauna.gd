extends GutTest
## Faune ambiante posée dans les lieux (lot F1) : présente en plein air et absente en intérieur,
## sans collision, accordée au moment, qui réagit à Kamé, et tenue dans le budget du S21.

## Triangles de faune au plus au niveau moyen (bêtes et vols du bestiaire, petits corps) [D].
const MOYEN_TRIANGLES: int = 60000


func after_each() -> void:
	Graphics.apply(Graphics.tiers.pick(OS.get_model_name(), false))


func _place(id: String, moment: String, flags: Dictionary = {}) -> Place:
	var state := GameState.new()
	state.place = id
	state.moment = moment
	state.flags = flags
	state.position = RoomLayout.load_place(id).spawn
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_process_frames(3)
	return place


func _kinds(place: Place) -> Array[String]:
	var out: Array[String] = []
	for g in place.fauna.groups:
		out.append(String(g.espece))
	return out


func test_outdoor_places_have_fauna_and_indoor_places_do_not() -> void:
	var place := await _place("bergeries", "jour")
	assert_not_null(place.fauna, "les bergeries ont leur faune")
	assert_has(_kinds(place), "belier")
	assert_gt(place.fauna.members.size(), 0)
	place.free()
	var inside := await _place("salle_du_trone", "")
	assert_null(inside.fauna, "pas de faune dans la salle du trône")
	inside.free()


func test_fauna_follows_the_moment() -> void:
	var day := await _place("lisiere", "jour")
	assert_does_not_have(_kinds(day), "chauve_souris")
	day.free()
	var night := await _place("lisiere", "nuit")
	assert_has(_kinds(night), "chauve_souris")
	night.free()


func test_enemy_beasts_are_not_repeated_as_fauna() -> void:
	var quiet := await _place("lisiere", "jour")
	var calm := _kinds(quiet)
	quiet.free()
	var fight := await _place("lisiere", "jour", {"ch8.etape": "lisiere"})
	if not FaunaLayer.enemy_models(fight).has("singe"):
		pass_test("pas de singe posté dans cette version")
	else:
		assert_does_not_have(_kinds(fight), "singe", "les singes ennemis ne sont pas en faune")
	fight.free()
	assert_true(calm.size() > 0)


func test_fauna_has_no_collision_and_no_shadow_on_the_s21() -> void:
	Graphics.apply("moyen")
	for id in ["bergeries", "gue_hippopotames", "mbanda", "lisiere"]:
		var place := await _place(id, "matin")
		if place.fauna == null:
			place.free()
			continue
		assert_eq(place.fauna.find_children("*", "CollisionShape3D", true, false).size(), 0, id)
		for mesh in place.fauna.find_children("*", "GeometryInstance3D", true, false):
			assert_eq((mesh as GeometryInstance3D).cast_shadow,
				GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "%s : %s" % [id, mesh.name])
		var stats := SceneStats.collect(place.fauna)
		assert_lte(int(stats.triangles), MOYEN_TRIANGLES, "%s : %s" % [id, stats])
		place.free()


func test_beasts_flee_when_kame_comes_close() -> void:
	Graphics.apply("haut")
	var place := await _place("bergeries", "jour")
	var beast: FaunaBeast = null
	for m in place.fauna.members:
		if m is FaunaBeast:
			beast = m
			break
	assert_not_null(beast, "un bélier posé")
	if beast == null:
		return
	var start := beast.mind.position
	place.player.global_position = Vector3(start.x - 2.0, place.player.global_position.y, start.y)
	await wait_process_frames(2)
	assert_eq(beast.mind.state, FaunaMind.State.FLEE, "il fuit Kamé")
	await wait_process_frames(40)
	assert_gt(beast.mind.position.distance_to(start), 0.5, "il s'est éloigné")
	place.free()


func test_place_still_builds_identically_twice() -> void:
	var a := await _place("mbanda", "jour")
	var first: Array[Vector3] = []
	for m in a.fauna.members:
		first.append(m.position)
	a.free()
	var b := await _place("mbanda", "jour")
	assert_eq(b.fauna.members.size(), first.size())
	for i in mini(first.size(), b.fauna.members.size()):
		if b.fauna.members[i] is FaunaBeast:
			assert_almost_eq(b.fauna.members[i].position, first[i], Vector3.ONE * 0.5)
	b.free()
