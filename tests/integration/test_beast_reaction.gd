extends GutTest
## Bêtes au combat ([BeastReaction]) : repoussées par le coup, puis couchées sur le flanc (elles
## tremblaient sur place et finissaient aplaties, bug vu le 23/12).


func _beast(id: String) -> Node3D:
	var figure := Node3D.new()
	add_child_autofree(figure)
	figure.add_child(CharacterModel.create(id))
	return figure


func _spot(figure: Node3D, bone: String) -> Vector3:
	var sk := (figure.get_child(0) as CharacterModel).skeleton
	return sk.global_transform * sk.get_bone_global_pose(sk.find_bone(bone)).origin


func test_every_family_of_beasts_reacts_and_objects_do_not() -> void:
	for id: String in ["hyene", "couleuvre", "aigle_cretes"]:
		assert_not_null(BeastReaction.of(_beast(id)), id)
	for id: String in ["mannequin_paille", "treuil", "sekou"]:
		assert_null(BeastReaction.of(_beast(id)), id)


func test_a_blow_pushes_the_body_away_then_it_comes_back() -> void:
	var figure := _beast("sanglier")
	await wait_physics_frames(2)
	var seen := [0.0]
	var sk := (figure.get_child(0) as CharacterModel).skeleton
	var rest := _spot(figure, "bete_bassin").x
	sk.skeleton_updated.connect(func() -> void: seen[0] = maxf(seen[0], _spot(figure, "bete_bassin").x - rest))
	var reaction := BeastReaction.of(figure)
	reaction.hit(figure.global_position + Vector3(-3, 0, 0), true, 1.0, false)
	await wait_physics_frames(60)
	assert_gt(float(seen[0]), 0.15, "repoussé loin de l'attaquant")
	assert_false(reaction.active, "puis plus aucun calcul")
	assert_eq(figure.position, Vector3.ZERO, "sa place dans le combat ne bouge pas")


func test_a_fallen_beast_lies_on_its_side_until_it_stands_up() -> void:
	var figure := _beast("hyene")
	await wait_physics_frames(2)
	var reaction := BeastReaction.of(figure)
	var lowest := [9.0]
	var sk := (figure.get_child(0) as CharacterModel).skeleton
	var standing := _spot(figure, "bete_poitrine").y
	reaction.hit(Vector3(-3, 0, 0), false, 1.0, false)
	reaction.drop(1.0)
	sk.skeleton_updated.connect(func() -> void: lowest[0] = _spot(figure, "bete_poitrine").y)
	await wait_physics_frames(70)
	assert_lt(float(lowest[0]), standing * 0.6, "couchée")
	assert_gt(float(lowest[0]), 0.05, "sur le sol, pas dessous")
	assert_eq(figure.scale, Vector3.ONE, "jamais aplatie")
	reaction.stand()
	assert_false(reaction.active)
	assert_true((figure.get_child(0) as CharacterModel).player.is_playing())


func test_the_fall_starts_slow_and_ends_flat() -> void:
	assert_almost_eq(BeastReaction.tumble(0.0), 0.0, 0.001)
	assert_lt(BeastReaction.tumble(0.3), 0.3)
	assert_almost_eq(BeastReaction.tumble(1.0), 1.0, 0.001)
