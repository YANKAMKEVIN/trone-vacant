class_name RoomLighting
extends RefCounted
## Lumières et ambiance d'une salle ([RoomLayout]) : torches, braseros, lune, environnement.
## Règle de la bible artistique : l'ambiance vient de la lumière du moteur. Les ombres des
## torches ne sont allumées qu'au niveau de graphismes qui le permet (`Graphics.apply_to_scene`).


static func build(layout: RoomLayout, parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "Lumieres"
	parent.add_child(root)
	var index := 0
	for torch: Dictionary in layout.data.get("torches", []):
		var at: Array = torch.position
		var light := OmniLight3D.new()
		light.name = "Torche%d" % index
		light.position = Vector3(at[0], at[1], at[2])
		light.light_color = Color(torch.get("color", "ffb25e"))
		light.light_energy = torch.get("energy", 2.0)
		light.omni_range = torch.get("range", 8.0)
		light.omni_attenuation = 1.4
		light.set_meta("casts_shadow", torch.get("shadow", false))
		root.add_child(light)
		root.add_child(_flame(light.position, light.light_color))
		index += 1
	var moon_data: Dictionary = layout.data.get("moon", {})
	if not moon_data.is_empty():
		var moon := DirectionalLight3D.new()
		moon.name = "Lune"
		var r: Array = moon_data.rotation_deg
		moon.rotation_degrees = Vector3(r[0], r[1], r[2])
		moon.light_color = Color(moon_data.get("color", "9db8ff"))
		moon.light_energy = moon_data.get("energy", 0.5)
		moon.shadow_enabled = true
		moon.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		moon.directional_shadow_max_distance = 40.0
		root.add_child(moon)
	root.add_child(_environment(layout.data.get("ambient", {})))


static func _flame(at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = 0.12
	mesh.height = 0.24
	mesh.radial_segments = 8
	mesh.rings = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.0
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.position = at
	return instance


## Ambiance de la salle : couleur et force de la lumière ambiante, exposition (données du lieu).
static func _environment(ambient: Dictionary) -> WorldEnvironment:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("090f13")
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(ambient.get("color", "33434d"))
	environment.ambient_light_energy = ambient.get("energy", 1.0)
	environment.tonemap_exposure = ambient.get("exposure", 1.0)
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.glow_enabled = true
	environment.glow_intensity = 0.6
	environment.glow_bloom = 0.1
	environment.fog_enabled = true
	environment.fog_light_color = Color("16232b")
	environment.fog_density = 0.02
	var world := WorldEnvironment.new()
	world.name = "Ambiance"
	world.environment = environment
	return world
