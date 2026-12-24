extends GutTest

const BOT = preload("res://tools/qa/session_bot.gd")
const CASES := [
	["chapitre5_region", "savanes_region", 5, 6, "dormir", Vector2(4.9, 3.4)],
	["chapitre6_region", "lacs_region", 6, 7, "dormir_ch7", Vector2(-5.3, 11.4)],
	["chapitre7_region", "collines_region", 7, 8, "dormir", Vector2(7.8, 9)],
]
var _hero_flags: Dictionary


func before_each() -> void:
	_hero_flags = HeroNames.flags


func after_each() -> void:
	HeroNames.flags = _hero_flags


func test_each_finished_region_offers_its_real_next_chapter_at_the_fire() -> void:
	for row: Array in CASES:
		var state := Boot.debug_state(str(row[0]))
		state.flags["chapitre%d.fini" % row[2]] = true
		state.flags["ch%d.etape" % row[2]] = "fin"
		state.flags.erase("ch%d.etape" % row[3])
		ChapterCards.mark_seen(state.flags)
		var at: Vector2 = row[5]
		var layout := RoomLayout.load_place(str(row[1]))
		state.position = Vector3(at.x, layout.ground_y(at.x, at.y) + 0.1, at.y)
		var place := Place.create(state)
		add_child_autofree(place)
		await wait_physics_frames(5)
		var candidates := place.story.triggers.filter(func(t: Dictionary) -> bool: return t.id == str(row[4]))
		assert_eq(candidates.size(), 1)
		if not candidates.is_empty():
			var target: Array = candidates[0].position
			place.player.set_facing(PlayerMotor.facing_yaw(Vector2(target[0], target[1]) - at))
		await wait_physics_frames(3)
		assert_eq(place.story.offered_id(), str(row[4]), str(row[1]))
		assert_true(place.story.act(), "le vrai bouton de repos agit")
		assert_not_null(place.story.runner)
		if place.story.runner != null: assert_eq(place.story.runner.scene.id, "ch%d_00_raccord" % row[3])
		place.free()


func test_continuous_driver_walks_to_rest_but_direct_starts_keep_their_route() -> void:
	for row: Array in CASES:
		var next_id := "chapitre%d_region" % row[3]
		var journey := BotJourney.load_journey(next_id)
		var first := journey.current()
		var flags := {"chapitre%d.fini" % row[2]: true}
		BOT.bridge(journey, next_id, flags, str(row[1]))
		assert_eq(journey.current().place, str(row[1]))
		assert_has(journey.current().act_on, str(row[4]))
		assert_eq(journey.legs[1], first, "aucune étape du chapitre n'est supprimée")
		var direct := BotJourney.load_journey(next_id)
		BOT.bridge(direct, next_id, flags, direct.current().place)
		assert_eq(direct.current().place, first.place, "pas de retour arrière au départ direct")
