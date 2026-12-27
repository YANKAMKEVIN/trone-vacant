extends GutTest
## Feux des régions ([TorchFlames]) : une flamme peinte par feu posé, juste au-dessus de ses braises, en deux
## appels de dessin au plus, et le cercle au sol seulement quand il fait sombre.

const REGIONS: Array[String] = ["gue_region", "monts_region", "fleuve_region", "capitale_region", "lacs_region", "terres_region", "collines_region", "source_region"]


func _layout(place: String) -> RoomLayout:
	return RoomLayout.load_place(place)


func test_every_fire_of_the_regions_burns() -> void:
	var pieces := DataFile.load_dict(TorchFlames.DATA)
	var seen := {}
	for place in REGIONS:
		var layout := _layout(place)
		var count := 0
		for piece: Dictionary in layout.data.batisses:
			if pieces.has(str(piece.type)):
				seen[str(piece.type)] = true
				count += (pieces[str(piece.type)].feux as Array).size()
		var root: Node3D = add_child_autofree(Node3D.new())
		var fire := TorchFlames.build(layout, root, "nuit")
		assert_gt(count, 0, place)
		assert_eq(fire.multimesh.instance_count, count, place)
		assert_lte(root.find_children("*", "GeometryInstance3D", true, false).size(), 2, place)
	for id: String in pieces:
		if id != "_doc":
			assert_true(seen.has(id), "%s : vérifié dans une région" % id)


## La flamme se pose là où sont les braises de la pièce posée, même tournée.
func test_flames_sit_on_the_embers_of_their_piece() -> void:
	var pieces := DataFile.load_dict(TorchFlames.DATA)
	for id: String in pieces:
		if id == "_doc" or not pieces[id].has("braises"):
			continue
		var tips := _ember_tips("res://assets/decor/%s/%s_haut.glb" % [pieces[id].dossier, id])
		for fire: Array in pieces[id].feux:
			var near := tips.filter(func(p: Vector3) -> bool: return Vector2(p.x - fire[0], p.z - fire[2]).length() < 0.01)
			assert_false(near.is_empty(), "%s : braises sous la flamme" % id)
			for tip: Vector3 in near:
				assert_between(float(fire[1]) - tip.y, 0.0, 0.4 * float(fire[3]), "%s : ni noyée ni en l'air" % id)


## Sommets qui luisent (UV.y = 1 - lueur) à la pointe d'un lit de braises.
func _ember_tips(path: String) -> Array[Vector3]:
	var out: Array[Vector3] = []
	var model: Node3D = autofree((load(path) as PackedScene).instantiate())
	for node: MeshInstance3D in model.find_children("corps_matiere*", "MeshInstance3D", true, false):
		var data := node.mesh.surface_get_arrays(0)
		for i in (data[Mesh.ARRAY_VERTEX] as PackedVector3Array).size():
			if absf(data[Mesh.ARRAY_TEX_UV][i].y - 0.25) < 0.01:
				out.append(data[Mesh.ARRAY_VERTEX][i])
	return out


func test_the_ground_is_lit_at_night_only() -> void:
	var layout := _layout("gue_region")
	for moment: String in ["jour", "nuit"]:
		var root: Node3D = add_child_autofree(Node3D.new())
		var fire := TorchFlames.build(layout, root, moment)
		assert_eq(fire.has_node("Sol"), moment == "nuit", moment)


func test_no_torch_no_node() -> void:
	var root: Node3D = add_child_autofree(Node3D.new())
	assert_null(TorchFlames.build(_layout("salle_du_trone"), root, "nuit"))
