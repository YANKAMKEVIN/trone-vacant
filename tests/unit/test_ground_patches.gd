extends GutTest
## Zones de sol (tapis, herbe, sentier, bassin) et ciel des lieux ouverts.

const FLOOR := {"sol": {"albedo": "res://assets/decor/salle_du_trone/textures/sol.jpg",
	"tile_m": 2.0}}


func test_flat_zone_sits_on_the_floor_without_collision() -> void:
	var zone := GroundPatches.place({"id": "tapis", "surface": "sol", "centre": [1.0, -2.0],
		"taille": [4.0, 6.0]}, FLOOR)
	assert_true(zone is MeshInstance3D, "pas de corps : on marche dessus")
	var mesh := (zone as MeshInstance3D).mesh as BoxMesh
	assert_eq(mesh.size, Vector3(4.0, GroundPatches.DEFAULT_HEIGHT, 6.0))
	# Le dessus affleure à son épaisseur : le centre est à mi-hauteur.
	assert_almost_eq(zone.position, Vector3(1.0, GroundPatches.DEFAULT_HEIGHT / 2.0, -2.0),
		Vector3.ONE * 0.0001)
	var material := (zone as MeshInstance3D).material_override as StandardMaterial3D
	assert_not_null(material.albedo_texture, "habillée de sa texture peinte")
	zone.free()


func test_pool_is_solid_and_raised() -> void:
	var pool := GroundPatches.place({"id": "bassin", "surface": "eau", "centre": [0.0, 5.0],
		"taille": [2.4, 3.0], "hauteur": 0.1, "y": 0.2, "solide": true, "metal": 0.4}, {})
	assert_true(pool is StaticBody3D)
	assert_almost_eq(pool.position.y, 0.15, 0.0001, "dessus à 20 cm")
	var shape := (pool.get_child(1) as CollisionShape3D).shape as BoxShape3D
	assert_gte(shape.size.y, 1.0, "on ne l'enjambe pas d'un pas")
	var material := (pool.get_child(0) as MeshInstance3D).material_override as StandardMaterial3D
	assert_almost_eq(material.metallic, 0.4, 0.0001)
	pool.free()


func test_missing_texture_falls_back_to_color() -> void:
	var zone := GroundPatches.place({"surface": "absente", "couleur": "335533"}, FLOOR)
	var material := (zone as MeshInstance3D).material_override as StandardMaterial3D
	assert_null(material.albedo_texture)
	assert_eq(material.albedo_color, Color("335533"))
	zone.free()


func test_open_sky_replaces_the_flat_background() -> void:
	var world := RoomLighting._environment({}, {"haut": "102040", "horizon": "f0b48a"},
		{"couleur": "c0a080", "densite": 0.01})
	var environment := world.environment
	assert_eq(environment.background_mode, Environment.BG_SKY)
	var sky := environment.sky.sky_material as ProceduralSkyMaterial
	assert_eq(sky.sky_top_color, Color("102040"))
	assert_eq(sky.sky_horizon_color, Color("f0b48a"))
	assert_eq(environment.fog_light_color, Color("c0a080"))
	assert_almost_eq(environment.fog_density, 0.01, 0.0001)
	world.free()


func test_closed_room_keeps_its_dark_background() -> void:
	var world := RoomLighting._environment({})
	assert_eq(world.environment.background_mode, Environment.BG_COLOR)
	world.free()


func test_prop_tint_darkens_its_own_copy_only() -> void:
	var model := "res://assets/decor/prologue/fromager.glb"
	var tinted := PropPlacer.place({"id": "a", "model": model, "tint": "808080"})
	var plain := PropPlacer.place({"id": "b", "model": model})
	# Dans l'arbre, comme dans un lieu (libérer hors de l'arbre un nœud à matériau de surface
	# remplacé fait râler le moteur).
	add_child_autofree(tinted)
	add_child_autofree(plain)
	var mesh := tinted.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	var color := (mesh.get_active_material(0) as BaseMaterial3D).albedo_color
	assert_almost_eq(color.r, Color("808080").r, 0.01, "teinte appliquée")
	var other := plain.find_children("*", "MeshInstance3D", true, false)[0] as MeshInstance3D
	assert_eq((other.get_active_material(0) as BaseMaterial3D).albedo_color, Color.WHITE,
		"le modèle partagé n'est pas touché")


func test_a_faded_edge_can_wander() -> void:
	var zone := {"id": "essai", "surface": "herbe", "centre": [0, 0], "taille": [20, 4], "fondu": 1.0}
	var plain: PackedColorArray = _faded(zone).mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
	zone.meandre = 0.0
	assert_eq(_faded(zone).mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR], plain, "inactif par défaut")
	zone.meandre = 1.5
	assert_ne(_faded(zone).mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR], plain)


func _faded(zone: Dictionary) -> MeshInstance3D:
	return autofree(GroundPatches.faded(zone, {"herbe": {"albedo": "res://assets/decor/chapitre1/textures/monts_herbe.jpg"}}))
