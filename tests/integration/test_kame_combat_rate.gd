extends GutTest
## Mesure la pose réellement échantillonnée, pas seulement la valeur d'un paramètre d'arbre.


func _body() -> KameModel:
	var body := KameModel.new()
	add_child_autofree(body)
	body.tree.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	body.feet.influence = 0.0
	var sk := body.skeleton
	var hips := sk.find_bone(CombatClips.HIPS)
	var rest := sk.get_bone_rest(hips).origin
	var animation := Animation.new()
	animation.length = 1.0
	var track := animation.add_track(Animation.TYPE_POSITION_3D)
	var root := body.player.get_node(body.player.root_node)
	animation.track_set_path(track, NodePath("%s:%s" % [root.get_path_to(sk), CombatClips.HIPS]))
	animation.position_track_insert_key(track, 0.0, rest)
	animation.position_track_insert_key(track, 1.0, rest + Vector3.RIGHT)
	var library := body.player.get_animation_library(CombatClips.LIBRARY)
	library.remove_animation("frappe_lance")
	library.add_animation("frappe_lance", animation)
	return body


func test_combat_samples_the_same_pose_at_the_same_scaled_contact_time() -> void:
	for rate in [1.0, 1.5, 2.0]:
		var body := _body()
		var hips := body.skeleton.find_bone(CombatClips.HIPS)
		var rest := body.skeleton.get_bone_rest(hips).origin
		assert_almost_eq(body.play_combat("frappe_lance", rate), 1.0 / rate, 0.001)
		body.tree.advance(0.0)
		for frame in 24:
			body.tree.advance(1.0 / (60.0 * rate))
		var sampled := body.skeleton.get_bone_pose_position(hips) - rest
		assert_almost_eq(sampled.x, 0.4, 0.025,
			"à ×%s, le corps doit atteindre le contact dans le même temps que le directeur" % rate)
