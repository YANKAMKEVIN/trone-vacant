extends GutTest
## Version des modèles de personnages chargée selon le niveau de graphismes (décision de Kevin du
## 15 décembre) : détaillée (`<nom>_haut.glb`) au haut quand elle existe, allégée sinon.

var _tier: String


func before_each() -> void:
	_tier = Graphics.tier


func after_each() -> void:
	# Le niveau seul : model_detail() ne lit que lui, le rendu n'est pas touché.
	Graphics.tier = _tier


func _ids() -> Array[String]:
	var ids: Array[String] = []
	for key: String in DataFile.load_dict(CharacterModel.PATH):
		if not key.begins_with("_"):
			ids.append(key)
	return ids


func test_tier_says_which_version_to_load() -> void:
	Graphics.tier = "haut"
	assert_eq(Graphics.model_detail(), ModelVariants.HIGH)
	Graphics.tier = "moyen"
	assert_eq(Graphics.model_detail(), ModelVariants.LIGHT)
	Graphics.tier = "bas"
	assert_eq(Graphics.model_detail(), ModelVariants.LIGHT)
	Graphics.tier = ""
	assert_eq(Graphics.model_detail(), ModelVariants.LIGHT, "sans niveau : la version du S21")


func test_s21_always_loads_the_declared_model() -> void:
	Graphics.tier = "moyen"
	for id in _ids():
		var path := String(CharacterModel.entry_of(id).model)
		assert_eq(CharacterModel.resolve(path), path, id)


func test_high_tier_loads_each_detailed_version_or_falls_back() -> void:
	Graphics.tier = "haut"
	for id in _ids():
		var path := String(CharacterModel.entry_of(id).model)
		var high := ModelVariants.high_path(path)
		var expected := high if ResourceLoader.exists(high) else path
		assert_eq(CharacterModel.resolve(path), expected, id)


func test_detailed_versions_play_the_same_clips() -> void:
	Graphics.tier = "haut"
	var checked := 0
	for id in _ids():
		var entry := CharacterModel.entry_of(id)
		if not ResourceLoader.exists(ModelVariants.high_path(String(entry.model))):
			continue
		checked += 1
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		assert_eq(body.model_path, ModelVariants.high_path(String(entry.model)), id)
		for usage: String in entry.clips:
			assert_true(body.player.has_animation(String(entry.clips[usage])), "%s : %s" % [id, usage])
	if checked == 0:
		pass_test("aucune version _haut encore livrée : les corps restent les versions du S21")


func test_light_body_records_its_file() -> void:
	Graphics.tier = "moyen"
	var body := CharacterModel.create("alma")
	add_child_autofree(body)
	assert_eq(body.model_path, String(CharacterModel.entry_of("alma").model))
