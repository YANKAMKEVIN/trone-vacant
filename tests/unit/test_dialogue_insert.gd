extends GutTest
## Plan d'insert sur objet ([DialogueInsert], [DialogueCut.INSERT]) : logique pure.

var settings: Dictionary
var props: Array = [
	{"id": "coffre", "position": [1.0, 0.0, -2.0], "height": 0.8},
	{"id": "trone", "position": [0.0, 0.75, -11.2], "height": 3.8},
]


func before_all() -> void:
	settings = DataFile.load_dict("res://data/recit/mise_en_scene.json")


func test_focus_finds_the_prop_centre_and_ignores_unknown_ones() -> void:
	var found := DialogueInsert.focus(props, "coffre")
	assert_almost_eq(found.centre as Vector3, Vector3(1.0, 0.4, -2.0), Vector3.ONE * 0.001)
	assert_eq(float(found.hauteur), 0.8)
	assert_true(DialogueInsert.focus(props, "absent").is_empty(), "objet inconnu : vide")
	assert_true(DialogueInsert.focus([], "coffre").is_empty())


func test_camera_sits_on_the_speaker_side_looking_at_the_object() -> void:
	var spec: Dictionary = settings.plans.insert
	var found := DialogueInsert.focus(props, "coffre")
	var from := Vector3(1.0, 1.5, 2.0)  # celui qui parle est au sud du coffre (+z)
	var pose := DialogueInsert.pose(found.centre, float(found.hauteur), from, spec)
	assert_gt(DialogueFrame.screen_height(pose.oeil, pose.vise, float(pose.fov), found.centre), 0.0,
		"l’objet remonte au-dessus du panneau")
	assert_gt((pose.oeil as Vector3).z, (found.centre as Vector3).z, "du côté de celui qui parle")
	assert_almost_eq(float(pose.fov), float(spec.fov_deg), 0.001)
	assert_gte((pose.oeil as Vector3).distance_to(found.centre), float(spec.distance_min),
		"la caméra ne colle pas aux petits objets")


func test_bigger_objects_are_filmed_from_farther() -> void:
	var spec: Dictionary = settings.plans.insert
	var small := DialogueInsert.focus(props, "coffre")
	var big := DialogueInsert.focus(props, "trone")
	var from := Vector3(0.0, 1.5, 0.0)
	var a := DialogueInsert.pose(small.centre, float(small.hauteur), from, spec)
	var b := DialogueInsert.pose(big.centre, float(big.hauteur), from, spec)
	assert_gt((b.oeil as Vector3).distance_to(big.centre), (a.oeil as Vector3).distance_to(small.centre))


func test_degenerate_axis_does_not_break() -> void:
	var pose := DialogueInsert.pose(Vector3.ZERO, 1.0, Vector3.ZERO, settings.plans.insert)
	assert_true((pose.oeil as Vector3).is_finite())


func test_insert_is_forced_by_the_line_and_cuts_in_and_out() -> void:
	var cut := DialogueCut.new(settings)
	cut.next_line("alma", "neutre", true)
	var move := cut.next_line("alma", "neutre", true, DialogueCut.INSERT)
	assert_eq(str(move.plan), "insert", "la réplique impose l'insert, même seule la voix parle")
	assert_true(bool(move.coupe), "on entre dans l'insert par une coupe")
	var back := cut.next_line("alma", "neutre", true)
	assert_true(bool(back.coupe), "et on en sort par une coupe, sans glissé")
	var alone := DialogueCut.new(settings)
	assert_eq(str(alone.next_line("alma", "neutre", false, DialogueCut.INSERT).plan), "insert")


func test_a_scene_line_needs_an_object_for_an_insert() -> void:
	var bad := StoryScene.from_data({"id": "essai", "etapes": [
		{"dit": "alma", "texte": "Voilà.", "plan": "insert"}]}).validate({"alma": {}})
	assert_eq(bad.size(), 1, str(bad))
	assert_true("insert sans" in bad[0])
	var good := StoryScene.from_data({"id": "essai", "etapes": [
		{"dit": "alma", "texte": "Voilà.", "plan": "insert", "objet": "coffre"}]}).validate({"alma": {}})
	assert_eq(good.size(), 0, str(good))


## Les repères d'une prise persistante vivent jusqu'au remplacement du corps ou à la fin du récit.
func _missing_inserts(scene: Dictionary, place: Dictionary, takes: Dictionary) -> Array[String]:
	var held: Array[Dictionary] = []
	var missing: Array[String] = []
	for step: Dictionary in scene.get("etapes", []):
		if step.get("evenement", "") == "jeu_scene":
			var take: Dictionary = takes.get(str(step.get("id", "")), {}).duplicate(true)
			take.merge(take.get("lieux", {}).get(str(scene.get("lieu", "")), {}), true)
			for old: Dictionary in held.duplicate():
				if take.get("heros", {}).keys().any(func(hero: String) -> bool: return old.get("heros", {}).has(hero)) 						and old.get("acteurs", {}).is_empty() and old.get("temoins", {}).is_empty():
					held.erase(old)
			if not bool(take.get("ephemere", false)): held.append(take)
		if str(step.get("plan", "")) != DialogueCut.INSERT: continue
		var object := str(step.get("objet", ""))
		if not DialogueInsert.focus(place.get("props", []), object).is_empty(): continue
		var exists := false
		for take: Dictionary in held:
			var marker: Dictionary = take.get("inserts", {}).get(object, {})
			var at: Variant = marker.get("point")
			if at is Array and at.size() == 3 and at.all(func(n: Variant) -> bool: return (n is int or n is float) and is_finite(float(n))):
				exists = true
		if not exists: missing.append(object)
	return missing


