extends GutTest
## Kamé et Alma à 19 ans (docs/tech/personnages.md, « Âges ») : après son saut de sept ans,
## chaque jumeau joue, combat et suit avec son modèle adulte ; foulées mesurées, coiffure en
## pièce à part habillée par la matière des cheveux, caméra réglée sur sa taille.

const BOTH_JUMPS: Dictionary = {"chapitre1.fini": true, "chapitre3.fini": true}
const ADULTS: Dictionary = {"kame": "kame_adulte", "alma": "alma_adulte"}
const HEROES: Dictionary = {"kame": "kame", "sika": "alma"}


func test_adult_models_are_shown_after_the_jump() -> void:
	for figure: String in ADULTS:
		assert_true(CharacterModel.has_model(ADULTS[figure]), ADULTS[figure])
		assert_eq(CharacterModel.figure_for(figure, BOTH_JUMPS), ADULTS[figure])
		assert_eq(CharacterModel.figure_for(figure, {}), figure, "enfant avant le saut")
		var body := CharacterModel.create(figure, BOTH_JUMPS)
		add_child_autofree(body)
		assert_eq(body.id, ADULTS[figure])
		assert_almost_eq(body.height(), CharacterAge.height_of(figure, 0.0, BOTH_JUMPS), 0.06,
			"%s : taille adulte" % figure)


func test_played_hero_walks_with_the_adult_body() -> void:
	for hero: String in HEROES:
		var adult := Locomotion.load_hero(hero, BOTH_JUMPS)
		var child := Locomotion.load_hero(hero, {})
		var adult_model := "res://assets/personnages/%s/%s.glb" % [ADULTS[HEROES[hero]], ADULTS[HEROES[hero]]]
		assert_eq(String(adult.data.model), adult_model, hero)
		assert_ne(String(child.data.model), adult_model, "%s enfant" % hero)
		assert_true(adult.stride.walk.distance > child.stride.walk.distance, "%s : pas d'adulte" % hero)


func test_adult_strides_match_the_models() -> void:
	for hero: String in HEROES:
		var loco := Locomotion.load_hero(hero, BOTH_JUMPS)
		var probe: Node3D = (load(loco.data.model) as PackedScene).instantiate()
		add_child_autofree(probe)
		for gait in Locomotion.GAITS:
			var measured := StrideMeter.measure(probe, loco.clips[gait], loco.data.foot_bone)
			var stored: Dictionary = loco.stride[gait]
			assert_almost_eq(stored.distance, measured.distance, 0.01,
				"%s %s : relancer mesurer_foulees.gd" % [hero, gait])
			assert_almost_eq(stored.duration, measured.duration, 0.001, "%s %s" % [hero, gait])


func test_hair_is_a_separate_piece_with_full_hair_material() -> void:
	for adult: String in ADULTS.values():
		var body := CharacterModel.create(adult, {})
		add_child_autofree(body)
		var hair: MeshInstance3D = null
		var others := 0
		for mesh: MeshInstance3D in body.find_children("*", "MeshInstance3D", true, false):
			if String(mesh.name) == SkinLook.HAIR_NODE:
				hair = mesh
			else:
				others += 1
		assert_not_null(hair, "%s : coiffure à part" % adult)
		assert_true(others >= 1, "%s : le corps reste" % adult)
		if hair == null:
			continue
		assert_not_null(hair.skin, "%s : la coiffure suit le squelette" % adult)
		for surface in hair.mesh.get_surface_count():
			var source := hair.mesh.surface_get_material(surface)
			if source != null and source.resource_name == SkinLook.SCALP_MATERIAL:
				continue  # crâne refermé en peau sous une coiffure d'un bloc (test_hair_hd)
			var material := hair.get_surface_override_material(surface) as ShaderMaterial
			assert_not_null(material, "%s : charte posée sur la coiffure" % adult)
			if material != null:
				assert_eq(material.get_shader_parameter("masque_peau"), SkinLook.hair_mask(),
					"%s : masque vert plein" % adult)


func test_hair_mask_is_all_hair() -> void:
	var image := SkinLook.hair_mask().get_image()
	var pixel := image.get_pixel(1, 1)
	assert_almost_eq(pixel.g, 1.0, 0.01, "vert : cheveux")
	assert_almost_eq(pixel.r, 0.0, 0.01, "aucune peau")


func test_camera_follows_the_adult_height() -> void:
	assert_eq(FollowCamera.height_scale_for("kame", {}), 1.0, "Kamé enfant : réglages tels quels")
	var kame := FollowCamera.height_scale_for("kame", BOTH_JUMPS)
	assert_almost_eq(kame, 1.78 / 1.35, 0.01, "Kamé adulte")
	var sika := FollowCamera.height_scale_for("sika", BOTH_JUMPS)
	assert_almost_eq(sika, 1.68 / 1.3, 0.01, "Sika adulte")
	assert_eq(FollowCamera.height_scale_for("sika", {"chapitre1.fini": true}), 1.0, "Sika encore enfant")


## Bug trouvé avec les adultes : le corps du joueur ne faisait pas boucler son repos quand
## l'import du GLB ne le réglait pas (Sika enfant comprise) ; il se figeait au bout d'un cycle.
func test_player_body_loops_its_moves() -> void:
	for flags: Dictionary in [BOTH_JUMPS, {}]:
		for hero: String in HEROES:
			_assert_loops(hero, flags)


func _assert_loops(hero: String, flags: Dictionary) -> void:
	var body := KameModel.new()
	body.loco = Locomotion.load_hero(hero, flags)
	add_child_autofree(body)
	for gait: String in ["idle", "walk", "run"]:
		var clip := String(body.loco.clips[gait])
		assert_true(body.player.has_animation(clip), "%s : %s" % [hero, clip])
		assert_eq(body.player.get_animation(clip).loop_mode, Animation.LOOP_LINEAR, "%s %s boucle" % [hero, clip])
