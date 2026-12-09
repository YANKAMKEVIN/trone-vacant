extends GutTest
## Toute donnée de `data/` se lit (le détail des schémas est dans tools/check_data.py).


func _json_files(dir: String) -> Array[String]:
	var found: Array[String] = []
	for sub in DirAccess.get_directories_at(dir):
		found.append_array(_json_files(dir.path_join(sub)))
	for file in DirAccess.get_files_at(dir):
		if file.ends_with(".json"):
			found.append(dir.path_join(file))
	return found


func test_every_data_file_parses() -> void:
	var files := _json_files("res://data")
	assert_true(files.size() >= 8)
	for path in files:
		assert_false(DataFile.load_dict(path).is_empty(), path)


func test_missing_file_is_empty() -> void:
	assert_eq(DataFile.load_dict("res://data/absent.json"), {})
	assert_push_error("Donnée introuvable")
