extends GutTest
## Chapitre 1 : chaque réplique porte une humeur (sinon le buste garde le sourire neutre : retour
## de Kevin sur Tidiane qui crie « Reviens ! » en souriant) et chaque étape pose un objectif.


func _scenes() -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at("res://data/recit/scenes"):
		if f.begins_with("ch1_") and f.ends_with(".json"):
			out.append("res://data/recit/scenes/" + f)
	return out


func test_every_spoken_line_has_a_mood() -> void:
	var count := 0
	for path in _scenes():
		for step: Dictionary in DataFile.load_dict(path).get("etapes", []):
			if step.has("dit"):
				count += 1
				assert_true(step.has("humeur"), "%s : %s" % [path.get_file(), str(step.texte).left(40)])
	assert_gt(count, 50)


func test_every_step_change_sets_an_objective() -> void:
	for path in _scenes():
		var steps: Array = DataFile.load_dict(path).get("etapes", [])
		var changes := steps.any(func(s: Dictionary) -> bool: return s.get("pose", {}).has("ch1.etape") and s.pose["ch1.etape"] != "fin")
		if changes:
			assert_true(steps.any(func(s: Dictionary) -> bool: return s.has("objectif")), path.get_file())


func _lines(scene: String) -> String:
	var out := ""
	for step: Dictionary in DataFile.load_dict("res://data/recit/scenes/%s.json" % scene).get("etapes", []):
		out += str(step.get("texte", "")) + "\n"
	return out


## Décisions de Kevin du 16/12 : le Tambour Noir est défini une fois dans le chapitre 1 ; Sékou
## reconnaît Kamé et son père [D].
func test_black_drum_is_defined_and_sekou_knows_kame() -> void:
	var all := ""
	for path in _scenes():
		all += _lines(path.get_file().get_basename())
	assert_true(all.contains("Tambour Noir"), "l'armée d'Essomba est nommée")
	assert_true(_lines("ch1_05_marchand").contains("son armée, le Tambour Noir"))
	assert_true(_lines("ch1_02_foyer").contains("yeux de ton père"), "Sékou reconnaît Kamé")
