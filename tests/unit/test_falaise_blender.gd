extends GutTest
## Falaise des Portes veilleuses sculptée et cuite dans Blender (tools/blender/falaise_portes.py) :
## la pièce existe, reste légère pour le S21 et ses textures sont compressées pour mobile.

const MODEL := "res://assets/decor/prologue/falaise_portes.glb"
const MAX_TRIANGLES := 10000


func _triangles(node: Node) -> int:
	var total := 0
	if node is MeshInstance3D and node.mesh != null:
		for s in node.mesh.get_surface_count():
			total += node.mesh.surface_get_array_index_len(s) / 3
	for child in node.get_children():
		total += _triangles(child)
	return total


func test_place_declares_the_cliff_prop_without_collider() -> void:
	var data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/lieux/portes_veilleuses.json"))
	var found := {}
	for prop in data.props:
		if prop.id == "falaise_blender":
			found = prop
	assert_false(found.is_empty(), "la falaise est un prop du lieu")
	assert_eq(found.model, MODEL)
	assert_eq(found.collider, "none")


func test_cliff_stays_light() -> void:
	var scene := load(MODEL) as PackedScene
	assert_not_null(scene)
	var root := scene.instantiate()
	add_child_autofree(root)
	var count := _triangles(root)
	assert_gt(count, 1000, "relief présent")
	assert_lt(count, MAX_TRIANGLES, "budget S21")


func test_textures_are_vram_compressed() -> void:
	for tex in ["albedo", "normale_png"]:
		var text := FileAccess.get_file_as_string(
			"res://assets/decor/prologue/falaise_portes_falaise_%s.jpg.import" % tex)
		assert_true(text.contains("compress/mode=2"), tex)


func test_blender_rocks_are_placed_light_and_compressed() -> void:
	var data: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://data/lieux/portes_veilleuses.json"))
	var rocks := 0
	for prop in data.props:
		if str(prop.id).begins_with("rocher_blender"):
			rocks += 1
			var root := (load(prop.model) as PackedScene).instantiate()
			add_child_autofree(root)
			assert_lt(_triangles(root), 3000, prop.id)
	assert_gte(rocks, 3)
	for n in [1, 2, 3]:
		for tex in ["albedo", "normale_png"]:
			var text := FileAccess.get_file_as_string(
				"res://assets/decor/prologue/rocher_blender_%d_rocher_%s.jpg.import" % [n, tex])
			assert_true(text.contains("compress/mode=2"), "%d %s" % [n, tex])


func test_savanna_models_stand_upright_and_sway() -> void:
	# Modelés Z haut : l'arbre doit être plus haut que large une fois dans le jeu (Y haut).
	var wind: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/monde/vent.json"))
	for model in ["acacia_blender", "herbe_seche_blender"]:
		assert_true(wind.modeles.has(model), model + " : vent")
		var root := (load("res://assets/decor/prologue/%s.glb" % model) as PackedScene).instantiate()
		add_child_autofree(root)
		var box := AABB()
		for mesh in root.find_children("*", "MeshInstance3D", true, false):
			box = box.merge(mesh.get_aabb()) if box.size != Vector3.ZERO else mesh.get_aabb()
		assert_gt(box.size.y, 0.5, model + " : debout")
	var tree := (load("res://assets/decor/prologue/acacia_blender.glb") as PackedScene).instantiate()
	add_child_autofree(tree)
	var mesh: MeshInstance3D = tree.find_children("*", "MeshInstance3D", true, false)[0]
	assert_gt(mesh.get_aabb().size.y, 3.0, "acacia : plus de 3 m de haut")
