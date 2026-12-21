extends GutTest
## Préchargement des peintures d'un lieu pendant le fondu du voyage ([PlacePreload2D]).


func test_needed_lists_each_existing_layer_once() -> void:
	var map := MapLayout2D.load_place("kossa")
	var found := PlacePreload2D.needed(map)
	assert_gt(found.size(), 0)
	for path in found:
		assert_true(ResourceLoader.exists(path), path)
	var unique := {}
	for path in found:
		unique[path] = true
	assert_eq(unique.size(), found.size(), "sans doublon")


func test_missing_layers_are_skipped() -> void:
	var map := MapLayout2D.from_dict({"id": "essai", "taille": [100, 100],
		"couches": [{"image": "res://absente.webp"}]})
	assert_eq(PlacePreload2D.needed(map), [] as Array[String])


func test_loads_every_layer_in_the_background() -> void:
	var early := PlacePreload2D.start(MapLayout2D.load_place("kossa"))
	var frames := 0
	while not early.poll() and frames < 600:
		frames += 1
		await get_tree().process_frame
	assert_true(early.pending.is_empty(), "tout est arrivé")
	assert_gt(early.held.size(), 0)
