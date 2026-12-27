extends GutTest
## Feu des torchères ([TorchFlames]) : une flamme par pièce posée, au-dessus de son panier, en deux appels de
## dessin au plus, et le cercle au sol seulement quand il fait sombre.


func _layout(place: String) -> RoomLayout:
	return RoomLayout.load_place(place)


func test_every_torch_of_the_regions_burns() -> void:
	for place in ["gue_region", "monts_region"]:
		var layout := _layout(place)
		var torches := (layout.data.batisses as Array).filter(func(b: Dictionary) -> bool: return b.type == "torchere")
		var root: Node3D = add_child_autofree(Node3D.new())
		var fire := TorchFlames.build(layout, root, "nuit")
		assert_eq(fire.multimesh.instance_count, torches.size(), place)
		var spots := TorchFlames.places(layout)
		for i in torches.size():
			var at := spots[i].origin
			assert_between(at.y - layout.ground_y(at.x, at.z), 1.0, 2.8, "%s : feu dans le panier" % torches[i].id)
		assert_lte(root.find_children("*", "GeometryInstance3D", true, false).size(), 2)


func test_the_ground_is_lit_at_night_only() -> void:
	var layout := _layout("gue_region")
	for moment: String in ["jour", "nuit"]:
		var root: Node3D = add_child_autofree(Node3D.new())
		var fire := TorchFlames.build(layout, root, moment)
		assert_eq(fire.has_node("Sol"), moment == "nuit", moment)


func test_no_torch_no_node() -> void:
	var root: Node3D = add_child_autofree(Node3D.new())
	assert_null(TorchFlames.build(_layout("salle_du_trone"), root, "nuit"))
