extends GutTest
## Gestes au bouton d'action dans le banc d'essai ([GestureLayer]).


func _place() -> Place:
	var state := GameState.from_dict(DataFile.load_dict("res://data/debug_start/banc_gestes.json"))
	ChapterCards.mark_seen(state.flags)  # pas de carton de chapitre sur le banc d'essai
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	return place


## Pose Kamé en (x, z) tourné vers (tx, tz), et rend l'offre du bouton.
func _stand(place: Place, at: Vector2, toward: Vector2) -> String:
	place.player.global_position = Vector3(at.x, place.player.global_position.y, at.y)
	place.player.set_facing(PlayerMotor.facing_yaw(toward - at))
	await wait_physics_frames(3)
	return place.story.offered_id()


func _do(place: Place) -> void:
	assert_true(place.story.act(), "le bouton agit")
	await wait_seconds(2.0)


func test_bench_has_its_passages() -> void:
	var place: Place = await _place()
	assert_not_null(place.gestures)
	assert_eq(place.gestures.offers.size(), 12, "cinq passages à double sens, le plané et l'accroche à sens unique")


func test_climb_then_jump_then_climb_down() -> void:
	var place: Place = await _place()
	var hero := place.player
	assert_eq(await _stand(place, Vector2(-5, -1.4), Vector2(-5, -4)), "geste_rebord")
	await _do(place)
	assert_almost_eq(hero.global_position.y, 1.2, 0.08, "sur le rebord")
	assert_almost_eq(hero.global_position.z, -3.4, 0.05)
	assert_true(hero.gesture.is_empty(), "geste fini, les commandes reviennent")
	assert_eq(await _stand(place, Vector2(-5, -4.9), Vector2(-5, -8)), "geste_vide")
	await _do(place)
	assert_almost_eq(hero.global_position.z, -8.0, 0.05, "de l'autre côté du vide")
	assert_almost_eq(hero.global_position.y, 1.2, 0.08)
	assert_eq(await _stand(place, Vector2(-5, -8.0), Vector2(-5, -5)), "geste_vide_retour")


func test_the_jump_plays_its_mixamo_clip() -> void:
	# Les clips d'exploration reciblés sont sur Kamé ; le saut joue le sien, puis le rend.
	var place: Place = await _place()
	var hero := place.player
	assert_gt(hero.model.clip_count, 0, "clips d'exploration reçus")
	await _stand(place, Vector2(-5, -1.4), Vector2(-5, -4))
	await _do(place)
	assert_eq(await _stand(place, Vector2(-5, -4.9), Vector2(-5, -8)), "geste_vide")
	assert_true(place.story.act())
	await wait_seconds(0.4)
	assert_eq(hero.model.clip_playing, "saut", "le clip du saut joue")
	assert_gt(hero.model.clip_weight, 0.9, "en plein saut, le clip mène le corps")
	await wait_seconds(1.0)
	assert_eq(hero.model.clip_weight, 0.0, "geste fini : la course reprend la main")


func test_no_offer_when_turning_your_back() -> void:
	var place: Place = await _place()
	assert_eq(await _stand(place, Vector2(0, -0.9), Vector2(0, 3)), "", "dos au tronc : rien")
	assert_eq(await _stand(place, Vector2(0, -0.9), Vector2(0, -3)), "geste_tronc")


func test_slide_under_the_branch_crouches_and_comes_back_up() -> void:
	var place: Place = await _place()
	var hero := place.player
	assert_eq(await _stand(place, Vector2(5, -1.0), Vector2(5, -4)), "geste_branche")
	assert_true(place.story.act())
	await wait_seconds(0.45)
	assert_false(hero.gesture.is_empty(), "en plein geste")
	assert_true(hero.forced_input == Vector2.INF and hero.velocity == Vector3.ZERO, "joystick sans effet")
	await wait_seconds(1.2)
	assert_almost_eq(hero.global_position.z, -4.0, 0.05, "passé sous la branche")
	assert_almost_eq(hero.global_position.y, 0.0, 0.08, "au sol")


func test_alma_follows_up_the_ledge() -> void:
	# Le compagnon reprend la hauteur des pas du héros : il monte sur le rebord, sans flotter.
	var place: Place = await _place()
	assert_not_null(place.followers, "Alma suit Kamé")
	await _stand(place, Vector2(-5, -0.2), Vector2(-5, -4))
	place.followers.snap()
	await _stand(place, Vector2(-5, -1.4), Vector2(-5, -4))
	await _do(place)
	place.player.forced_input = Vector2(0, 0.6)
	await wait_seconds(0.5)
	place.player.forced_input = Vector2.ZERO
	await wait_seconds(2.0)
	var alma: Node3D = place.followers.followers[0].body
	# Sa place est au bout de la montée du héros : sur le rebord, ou encore dans l'arc du geste.
	assert_between(alma.global_position.y, 1.1, 1.2 + float(GestureMotion.load_default().gesture("grimper").arc_m) + 0.02,
		"Alma est montée (%.2f m)" % alma.global_position.y)


