extends GutTest
## Charte des peaux ([SkinLook], `data/personnages/peau.json`) : chaque humain a son masque et
## sa teinte ; son corps porte le matériau de la charte ; les bêtes gardent le leur ; une seule
## lumière de contour suit la caméra active ; le brouillard des personnages suit le lieu.


func _humans() -> Array[String]:
	var ids: Array[String] = []
	var models := DataFile.load_dict(CharacterModel.PATH)
	for key: String in models:
		# Bêtes, corps en chaîne, ailés : tout squelette autre que Mixamo garde son matériau, comme
		# un corps Mixamo qui n'est pas humain (« peau »: false, le Colosse de fer).
		if not key.begins_with("_") and str(models[key].get("squelette", "mixamo")) == "mixamo" \
				and models[key].get("peau", true):
			ids.append(key)
	return ids


func test_every_human_is_in_the_chart() -> void:
	var palette: Dictionary = SkinLook.data().teintes
	for id in _humans():
		assert_true(SkinLook.has_skin(id), id + " : masque de peau")
		var entry := SkinLook.entry_of(id)
		assert_true(palette.has(str(entry.get("cible", ""))), id + " : teinte de la palette")
		assert_between(float(entry.get("correction", -1.0)), 0.0, 1.0, id + " : correction")


func test_body_wears_the_skin_material() -> void:
	var body := CharacterModel.create("kame")
	add_child_autofree(body)
	assert_true(body.skinned)
	var found := 0
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		for s in mesh.get_surface_override_material_count():
			var material := mesh.get_surface_override_material(s) as ShaderMaterial
			assert_not_null(material)
			assert_eq(material.shader.resource_path, SkinLook.SHADER_PATH)
			assert_not_null(material.get_shader_parameter("albedo_texture"), "texture d'origine gardée")
			assert_not_null(material.get_shader_parameter("masque_peau"))
			found += 1
	assert_gt(found, 0)


func test_beasts_keep_their_material() -> void:
	var body := CharacterModel.create("loup_gris")
	add_child_autofree(body)
	assert_false(body.skinned)
	assert_eq(SkinLook.apply(body, "loup_gris"), 0)
	var eel := CharacterModel.create("silure")
	add_child_autofree(eel)
	assert_false(eel.skinned, "un corps en chaîne n'est pas un humain")
	var golem := CharacterModel.create("colosse_fer")
	add_child_autofree(golem)
	assert_eq(SkinLook.apply(golem, "colosse_fer"), 0, "le Colosse de fer n'a pas de peau")


func test_twins_share_their_tone() -> void:
	assert_eq(SkinLook.entry_of("kame").cible, SkinLook.entry_of("alma").cible)


func test_fog_values_follow_the_environment() -> void:
	var environment := Environment.new()
	assert_eq(SkinLook.fog_values(environment)[0], Vector4.ZERO, "sans brouillard")
	environment.fog_enabled = true
	environment.fog_density = 0.04
	environment.fog_light_color = Color(0.5, 0.6, 0.7)
	environment.fog_height_density = 0.6
	environment.fog_height = 2.0
	var values := SkinLook.fog_values(environment)
	assert_almost_eq(values[0].w, 0.04, 0.0001)
	assert_almost_eq(values[0].x, 0.5, 0.001)
	assert_eq(values[1], Vector4(2.0, 0.6, 1.0, 0.0))


func test_one_rim_light_follows_the_active_camera() -> void:
	var first := Camera3D.new()
	var second := Camera3D.new()
	add_child_autofree(first)
	add_child_autofree(second)
	SkinLook.ensure_rig(first)
	SkinLook.ensure_rig(second)
	assert_false(first.has_node(SkinLook.RIM_NAME), "le contour a quitté l'ancienne caméra")
	assert_true(second.has_node(SkinLook.RIM_NAME))
	var rim: DirectionalLight3D = second.get_node(SkinLook.RIM_NAME)
	assert_eq(rim.light_cull_mask, 1 << (CharacterModel.CHARACTER_LAYER - 1), "personnages seuls")
	assert_false(rim.shadow_enabled)
	# La lumière voyage vers la caméra (+z de la caméra) : elle éclaire les personnages de dos.
	assert_gt((-rim.basis.z).z, 0.5)
	assert_true(second.has_node(SkinLook.FILL_NAME), "remplissage posé faute d'autre")


func test_existing_fill_light_is_not_doubled() -> void:
	var camera := Camera3D.new()
	add_child_autofree(camera)
	var own := OmniLight3D.new()
	own.name = SkinLook.FILL_NAME
	camera.add_child(own)
	SkinLook.ensure_rig(camera)
	var fills := camera.get_children().filter(func(n: Node) -> bool: return n is OmniLight3D)
	assert_eq(fills.size(), 1)


