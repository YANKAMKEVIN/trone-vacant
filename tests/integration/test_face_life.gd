extends GutTest
## Visages vivants ([FaceLife]) : clignement, bouche qui suit les mots, humeur ; repères de chaque visage HD.


func _face(id: String) -> FaceLife:
	var body := CharacterModel.create(id)
	add_child_autofree(body)
	var life := FaceLife.of(body)
	life.set_process(false)
	return life


func test_every_hd_face_has_sane_marks() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	var seen := 0
	for id: String in models:
		if not models[id] is Dictionary or not str(models[id].get("model", "")).ends_with(".glb"):
			continue
		var scene := (load(str(models[id].model)) as PackedScene).instantiate()
		if scene.find_child(SkinLook.FACE_NODE, true, false) != null:  # (les corps d'un bloc suivront)
			seen += 1
			var marks: Dictionary = (FaceLife.data().visages as Dictionary).get(str(models[id].model).get_file().get_basename(), {})
			assert_false(marks.is_empty(), id + " : visage HD sans repères (mimiques.json)")
			if not marks.is_empty():
				assert_lt(float(marks.oeil_g[1]), float(marks.bouche[0]), id + " : œil gauche à gauche de la bouche")
				assert_gt(float(marks.oeil_d[0]), float(marks.bouche[0]), id + " : œil droit à droite")
				assert_lt(float(marks.sourcils[0]), float(marks.oeil_g[2]), id + " : sourcil au-dessus de l'œil")
				assert_gt(float(marks.bouche[2]), float(marks.oeil_g[2]), id + " : bouche sous les yeux")
		scene.free()
	assert_gte(seen, 14)


func test_projected_marks_stay_on_the_face() -> void:
	for id: String in FaceLife.data().visages:
		var marks: Dictionary = FaceLife.data().visages[id]
		assert_true(ResourceLoader.exists("res://assets/personnages/%s/%s.glb" % [id, id]), id)
		if not marks.get("projete", false):
			continue
		assert_between(float(marks.bouche[2]), -0.1, 0.01, id + " : bouche près de l'os de la tête")
		if marks.has("oeil_g"):
			assert_lt(float(marks.oeil_g[2]), float(marks.bouche[2]) - 0.02, id + " : yeux au-dessus de la bouche")
			assert_lt(float(marks.sourcils[0]), float(marks.oeil_g[2]) - 0.005, id)
			assert_lt(float(marks.oeil_g[1]), float(marks.oeil_d[0]), id)


func test_moods_match_the_staging() -> void:
	for mood: String in DialogueCut.shared().humeurs:
		assert_true((FaceLife.data().humeurs as Dictionary).has(mood), mood)


func test_eyes_blink_and_open_again() -> void:
	var life := _face("kame_adulte")
	var closed := 0
	var open := 0
	for i in 60 * 12:
		life.advance(1.0 / 60.0)
		closed += 1 if life.now.x > 0.95 else 0
		open += 1 if life.now.x < 0.05 else 0
	assert_between(closed, 4, 80, "deux à cinq clignements en 12 s")
	assert_gt(open, 600)


func test_the_mouth_moves_only_while_words_are_written() -> void:
	var life := _face("alma_adulte")
	life.talking = true
	var widest := 0.0
	for i in 60:
		life.advance(1.0 / 60.0)
		widest = maxf(widest, life.now.w)
	assert_gt(widest, 0.25)
	life.talking = false
	for i in 30:
		life.advance(1.0 / 60.0)
	assert_lt(life.now.w, 0.01)


func test_a_mood_settles_then_leaves_and_two_twins_do_not_share_it() -> void:
	var one := _face("sekou")
	var two := _face("sekou")
	one.feel("colere")
	for i in 90:
		one.advance(1.0 / 60.0)
		two.advance(1.0 / 60.0)
	assert_gt(one.now.z, 0.9)
	assert_almost_eq(two.now.z, 0.0, 0.01)
	assert_eq((one.mesh.get_instance_shader_parameter("mimique") as Vector4).z, one.now.z)
	one.rest()
	assert_eq(one.now, Vector4.ZERO)


func test_bodies_without_an_hd_face_keep_their_look() -> void:
	var body := CharacterModel.create("chasseur_pieges")
	add_child_autofree(body)
	assert_null(FaceLife.of(body))


func test_eyes_turn_toward_the_person_and_ignore_what_is_behind() -> void:
	assert_gt(FaceLife.gaze_to(Vector3(1, 0, 1)).x, 0.3, "vers sa gauche")
	assert_lt(FaceLife.gaze_to(Vector3(-1, 0, 1)).x, -0.3)
	assert_lt(FaceLife.gaze_to(Vector3(0, 1, 1)).y, -0.2, "vers le haut")
	assert_eq(FaceLife.gaze_to(Vector3(0.1, 0, -1)), Vector2.ZERO, "personne ne louche derrière soi")
	var life := _face("kame_adulte")
	await wait_physics_frames(2)
	var left := life.skeleton.global_basis * Vector3(1, 0, 1)
	life.look(life.mesh.global_position + Vector3.UP * 1.6 + left * 2.0)
	for i in 40:
		life.advance(1.0 / 60.0)
	assert_gt(life.gaze.x, 0.2)


