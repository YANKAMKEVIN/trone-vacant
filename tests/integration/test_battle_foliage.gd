extends GutTest
## Les herbes qui traversaient les corps pendant le combat retrouvent leur état après celui-ci.


func test_the_real_forest_fight_clears_plants_without_moving_their_physical_bodies() -> void:
	var flags := HeroNames.flags
	var state := Boot.debug_state("chapitre1")
	state.place = "foret_brumes"
	state.position = Vector3(0, 0, 24)
	state.flags["ch1.etape"] = "foret"
	state.flags["recit.ch1_04_foret"] = true
	ChapterCards.mark_seen(state.flags)
	HeroNames.flags = state.flags
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(5)
	var field := place.get_node("Rencontres") as EncounterField
	field.autoplay = true
	field.engage(field.group("eclaireurs_1"), "normal")
	var foliage := field.battle_scene.stage.get_node_or_null("HerbesDuPremierPlan") as BattleFoliage
	assert_not_null(foliage, "les plantes de la vraie forêt sont reconnues")
	if foliage == null:
		HeroNames.flags = flags
		return
	assert_gt(foliage.grasses.size(), 0)
	var entry: Dictionary = foliage.grasses[0]
	var rest: Transform3D = entry.rest
	var patch: Vector2 = place.layout.trail.herbes[0].centre
	place.player.position = Vector3(patch.x, place.layout.ground_y(patch.x, patch.y), patch.y)
	var sight := place.watch_range(6.0)
	foliage._bend(1.0)
	var posed := BattleFoliage.bent(rest, 1.0)
	assert_lt(posed.basis.get_scale().y, rest.basis.get_scale().y * 0.4)
	assert_eq(posed.origin, rest.origin, "la touffe reste plantée au même endroit")
	assert_true(place.layout.trail.in_grass(patch), "la cachette logique existe toujours")
	assert_eq(place.watch_range(6.0), sight, "le guet ne change pas avec le rendu")
	foliage.free()
	assert_eq(BattleFoliage.bent(rest, 0.0), rest, "la pose de repos est exacte")
	HeroNames.flags = flags