func test_every_insert_in_the_story_targets_a_placed_or_staged_object() -> void:
	var takes: Dictionary = DataFile.load_dict("res://data/regions/savanes_interpretation.json").get("scenes", {}).duplicate(true)
	takes.merge(DataFile.load_dict("res://data/recit/interpretation_3d.json").get("scenes", {}))
	var found := 0
	for path: String in DirAccess.get_files_at("res://data/recit/scenes"):
		var scene: Dictionary = DataFile.load_dict("res://data/recit/scenes/" + path)
		var room := str(scene.get("lieu", ""))
		var place: Dictionary = DataFile.load_dict("res://data/lieux/%s.json" % room) if room != "" else {}
		for step: Dictionary in scene.get("etapes", []):
			if str(step.get("plan", "")) == DialogueCut.INSERT: found += 1
		assert_eq(_missing_inserts(scene, place, takes), [] as Array[String], path + " : chaque insert possède une cible disponible")
	assert_gt(found, 0, "le récit contient des plans d'insert")


func test_staged_inserts_do_not_exist_before_the_take_or_after_its_replacement() -> void:
	var line := {"dit":"kame", "texte":"Voilà.", "plan":"insert", "objet":"main"}
	var take := {"evenement":"jeu_scene", "id":"contact"}
	var replacement := {"evenement":"jeu_scene", "id":"debout"}
	var takes := {"contact":{"heros":{"kame":[]}, "inserts":{"main":{"point":[0,.2,0]}}},
		"debout":{"heros":{"kame":[]}}}
	assert_eq(_missing_inserts({"etapes":[line,take,line,replacement,line]}, {}, takes), ["main","main"] as Array[String])
	assert_eq(_missing_inserts({"etapes":[take,line]}, {}, takes), [] as Array[String])
	takes.contact.ephemere = true
	assert_eq(_missing_inserts({"etapes":[take,line]}, {}, takes), ["main"] as Array[String], "la prise brève a déjà disparu")
	assert_eq(_missing_inserts({"etapes":[line]}, {"props":[{"id":"main","position":[0,0,0],"height":.2}]}, {}), [] as Array[String])


func test_staged_inserts_reject_malformed_points_and_other_room_variants() -> void:
	var scene := {"lieu":"cercle_rois", "etapes":[{"evenement":"jeu_scene","id":"contact"}, {"plan":"insert","objet":"main"}]}
	var takes := {"contact":{"inserts":{"main":{"point":[0,1]}}, "lieux":{"monts_region":{"inserts":{"main":{"point":[0,.2,0]}}}}}}
	assert_eq(_missing_inserts(scene, {}, takes), ["main"] as Array[String])
	scene.lieu = "monts_region"
	assert_eq(_missing_inserts(scene, {}, takes), [] as Array[String])


func test_live_focus_uses_the_settled_body_and_its_scale() -> void:
	var root := Node3D.new()
	add_child_autofree(root)
	root.position = Vector3(12, 24, -10)
	var object := Node3D.new()
	root.add_child(object)
	object.position = Vector3(2, 3, 5)
	object.scale = Vector3.ONE * 2.0
	object.set_meta("size", Vector3(1, 4, 1))
	var focus := DialogueInsert.live_focus(object)
	assert_almost_eq(focus.centre as Vector3, Vector3(14, 31, -5), Vector3.ONE * 0.001)
	assert_eq(float(focus.hauteur), 8.0, "hauteur réelle après mise à l'échelle")


func test_regional_discoveries_have_visible_objects_at_their_triggers() -> void:
	var region := RoomLayout.load_place("savanes_region")
	var props: Array = region.data.props
	var relic := PropPlacer.place(props.filter(func(p: Dictionary) -> bool: return p.id == "lance_brisee")[0])
	assert_not_null(relic)
	if relic == null: return
	add_child_autofree(relic)
	var size: Vector3 = relic.get_meta("size")
	assert_almost_eq(size.y, 1.25, 0.001)
	assert_gt(relic.find_children("*", "MeshInstance3D", true, false).size(), 2,
		"fût, fer détaché et pierre : aucun personnage entier posé comme accessoire")
	for trigger: Dictionary in StoryCatalog.triggers("savanes_region"):
		if trigger.id not in ["inscription", "lance_brisee"]: continue
		var collection: Array = props if trigger.id == "lance_brisee" else region.data.batisses
		var object: Dictionary = collection.filter(func(p: Dictionary) -> bool: return p.id == trigger.id)[0]
		var at := Vector2(object.position[0], object.position[2])
		assert_lt(at.distance_to(Vector2(trigger.position[0], trigger.position[1])), 2.0, str(trigger.id))


