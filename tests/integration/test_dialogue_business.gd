extends GutTest
## Ce qu'une réplique demande aux corps ([DialogueBusiness]) : Tchami à terre quand le texte le
## dit, le léopard dans la brume, le compagnon qui ne colle plus à l'épaule de Kamé.

const Witnesses := preload("res://tools/capture/dialogue_witnesses.gd")


## Le lieu du témoin, le héros posé à l'écart du déclencheur : aucune scène ne joue d'elle-même.
func _place(label: String, at: Vector2) -> Place:
	for witness: Dictionary in Witnesses.load_all():
		if Witnesses.label_of(witness) == label:
			var state := Witnesses.state_for(witness)
			state.position = Vector3(at.x, 0.0, at.y)
			var place := Place.create(state)
			add_child_autofree(place)
			await wait_physics_frames(10)
			assert_false(place.story.is_playing(), "aucune scène en cours")
			return place
	return null


func _head(place: Place, id: String) -> float:
	var body := StagingCast.find(place, place.story.cast, id)
	var at := StagingCast.face_of(body, 1.48)
	return at.y - place.layout.ground_y(at.x, at.z)


func test_the_man_said_to_be_down_is_down_until_the_scene_ends() -> void:
	var place := await _place("ch2_08_tchami", Vector2(2.8, 10.0))
	var business := DialogueBusiness.new()
	assert_gt(_head(place, "tchami"), 1.4, "debout au départ")
	business.apply(place, place.story.cast, {"au_sol": "tchami"})
	await wait_physics_frames(3)
	assert_lt(_head(place, "tchami"), 0.7, "à terre : la tête est près du sol")
	assert_true(business.is_down("tchami"))
	var model: CharacterModel = StagingCast.find(place, place.story.cast, "tchami").model
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	# Les modificateurs de squelette sont défaits après chaque image : on lit le crâne pendant.
	var crown := [-1.0]
	var read := func() -> void:
		var head := skeleton.find_bone("mixamorig_Head")
		crown[0] = (skeleton.global_transform * skeleton.get_bone_global_pose(head)).basis.y.normalized().y
	skeleton.skeleton_updated.connect(read)
	await wait_process_frames(3)
	skeleton.skeleton_updated.disconnect(read)
	assert_gt(crown[0], -0.3, "le crâne ne plonge pas sous le sol : on voit un visage")
	business.clear()
	await wait_seconds(0.5)
	assert_gt(_head(place, "tchami"), 1.4, "relevé après la scène")


func test_the_companion_steps_aside_and_stays_there() -> void:
	var place := await _place("ch2_08_tchami", Vector2(2.8, 10.0))
	var follower: Dictionary = place.followers.followers[0]
	var body: Node3D = follower.body
	var before := body.global_position
	var business := DialogueBusiness.new()
	business.apply(place, place.story.cast, {"ecarter": {"tidiane": 0.7}})
	await wait_physics_frames(10)
	var moved := Vector2(body.global_position.x - before.x, body.global_position.z - before.z)
	assert_almost_eq(moved.length(), 0.7, 0.1)
	business.clear()
	assert_false(follower.has("ecart"))


func test_an_extra_lasts_one_line() -> void:
	var place := await _place("ch1_06_leopard", Vector2(0.8, 6.0))
	var business := DialogueBusiness.new()
	var extra := {"corps": "leopard_brumes", "position": [0, -4], "depuis_heros": true}
	business.apply(place, place.story.cast, {"figurants": [extra]})
	var shown := place.get_node_or_null("Figurant") as Node3D
	assert_not_null(shown, "le léopard est là")
	assert_almost_eq(shown.position.z, place.player.global_position.z - 4.0, 0.01)
	business.apply(place, place.story.cast, {})
	await wait_process_frames(2)
	assert_null(place.get_node_or_null("Figurant"), "la brume l'efface")
