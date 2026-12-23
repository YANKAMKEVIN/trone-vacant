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
		if scene.find_child(SkinLook.FACE_NODE, true, false) != null:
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
	var body := CharacterModel.create("kouassi")
	add_child_autofree(body)
	assert_null(FaceLife.of(body))
