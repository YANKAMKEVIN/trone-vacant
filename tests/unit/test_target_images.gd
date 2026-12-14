extends GutTest
## Correspondance lieu / image cible (`docs/design/reference/correspondance.json`), lue par la
## planche « image cible contre rendu » : chaque ligne vise un lieu et une image qui existent.


func test_every_target_exists_for_a_real_place() -> void:
	var spec := DataFile.load_dict("res://docs/design/reference/correspondance.json")
	var places: Dictionary = spec.get("lieux", {})
	assert_gt(places.size(), 0)
	for id: String in places:
		assert_true(FileAccess.file_exists("res://data/lieux/%s.json" % id), id + " : lieu")
		assert_true(FileAccess.file_exists("res://docs/design/reference/%s" % places[id]),
			"%s : image cible" % id)


func test_capture_script_covers_the_mapped_places() -> void:
	var source := FileAccess.get_file_as_string("res://tools/capture/capture_lieux.gd")
	var spec := DataFile.load_dict("res://docs/design/reference/correspondance.json")
	for id: String in spec.get("lieux", {}):
		assert_true(source.contains('"%s"' % id), id + " : capturé par capture_lieux.gd")
