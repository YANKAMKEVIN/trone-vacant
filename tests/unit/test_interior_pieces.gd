extends GutTest
## Charpente et mobilier modelés des intérieurs (tools/blender/interieurs.py) : chaque pièce
## existe, garde ses dimensions et un coût modeste ; les lieux les posent, et la charpente ne
## bloque que par ses poteaux.

const DIR := "res://assets/decor/interieurs/%s.glb"
## Pièce : [hauteur en mètres, triangles au plus].
const PIECES := {
	"ferme_bois": [3.77, 1200], "etagere_murale": [2.07, 3500], "herbes_suspendues": [1.35, 2500],
	"claustra_cintre": [1.66, 800], "claustra_lune": [1.66, 800], "niche_cintree": [2.37, 1200],
	"table_veille": [0.56, 800], "natte_tissee": [0.24, 1000],
	"charpente_ronde": [0.69, 1500], "trepied_marmite": [1.72, 900],
	"coussin_natte": [0.23, 3000], "porte_nuit": [2.73, 700], "grande_jarre": [1.25, 1200],
	"bouclier_lances": [2.2, 1100],
}
const ROOMS := {
	"maison_soins": ["ferme_bois", "natte_tissee", "etagere_murale", "claustra_cintre",
		"niche_cintree", "herbes_suspendues", "table_veille"],
	"chambre_aya": ["natte_tissee", "etagere_murale", "claustra_lune", "niche_cintree",
		"table_veille"],
	"refuge_maitres": ["charpente_ronde", "trepied_marmite", "coussin_natte", "porte_nuit",
		"grande_jarre", "bouclier_lances"],
}


func test_each_piece_keeps_its_size_and_stays_cheap() -> void:
	for id: String in PIECES:
		var scene: PackedScene = load(DIR % id)
		assert_not_null(scene, id)
		var model: Node3D = autofree(scene.instantiate())
		assert_almost_eq(PropPlacer.bounds(model).size.y, float(PIECES[id][0]), 0.05, id)
		var triangles := 0
		var surfaces := 0
		for instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
			for surface in instance.mesh.get_surface_count():
				surfaces += 1
				var arrays := instance.mesh.surface_get_arrays(surface)
				triangles += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		assert_between(triangles, 100, int(PIECES[id][1]), "triangles de " + id)
		assert_lte(surfaces, 2 if id != "porte_nuit" else 5, "appels de dessin de " + id)


func test_rooms_are_furnished_and_data_heights_match_the_models() -> void:
	for room: String in ROOMS:
		var used := {}
		for prop: Dictionary in JSON.parse_string(FileAccess.get_file_as_string(
				"res://data/lieux/%s.json" % room)).get("props", []):
			var id := str(prop.model).get_file().get_basename()
			if not PIECES.has(id):
				continue
			used[id] = true
			if str(prop.id) != "herbes" or room != "chambre_aya":
				assert_almost_eq(float(prop.height), float(PIECES[id][0]), 0.01, str(prop.id))
		for id: String in ROOMS[room]:
			assert_true(used.has(id), "%s sans %s" % [room, id])


func test_a_frame_only_blocks_at_its_posts() -> void:
	var body: Node3D = autofree(PropPlacer.place({"id": "f", "model": DIR % "ferme_bois",
		"height": 3.77, "collider": "piliers", "piliers": [[-3.15, 0], [3.15, 0]], "rayon": 0.24}))
	var shapes := body.find_children("*", "CollisionShape3D", true, false)
	assert_eq(shapes.size(), 2)
	for shape: CollisionShape3D in shapes:
		assert_almost_eq(absf(shape.position.x), 3.15, 0.01)
		assert_almost_eq((shape.shape as CylinderShape3D).radius, 0.24, 0.001)


func test_window_glow_survives_the_bake() -> void:
	var model: Node3D = autofree((load(DIR % "claustra_lune") as PackedScene).instantiate())
	var glows := 0
	for instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for surface in instance.mesh.get_surface_count():
			var material := instance.get_active_material(surface) as BaseMaterial3D
			glows += int(material != null and material.emission_enabled)
	assert_eq(glows, 1, "le ciel de la fenêtre reste lumineux")


func test_the_hearth_smokes() -> void:
	var parent: Node3D = autofree(Node3D.new())
	RoomLighting.build(RoomLayout.load_place("refuge_maitres"), parent)
	var smoke := parent.find_child("Fumee", true, false) as CPUParticles3D
	assert_not_null(smoke, "la fumée du foyer")
	assert_lte(smoke.amount, 20, "coût au plus modeste")
