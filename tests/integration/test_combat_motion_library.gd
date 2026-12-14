extends GutTest


func test_variants_change_bone_tracks_without_mutating_the_base_clip() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	var base := body.player.get_animation("combat/incantation")
	var track := 0
	while (track < base.get_track_count()
			and not String(base.track_get_path(track)).ends_with("RightArm")):
		track += 1
	assert_lt(track, base.get_track_count())
	var before := base.rotation_track_interpolate(track, 0.93)
	var value := BattleMotions.usage("foudre", "baton", "incantation")
	var name := CombatMotionLibrary.prepare(value, body.player, body.skeleton)
	var animation := body.player.get_animation(name)
	assert_false(name.is_empty())
	assert_false(animation == base)
	assert_gt(before.angle_to(animation.rotation_track_interpolate(track,
		BattleMotions.impact(value))), 0.1, "le bras est réellement différent au contact")
	assert_eq(base.rotation_track_interpolate(track, 0.93), before)
	assert_almost_eq(body.combat_impact(value), BattleMotions.impact(value), 0.001)


func test_native_creature_variants_use_their_own_rig() -> void:
	var body := CharacterModel.create("sanglier")
	add_child_autofree(body)
	var value := BattleMotions.usage("boutoir", "", "bond")
	assert_gt(body.play_combat(value), 0.0)
	assert_almost_eq(body.combat_impact(value), BattleMotions.impact(value, "quadrupede"), 0.001)


func test_cache_stays_bounded_and_keeps_the_playing_clip() -> void:
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	var first := BattleMotions.usage("soin", "baton", "incantation")
	body.play_combat(first)
	var active := CombatClips.LIBRARY + "/" + BattleMotions.clip_name(first)
	for beat in 30:
		var value := BattleMotions.usage("foudre", "baton", "incantation", beat)
		assert_false(CombatMotionLibrary.prepare(value, body.player, body.skeleton).is_empty())
	assert_true(body.player.has_animation(active), "le geste en cours survit à l'éviction")
	assert_eq((body.player.get_meta("gestes_recents") as Array).size(),
		int(BattleMotions.data().cache_max))