func test_glide_from_the_tower_with_alma_breath() -> void:
	var place: Place = await _place()
	var hero := place.player
	hero.global_position = Vector3(-9, 3.0, -8.4)
	assert_eq(await _stand(place, Vector2(-9, -8.2), Vector2(-9, 4)), "geste_plane", "Alma est là : PLANER")
	assert_true(place.story.act())
	await wait_seconds(1.0)
	assert_true(hero.global_position.y > 1.5, "encore en l'air (%.2f m)" % hero.global_position.y)
	await wait_seconds(2.5)
	assert_almost_eq(hero.global_position.z, 4.0, 0.05, "posé 12 m plus loin")
	assert_almost_eq(hero.global_position.y, 0.0, 0.08, "au sol")
	assert_true(hero.gesture.is_empty())


func test_no_glide_without_alma() -> void:
	var place: Place = await _place()
	place.state.party.active = ["kame"] as Array[String]
	place.player.global_position = Vector3(-9, 3.0, -8.4)
	assert_eq(await _stand(place, Vector2(-9, -8.2), Vector2(-9, 4)), "", "Kamé seul : pas de souffle")


func test_passage_camera_dives_then_widens_then_returns() -> void:
	var place: Place = await _place()
	var rig := place.camera_rig
	var base := rig.arm.spring_length
	place.player.gesture_began.emit("sauter")  # le geste lui-même est joué plus bas
	await wait_seconds(0.5)
	assert_true(rig.in_passage)
	assert_almost_eq(rig.arm.spring_length, 7.5, 0.2, "plongée : la caméra recule")
	rig.end_passage()
	await wait_seconds(0.8)
	assert_almost_eq(rig.arm.spring_length, 9.5, 0.3, "plan large à l'arrivée")
	await wait_seconds(2.0)
	assert_false(rig.in_passage)
	assert_almost_eq(rig.arm.spring_length, base, 0.1, "le cadrage du joueur est rendu")
	assert_almost_eq(rig.arm.rotation.x, rig.pitch, 0.02)


func test_a_small_gesture_leaves_the_camera_alone() -> void:
	var place: Place = await _place()
	place.camera_rig.begin_passage("enjamber")
	assert_false(place.camera_rig.in_passage)


func test_grapple_signals_first_then_swings_on_a_rope() -> void:
	var place: Place = await _place()
	var hero := place.player
	assert_eq(await _stand(place, Vector2(9, 0.2), Vector2(9, -7.6)), "geste_accroche")
	var from := hero.global_position
	assert_not_null(place.get_node_or_null("PointAccroche"), "l'anneau d'ancrage est posé")
	assert_true(place.story.act())
	await wait_seconds(0.25)
	var glow: GrappleFx = hero.get_node("Accroche")
	assert_almost_eq(hero.global_position.z, from.z, 0.01, "le signal précède le mouvement")
	assert_gt(glow._glow.light_energy, 0.0, "le signal est allumé sur le héros")
	assert_false(glow._rope.visible, "pas encore de corde")
	await wait_seconds(0.55)
	assert_true(glow._rope.visible, "la corde est tendue pendant le balancier")
	assert_lt(hero.global_position.z, from.z - 0.3, "le héros est parti")
	await wait_seconds(2.5)
	assert_true(hero.gesture.is_empty())
	assert_almost_eq(hero.global_position.z, -7.6, 0.05, "arrivé sur la corniche")
	assert_false(glow._rope.visible, "la corde est rangée")
	assert_eq(glow._glow.light_energy, 0.0)


func test_forge_summit_has_its_grapple_shortcut_to_the_viewpoint() -> void:
	var state := GameState.from_dict({"place": "forge_sommet", "position": [8.0, 2.0, -21.2],
		"yaw": 0.0, "flags": {"prologue.fini": true}, "party": {"actifs": ["kame"]}})
	ChapterCards.mark_seen(state.flags)
	var place := Place.create(state)
	add_child_autofree(place)
	await wait_physics_frames(3)
	assert_not_null(place.gestures, "le lieu a ses passages")
	assert_true(place.gestures.offers.has("geste_raccourci_belvedere"))
	assert_not_null(place.get_node_or_null("PointAccroche"), "anneau d'ancrage posé")
	var tip := Vector2(15.8, -29.6)
	assert_almost_eq(place.gestures.floor_at(tip), 3.0, 0.35, "l'arrivée est sur le belvédère")


## Hauteur (m) du pied le plus bas au-dessus de l'origine du héros.
func _lowest_foot(hero: Player) -> float:
	var skeleton: Skeleton3D = hero.model.find_children("*", "Skeleton3D", true, false)[0]
	var lowest := INF
	for bone in ExplorationClips.FEET:
		var at := skeleton.global_transform * skeleton.get_bone_global_pose(skeleton.find_bone(bone))
		lowest = minf(lowest, at.origin.y - hero.global_position.y)
	return lowest


func test_the_hero_does_not_float_above_the_ledge_he_climbs() -> void:
	# Bug : le clip, pris en cours d'escalade, gardait les hanches hautes ; Kamé flottait
	# au-dessus du rebord, puis tombait d'un coup à la fin du geste.
	var place: Place = await _place()
	var hero := place.player
	await _stand(place, Vector2(-5, -1.4), Vector2(-5, -4))
	var standing := _lowest_foot(hero)
	assert_true(place.story.act(), "le bouton agit")
	await wait_until(func() -> bool: return float(hero.gesture.get("t", 1.0)) > 0.8, 4.0)
	assert_false(hero.gesture.is_empty(), "le geste joue encore")
	assert_almost_eq(_lowest_foot(hero), standing, 0.1, "un pied posé sur le rebord")
