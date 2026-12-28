extends GutTest
## Visages HD des héros vus de près (lot B3, `tools/assets/visage/visage_hd.py`,
## docs/tech/visage.md) : chaque héros a son nœud `Visage`, à sa propre carte UV ; le visage
## porte la charte des peaux avec son masque à lui (`masque_visage`), jamais celui du corps ;
## le budget du visage est compté à part (`data/personnages/budget.json`, tools/check_characters.py).

const HEROES: Array[String] = ["kame_adulte", "alma_adulte", "essomba", "ndoumbe", "sekou", "tidiane"]
## Humains nommés du lot A13, visages repeints au lot A14 (masque tiré du visage repeint).
const REPEINTS: Array[String] = ["tidiane_adulte", "ela", "boue", "ramata", "tchami", "nafi", "abena", "ahou", "kassoum"]


func _all() -> Array[String]:
	return HEROES + REPEINTS


func _face_of(body: Node) -> MeshInstance3D:
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if String(mesh.name) == SkinLook.FACE_NODE:
			return mesh
	return null


func test_every_hero_has_a_face_with_its_own_mask() -> void:
	for id in _all():
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var face := _face_of(body)
		assert_not_null(face, id + " : nœud Visage")
		if face == null:
			continue
		var entry := SkinLook.entry_of(id)
		assert_true(ResourceLoader.exists(str(entry.get("masque_visage", ""))), id + " : masque_visage")
		var material := face.get_surface_override_material(0) as ShaderMaterial
		assert_not_null(material, id + " : charte posée sur le visage")
		if material == null:
			continue
		var mask: Texture2D = material.get_shader_parameter("masque_peau")
		assert_eq(mask.resource_path, str(entry.masque_visage), id + " : le masque du visage, pas celui du corps")


func test_face_mask_holds_skin() -> void:
	# Bug du lot B3 : un masque sous-échantillonné à travers les îlots de l'atlas fendait la peau
	# de Sékou ; le masque du visage garde une large part de peau, d'un seul tenant. Les visages
	# repeints (A14) ne gardent que la peau reliée au milieu du visage : foulards et coiffures
	# couvrantes en réduisent la part (Éla).
	for id in _all():
		var minimum := 0.2 if HEROES.has(id) else 0.06
		var path := str(SkinLook.entry_of(id).get("masque_visage", ""))
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		var skin := 0
		var total := 0
		for y in range(0, image.get_height(), 4):
			for x in range(0, image.get_width(), 4):
				total += 1
				if image.get_pixel(x, y).r > 0.5:
					skin += 1
		assert_gt(float(skin) / total, minimum, id + " : peau du visage")


func test_repainted_face_center_is_skin_not_hair() -> void:
	# Bug du lot A14 : le masque tiré du corps prenait la moitié du visage TRELLIS pour des
	# cheveux ; le relief des cheveux piquait le front et les joues de points clairs.
	for id in REPEINTS:
		var path := str(SkinLook.entry_of(id).get("masque_visage", ""))
		var image := Image.load_from_file(ProjectSettings.globalize_path(path))
		var w := image.get_width()
		var h := image.get_height()
		var red := 0.0
		var green := 0.0
		var n := 0
		# Zone de référence de `masque_repeint.py` : joues et nez, au centre de la carte UV.
		for y in range(int(h * 0.45), int(h * 0.60), 4):
			for x in range(int(w * 0.44), int(w * 0.56), 4):
				var c := image.get_pixel(x, y)
				red += c.r
				green += c.g
				n += 1
		assert_gt(red / n, 0.5, id + " : le milieu du visage est de la peau")
		assert_lt(green / n, 0.1, id + " : sans relief de cheveux")


func test_without_face_mask_the_face_is_cloth() -> void:
	var mask := SkinLook.face_mask_of({})
	assert_not_null(mask)
	assert_eq(mask.get_image().get_pixel(0, 0), Color(0, 0, 0), "noir : aucune peau inventée")


func test_face_budget_is_counted_apart() -> void:
	var budget := DataFile.load_dict("res://data/personnages/budget.json")
	var classes: Dictionary = budget.get("classes", budget)
	var found := 0
	for name: String in classes:
		var entry: Variant = classes[name]
		if entry is Dictionary and entry.has("visage"):
			assert_gt(int(entry.visage.triangles), 0, name + " : triangles du visage")
			assert_eq(int(entry.visage.texture_px), 2048, name + " : texture du visage")
			found += 1
	assert_gte(found, 2, "héros et rôles principaux")


func test_bust_wears_its_own_mask() -> void:
	# Buste HD (tenues de près, tools/assets/visage/buste_hd.py) : sa carte UV est la sienne, il
	# prend `masque_buste`, jamais le masque du corps.
	for id in HEROES:
		var entry := SkinLook.entry_of(id)
		if not entry.has("masque_buste"):
			continue
		var body := CharacterModel.create(id)
		add_child_autofree(body)
		var bust: MeshInstance3D = null
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			if String(mesh.name) == SkinLook.BUST_NODE:
				bust = mesh
		assert_not_null(bust, id + " : nœud Buste")
		if bust == null:
			continue
		var material := bust.get_surface_override_material(0) as ShaderMaterial
		assert_not_null(material, id + " : charte posée sur le buste")
		if material != null:
			var mask: Texture2D = material.get_shader_parameter("masque_peau")
			assert_eq(mask.resource_path, str(entry.masque_buste), id + " : le masque du buste")
