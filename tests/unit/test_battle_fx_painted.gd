extends GutTest
## Effets peints du combat ([FxPainted], lot A4) : les données sont justes, une image manquante
## garde le dessin calculé, une image présente donne son matériau, et les formes portent leur
## nom et leurs coordonnées de texture.


func after_each() -> void:
	FxPainted.reset()


func test_data_entries_name_known_bursts_and_forms() -> void:
	var d := FxPainted.data()
	assert_false(d.is_empty(), "effets_peints.json se lit")
	for kind: String in d["particules"]:
		assert_true(FxParticles.BURSTS.has(kind), "gerbe connue : %s" % kind)
	var forms := ["arc", "trait", "anneau", "colonne", "dome", "ruban", "sceau"]
	for form: String in d["formes"]:
		assert_has(forms, form, "forme connue : %s" % form)


func test_painted_images_are_white_on_transparent() -> void:
	for section: String in ["particules", "formes"]:
		for key: String in FxPainted.painted()[section]:
			var img := FxPainted.texture(section, key).get_image()
			if img.is_compressed():
				img.decompress()
			assert_true(img.detect_alpha() != Image.ALPHA_NONE, "%s : fond transparent" % key)
			assert_lte(maxi(img.get_width(), img.get_height()), 1024, "%s : taille mobile" % key)


func test_missing_image_keeps_computed_drawing() -> void:
	FxPainted._data = {"particules": {"eclat": {"texture": "res://assets/fx/absente.webp"}}}
	FxPainted._loaded = true
	assert_null(FxPainted.particle_material("eclat"))
	var p := FxParticles.make("eclat", Color.RED, 1.0, 1.0)
	assert_eq((p.mesh as QuadMesh).material, FxParticles.particles_material(), "dessin calculé")
	p.free()


func test_present_image_gives_painted_material() -> void:
	FxPainted._data = {"particules": {"brume": {"texture": "res://assets/ui/portraits/alma.webp", "tourne": true}},
		"formes": {"arc": {"texture": "res://assets/ui/portraits/alma.webp"}}}
	FxPainted._loaded = true
	if not ResourceLoader.exists("res://assets/ui/portraits/alma.webp"):
		pending("pas d'image d'essai")
		return
	var p := FxParticles.make("brume", Color.WHITE, 1.0, 1.0)
	var mat := (p.mesh as QuadMesh).material as StandardMaterial3D
	assert_not_null(mat.albedo_texture, "la gerbe prend son image")
	assert_eq(mat.blend_mode, BaseMaterial3D.BLEND_MODE_ADD)
	assert_eq(p.angle_max, 180.0, "elle tourne au hasard")
	p.free()
	assert_not_null(FxPainted.shape_material("arc").albedo_texture)
	assert_null(FxPainted.shape_material("dome"), "forme sans image : dessin calculé")


func test_forms_carry_name_and_uv() -> void:
	var meshes := {"arc": FxMeshes.arc(), "trait": FxMeshes.thrust(), "anneau": FxMeshes.ring(),
		"colonne": FxMeshes.column(), "dome": FxMeshes.dome(), "sceau": FxMeshes.disc()}
	for form: String in meshes:
		var mesh: ArrayMesh = meshes[form]
		assert_eq(FxMeshes.form_of(mesh), form)
		var arrays := mesh.surface_get_arrays(0)
		assert_not_null(arrays[Mesh.ARRAY_TEX_UV], "%s : coordonnées de texture" % form)
	var arrays := FxMeshes.arc().surface_get_arrays(0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	assert_almost_eq(uvs[0].x, 0.0, 0.001)
	assert_almost_eq(uvs[uvs.size() - 1].x, 1.0, 0.001, "u va d'un bout à l'autre du trait")


func test_every_entry_has_its_painted_image() -> void:
	var painted := FxPainted.painted()
	assert_eq((painted["particules"] as Array).size(), (FxPainted.data()["particules"] as Dictionary).size())
	assert_eq((painted["formes"] as Array).size(), (FxPainted.data()["formes"] as Dictionary).size())
	assert_not_null(FxPainted.particle_material("flammes"), "les flammes sont peintes")
	assert_eq(FxPainted.scale("flammes"), 1.7)


func test_shape_cache_keeps_high_and_low_subdivision_counts_separate() -> void:
	var arc_high:=FxMeshes.arc(.73,.09,-61,124,24)
	var arc_low:=FxMeshes.arc(.73,.09,-61,124,8)
	assert_eq((arc_high.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),50)
	assert_eq((arc_low.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),18)
	assert_ne(arc_high,arc_low,"un effet bas ne reprend pas le maillage haut mis en cache")
	assert_eq(FxMeshes.arc(.73,.09,-61,124,8),arc_low)
	var ring_high:=FxMeshes.ring(.93,.97,1.01,true,24)
	var ring_low:=FxMeshes.ring(.93,.97,1.01,true,12)
	assert_eq((ring_high.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),288)
	assert_eq((ring_low.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(),144)
	assert_ne(ring_high,ring_low)
	assert_eq(FxMeshes.ring(.93,.97,1.01,true,12),ring_low)