## Bug du 11 décembre : chaque corps avait ses propres matériaux, libérés avant l'instance du
## serveur de rendu ; en fermant un lieu peuplé, le serveur relisait un matériau disparu
## (« Parameter "material" is null »). Les corps d'un même personnage partagent leurs matériaux.
func test_bodies_of_one_character_share_their_materials() -> void:
	var first := CharacterModel.create("alma")
	var second := CharacterModel.create("alma")
	add_child_autofree(first)
	add_child_autofree(second)
	var a: MeshInstance3D = first.find_children("*", "MeshInstance3D", true, false)[0]
	var b: MeshInstance3D = second.find_children("*", "MeshInstance3D", true, false)[0]
	assert_same(a.get_surface_override_material(0), b.get_surface_override_material(0))
	var other := CharacterModel.create("kame")
	add_child_autofree(other)
	var c: MeshInstance3D = other.find_children("*", "MeshInstance3D", true, false)[0]
	assert_ne(a.get_surface_override_material(0), c.get_surface_override_material(0), "un matériau par personnage")


func test_metal_and_leather_come_from_the_chart() -> void:
	## L'or et le cuir ne rendent plus comme du tissu mat : leurs réglages viennent de peau.json
	## et arrivent au matériau (le shader les déclare, sinon la valeur est ignorée en silence).
	var common: Dictionary = SkinLook.data().matiere
	for key in ["metal_force", "metal_rugosite", "metal_eclat", "cuir_rugosite", "cuir_brillance"]:
		assert_true(common.has(key), key + " dans la charte")
	var body := CharacterModel.create("essomba")
	add_child_autofree(body)
	var material: ShaderMaterial
	for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
		if mesh.get_surface_override_material_count() > 0:
			material = mesh.get_surface_override_material(0) as ShaderMaterial
			break
	assert_not_null(material)
	assert_almost_eq(float(material.get_shader_parameter("metal_force")), float(common.metal_force), 0.001)
	assert_lt(float(material.get_shader_parameter("metal_rugosite")), float(common.tissu_rugosite),
		"le métal est plus lisse que le tissu")


## QA 3D du 16 décembre : en combat, les alliés du fond de scène (loin de la caméra) restaient des
## silhouettes noires à contre-jour ; le remplissage de la caméra de combat porte plus loin.
func test_combat_fill_reaches_farther_than_the_exploration_fill() -> void:
	var camera := Camera3D.new()
	add_child_autofree(camera)
	SkinLook.widen_fill_for_combat(camera)
	var fill: OmniLight3D = camera.get_node(SkinLook.FILL_NAME)
	assert_gte(fill.omni_range, 18.0)
	assert_gte(fill.light_energy, 0.55)
	assert_eq(camera.get_children().filter(func(n: Node) -> bool: return n is OmniLight3D).size(), 1)


func test_granary_fill_keeps_the_dark_room_without_changing_other_arenas() -> void:
	for room in ["grand_grenier", "chambre_foudre"]:
		var placements := DataFile.load_dict("res://data/battle/placements/%s.json" % room)
		for encounter: Dictionary in placements.rencontres:
			var camera := Camera3D.new()
			add_child_autofree(camera)
			SkinLook.widen_fill_for_combat(camera, encounter.terrain.camera.remplissage)
			var fill := camera.get_node(SkinLook.FILL_NAME) as OmniLight3D
			assert_almost_eq(fill.light_energy, 1.8, 0.001)
			assert_eq(fill.light_cull_mask, 1 << (CharacterModel.CHARACTER_LAYER - 1),
				"seuls les personnages reçoivent ce remplissage")
			assert_false(fill.shadow_enabled, "aucune ombre supplémentaire sur mobile")
	var other := Camera3D.new()
	add_child_autofree(other)
	SkinLook.widen_fill_for_combat(other)
	var default_fill := other.get_node(SkinLook.FILL_NAME) as OmniLight3D
	var common: Dictionary = SkinLook.data().lumieres.remplissage.combat
	assert_almost_eq(default_fill.light_energy, float(common.energy), 0.001,
		"le réglage local ne modifie pas la charte partagée")


## Cheveux de Kamé noirs (23/12) : découpées par ALPHA_SCISSOR, les mèches perdaient le soleil près d'une lampe.
func test_hair_cards_are_cut_without_the_transparency_that_lost_the_sun() -> void:
	var code := FileAccess.get_file_as_string("res://game/characters/character_skin.gdshaderinc")
	assert_false(code.contains("ALPHA_SCISSOR_THRESHOLD"), "découpe par discard")
	assert_true(code.contains("discard;"))


func test_assiatous_cloth_does_not_replace_the_original_head_texture() -> void:
	var body := CharacterModel.create("assiatou")
	add_child_autofree(body)
	var protected := 0
	for mesh: MeshInstance3D in body.model.find_children("*", "MeshInstance3D", true, false):
		for surface in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(surface) as ShaderMaterial
			if material == null or material.shader != load(SkinLook.SHADER_PATH):
				continue
			var original := material.get_shader_parameter("tenue_origine") as Texture2D
			if original == null:
				continue
			protected += 1
			assert_true(original.resource_path.ends_with("akissi_0.jpg"))
			var cloth := material.get_shader_parameter("albedo_texture") as Texture2D
			assert_true(cloth.resource_path.ends_with("assiatou.jpg"), "la robe conserve sa tenue propre")
			assert_gt(float(material.get_shader_parameter("tete_origine_y")), 0.0)
	assert_gt(protected, 0, "la tête réutilise sa texture source au rendu")
