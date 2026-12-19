extends GutTest
## Échelle des personnages (QA 2D, M14) : dans aucun lieu peint un personnage de 1 m ne doit tomber
## sous ~95 px à l'écran de référence (1080 px de haut), sinon Kamé paraît minuscule face au décor.
## Taille à l'écran en px par mètre = échelle du plan × `taille_figures` × zoom de la caméra.

const MIN_PX_PER_M := 95.0
## Villages aux cases peintes petites : au plancher commun le héros dépasserait les portes.
const SMALL_DOORS := {"sombe": 80.0}


func test_no_painted_place_makes_characters_tiny() -> void:
	var dir := DirAccess.open("res://data/deux_d/lieux")
	assert_not_null(dir)
	var small: Array[String] = []
	var count := 0
	for f in dir.get_files():
		if not f.ends_with(".json"):
			continue
		var d := DataFile.load_dict("res://data/deux_d/lieux/%s" % f)
		var scale: Variant = d.get("plan", {}).get("echelle", null)
		if scale == null:
			continue
		count += 1
		var on_screen: float = float(scale[0]) * float(d.get("taille_figures", 1.0)) * float(d.get("zoom", 1.0))
		if on_screen < float(SMALL_DOORS.get(f.get_basename(), MIN_PX_PER_M)):
			small.append("%s (%.0f px/m)" % [f.get_basename(), on_screen])
	assert_gt(count, 50, "les lieux sont bien lus")
	assert_eq(small, [] as Array[String], "lieux où les personnages sont trop petits")
