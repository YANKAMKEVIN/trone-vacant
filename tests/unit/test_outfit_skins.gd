extends GutTest
## Un corps habillé d'une tenue garde la charte des peaux : sans entrée dans peau.json, sa peau n'est pas calibrée et le moteur
## signale une matière vide (six habitants de la forêt, 24/12).


func test_every_dressed_body_has_its_skin() -> void:
	var skins := FileAccess.get_file_as_string("res://data/personnages/peau.json")
	var models := DataFile.load_dict("res://data/personnages/modeles.json")
	for id: String in models:
		if models[id] is Dictionary and (models[id] as Dictionary).has("tenue"):
			assert_true(skins.contains('"%s"' % id), id)
