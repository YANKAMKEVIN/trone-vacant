extends GutTest
## Ajouter le retrait de main ne décale ni les ancres ni les anciens repères 3D connus.
const ID := "ch14_palais_02_antichambre"

func test_known_numeric_3d_checkpoints_keep_their_canonical_step() -> void:
	var scene := StoryCatalog.shared().scene(ID)
	var versions: Array = DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[ID]
	var source: Dictionary = versions.filter(func(v: Dictionary) -> bool: return v.source == "d2a4df55")[0]
	var checked := 0
	for index in source.ancres.size():
		if not bool(source.valides[index]): continue
		for tag: String in source.tableaux[index]:
			assert_false(tag.is_empty(),"ce complément n'ajoute pas d'ambiguïté aux anciens repères 2D")
			var flags := {ScenePerformance.TABLEAU_FLAG:{"scene":ID,"prise":tag}}
			var at := StoryCheckpoint.resolve(scene,{"scene":ID,"index":index,"cinematique":true},flags)
			var actual: String = "fin" if at == scene.steps.size() else scene.checkpoints[at]
			assert_eq(actual,str(source.ancres[index]),"repère 3D "+str(index)+" / "+tag)
			checked += 1
	assert_gt(checked,10)

func test_old_main_2d_checkpoints_keep_their_unambiguous_mapping() -> void:
	var scene := StoryCatalog.shared().scene(ID)
	var versions: Array = DataFile.load_dict(StoryCheckpoint.LEGACY).scenes[ID]
	var source: Dictionary = versions.filter(func(v: Dictionary) -> bool: return v.source == "143ef044")[0]
	var checked := 0
	for index in source.ancres.size():
		if not bool(source.valides[index]): continue
		var at := StoryCheckpoint.resolve(scene,{"scene":ID,"index":index,"cinematique":true},{})
		var actual: String = "fin" if at == scene.steps.size() else scene.checkpoints[at]
		assert_eq(actual,str(source.ancres[index]),"ancien point 2D "+str(index))
		checked += 1
	assert_gt(checked,5)

func test_fall_end_uses_the_final_clip_flag_without_rewinding_other_deaths() -> void:
	var take := ScenePerformance.new()
	var frames := [
		{"temps":1.75,"position":[0,0],"yaw":0,"clip":"chute","clip_vitesse":.8},
		{"temps":3.6,"position":[0,0],"yaw":0,"clip":"chute","clip_fin":true}]
	assert_false(bool(take._sample(frames,3.59).clip_end))
	assert_true(bool(take._sample(frames,3.6).clip_end),"le dernier repère ne reste pas à mi-chute")
	frames[1].erase("clip_fin")
	var normal := take._sample(frames,3.6)
	assert_false(bool(normal.clip_end))
	assert_almost_eq(float(normal.clip_time),1.85,.0001,"les anciennes chutes non marquées gardent leur temps")
	take.free()