## Corps sans visage HD : le visage est retrouvé d'après l'os de la tête, où que soit le personnage.
func test_a_one_piece_body_finds_its_face_from_its_head_bone() -> void:
	var life := _face("massamba")
	assert_true(life.projected)
	var body := life.mesh.get_parent()
	while not body is CharacterModel:
		body = body.get_parent()
	(body as Node3D).position = Vector3(12, 3, -40)
	(body as Node3D).rotation.y = 1.3
	await wait_physics_frames(2)
	var sk := life.skeleton
	var head := sk.global_transform * sk.get_bone_global_pose(DialoguePose.bone_of(sk, "Head"))
	var nose := life.head_space() * (head * (sk.get_bone_global_rest(DialoguePose.bone_of(sk, "Head")).basis.inverse() * Vector3(0, 0.03, 0.09)))
	assert_almost_eq(nose, Vector3(0, 0.03, 0.09), Vector3.ONE * 0.002)


## Le 23/12, turbans, bandeaux et casques couvraient les yeux ou flottaient : ils sont mesurés sur le crâne.
func test_headgear_rests_on_the_skull_above_the_eyes() -> void:
	for id: String in ["massamba", "deserteur_chef", "lancier_veteran"]:
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var sk := body.skeleton
		var head := sk.global_transform * sk.get_bone_global_rest(DialoguePose.bone_of(sk, "Head"))
		var eyes := body.global_transform.affine_inverse() * head.origin + Vector3(0, 0.066, 0)
		var lowest := 9.0
		for holder: Node in sk.get_children():
			if holder is BoneAttachment3D and (holder as BoneAttachment3D).bone_name.ends_with("Head"):
				for mesh: MeshInstance3D in holder.find_children("*", "MeshInstance3D", true, false):
					for v: Vector3 in mesh.mesh.get_faces():
						var at := body.global_transform.affine_inverse() * (mesh.global_transform * v)
						if at.z < eyes.z - 0.05 and absf(at.x) < 0.04:
							lowest = minf(lowest, at.y)
		assert_between(lowest, eyes.y + 0.008, eyes.y + 0.09, id + " : devant, au-dessus des yeux")


## Entraînement relancé (23/12) : le corps retiré de la scène reçoit encore une mise à jour de son squelette.
func test_a_body_taken_off_the_scene_asks_nothing_of_the_world() -> void:
	var body := CharacterModel.create("berger")
	add_child(body)
	var life := FaceLife.of(body)
	life._near = true
	remove_child(body)
	life.skeleton.skeleton_updated.emit()
	assert_engine_error_count(0)
	body.free()


func test_a_tableau_can_hold_the_lids_closed_without_a_blink_reopening_them() -> void:
	var life := _face("essomba")
	life.closed_lids = 1.0
	var least := 1.0
	for i in 180:
		life.advance(1.0 / 60.0)
		least = minf(least, life.now.x)
	assert_gt(least, .99)
	life.rest()
	assert_eq(life.now.x, 1.0, "sortir du champ ne rouvre pas les yeux")
	life.closed_lids = 0.0
	for i in 120:
		life.advance(1.0 / 60.0)
		least = minf(least, life.now.x)
	assert_lt(least, .05, "le verrou retiré, le visage retrouve ses clignements")


func test_koffi_keeps_a_restrained_mouth_without_flattening_joy_or_other_faces() -> void:
	var koffi:=_face("koffi")
	var other:=_face("berger")
	koffi.feel("");other.feel("")
	koffi.advance(.25);other.advance(.25)
	assert_lt(koffi.smile,-.2,"le repos peint ne conserve pas le sourire pendant l'avertissement")
	assert_almost_eq(other.smile,0.,.001,"aucune correction générale des autres visages")
	assert_almost_eq(float(koffi.mesh.get_instance_shader_parameter("sourire")),koffi.smile,.001)
	koffi.feel("joie");other.feel("joie")
	koffi.advance(.25);other.advance(.25)
	assert_gt(koffi.smile,.1,"la joie reste un sourire, pas une bouche figée")
	assert_gt(other.smile,koffi.smile,"la correction appartient au modèle, pas au matériau partagé")
	koffi.feel("peur");koffi.advance(.25)
	assert_between(koffi.smile,-1.,-.3,"la bouche reste bornée pendant la parole inquiète")