func test_tribute_stacks_are_large_enough_to_read_without_blocking_the_aisle() -> void:
	var data := DataFile.load_dict("res://data/lieux/grand_grenier.json")
	for prop: Dictionary in data.props:
		if not str(prop.id).begins_with("sacs_"): continue
		var stack := PropPlacer.place(prop)
		assert_not_null(stack)
		if stack == null: continue
		add_child_autofree(stack)
		var size: Vector3 = stack.get_meta("size")
		assert_almost_eq(size.y, 3.3, 0.001, "les réserves montent réellement en hauteur")
		assert_gt(stack.position.x - size.x / 2.0, 4.0, "allée centrale et chemin du bot dégagés")
		assert_lte(stack.find_children("*", "MeshInstance3D", true, false).size(), 2,
			"toile et détails regroupés, sans nœud de rendu par sac")


func test_closeups_leave_the_mouth_above_the_dialogue_panel() -> void:
	var face := Vector3(0, 1.65, 0)
	var shot := DialogueFrame.frame("gros_plan", face, Vector3(0, 1.65, 2), 1.0, settings.plans)
	var mouth := face - Vector3.UP * 0.16
	var chin := face - Vector3.UP * 0.24
	for point in [mouth, chin]:
		var h := DialogueFrame.screen_height(shot.oeil, shot.vise, float(shot.fov), point)
		assert_gt(h, -0.42, "la bouche et le menton restent au-dessus de la bande basse")
	assert_gt((shot.oeil as Vector3).distance_to(face), 1.1, "le gros plan laisse respirer le visage")


func test_inserts_keep_the_whole_object_above_the_dialogue_panel() -> void:
	for height in [0.3, 0.8, 1.25, 4.2]:
		var centre := Vector3(0, height / 2.0, 0)
		var pose := DialogueInsert.pose(centre, height, Vector3(0, 1.7, 3), settings.plans.insert)
		var foot := DialogueFrame.screen_height(pose.oeil, pose.vise, float(pose.fov), Vector3.ZERO)
		var tip := DialogueFrame.screen_height(pose.oeil, pose.vise, float(pose.fov), Vector3.UP * height)
		assert_gt(foot, -0.42, "%.2f m : le pied/fer détaché n’est pas sous le panneau" % height)
		assert_lt(tip, 0.98, "%.2f m : le sommet reste dans l’image" % height)


func test_insert_searches_another_side_when_the_written_angle_is_behind_a_wall() -> void:
	var wall := func(_a: Vector3, b: Vector3) -> Dictionary:
		return {"position": b * 0.5} if b.x > 0 else {}
	var pose := DialogueInsert.clear_pose(Vector3.ZERO, 3.3, Vector3(0, 1.7, 3), settings.plans.insert, wall)
	assert_false(pose.is_empty())
	assert_lte((pose.oeil as Vector3).x, 0.0, "la caméra change de côté, au lieu de traverser le mur")
	var closed := func(_a: Vector3, b: Vector3) -> Dictionary: return {"position": b * 0.2}
	assert_true(DialogueInsert.clear_pose(Vector3.ZERO, 3.3, Vector3(0, 1.7, 3),
		settings.plans.insert, closed).is_empty(), "aucune vue libre : repli vers celui qui parle")


func test_capture_does_not_confuse_a_lit_text_panel_with_a_visible_world() -> void:
	var capture := load("res://tools/qa/qa3d_parcours_impl.gd").new() as RefCounted
	var image := Image.create(160, 90, false, Image.FORMAT_RGB8)
	image.fill(Color.BLACK)
	image.fill_rect(Rect2i(0, 68, 160, 22), Color.WHITE)
	image.fill_rect(Rect2i(0, 0, 80, 8), Color.WHITE)
	assert_true(capture.call("_is_black", image), "le panneau et le titre ne valident pas le décor")
	image.fill_rect(Rect2i(40, 20, 50, 30), Color(0.3, 0.2, 0.1))
	assert_false(capture.call("_is_black", image), "un objet éclairé dans le monde reste lisible")


func test_tribute_cloth_faces_have_the_same_winding_as_godots_front_faces() -> void:
	var store := (load("res://assets/decor/savanes/sacs_tribut.tscn") as PackedScene).instantiate()
	autofree(store)
	var cloth := store.call("_sack", 3) as ArrayMesh
	var arrays := cloth.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
	var wrong := 0
	var visible := 0
	for t in range(0, indices.size(), 3):
		var a := indices[t]
		var b := indices[t + 1]
		var c := indices[t + 2]
		var cross := (vertices[b] - vertices[a]).cross(vertices[c] - vertices[a])
		if cross.length_squared() < 0.00000001: continue
		visible += 1
		# Godot dessine la face horaire : le produit vectoriel est opposé à sa normale sortante.
		if cross.dot(normals[a] + normals[b] + normals[c]) >= 0.0: wrong += 1
	assert_gt(visible, 20, "la toile possède de vraies surfaces, pas seulement des pointes dégénérées")
	assert_eq(wrong, 0, "aucune face visible n'est éclairée avec la normale de son dos")
