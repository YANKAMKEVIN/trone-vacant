class_name RoomLighting
extends RefCounted
## Lumières et ambiance d'une salle ([RoomLayout]) : torches, braseros, lune, environnement.
## Règle de la bible artistique : l'ambiance vient de la lumière du moteur. Les ombres des
## torches ne sont allumées qu'au niveau de graphismes qui le permet (`Graphics.apply_to_scene`).

const FLAME: Texture2D = preload("res://assets/fx/flamme_2d.webp")


## [param outdoor] : le ciel, le soleil et l'ambiance viennent du climat ([ClimateSky]) ; la
## salle garde ses torches et ses feux.
static func build(layout: RoomLayout, parent: Node3D, outdoor: bool = false, moment: String = "") -> void:
	var root := Node3D.new()
	root.name = "Lumieres"
	parent.add_child(root)
	var index := 0
	for torch: Dictionary in layout.data.get("torches", []):
		var at: Array = torch.position
		var light := OmniLight3D.new()
		light.name = "Torche%d" % index
		light.position = Vector3(at[0], at[1] + layout.ground_y(at[0], at[2]), at[2])
		light.light_color = Color(torch.get("color", "ffb25e"))
		light.light_energy = torch.get("energy", 2.0)
		light.omni_range = torch.get("range", 8.0)
		light.omni_attenuation = 1.4
		# Ombre en deux passes au lieu de six (cube) : mesure S24 du 9 décembre, 916 000
		# triangles au niveau haut pour un budget de 800 000.
		light.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
		light.set_meta("casts_shadow", torch.get("shadow", false))
		root.add_child(light)
		if torch.get("flame", true):
			root.add_child(_flame(light.position, light.light_color))
			light.add_child(FireFlicker.new())
		if torch.get("fumee", false):
			root.add_child(SmokePuffs.build(light.position, 3.2))
		index += 1
	var moon_data: Dictionary = {} if outdoor else layout.data.get("moon", {})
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
		if moon_data.has("remplissage"):
			root.add_child(_sky_fill(moon_data))
	LightShafts.build(layout.data.get("light_shafts", []), root, moment)
	# En plein air, le climat ([ClimateSky]) pose le ciel ; sinon le ciel peint du lieu
	# (« ciel ») ou le fond sombre d'une salle.
	if not outdoor:
		var world := _environment(layout.data.get("ambient", {}), layout.data.get("ciel", {}),
			layout.data.get("brume", {}))
		root.add_child(world)
		PlaceSky.paint(world, layout.data)


## Le ciel d'en face éclaire doucement les faces tournées vers le joueur (`moon.remplissage` :
## `couleur`, `energie`) : sans lui, un tronc à contre-jour de la lune est un aplat noir. Sans ombre.
static func _sky_fill(moon: Dictionary) -> DirectionalLight3D:
	var fill := DirectionalLight3D.new()
	fill.name = "ContreJour"
	fill.light_color = Color(str(moon.remplissage.couleur))
	fill.light_energy = float(moon.remplissage.energie)
	fill.light_specular = 0.0
	fill.shadow_enabled = false
	fill.rotation_degrees = Vector3(-50.0, float(moon.rotation_deg[1]) + 150.0, 0.0)
	return fill


## Feu de brasero : des flammes en particules (quads toujours face caméra, additifs, sans
## ombre) qui montent et s'éteignent ; la lumière du feu vacille avec [FireFlicker].
static func _flame(at: Vector3, color: Color) -> Node3D:
	var fire := CPUParticles3D.new()
	fire.name = "Feu"
	fire.position = at - Vector3(0, 0.1, 0)
	fire.amount = 9
	fire.lifetime = 0.7
	fire.local_coords = false
	fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	fire.emission_sphere_radius = 0.08
	fire.direction = Vector3.UP
	fire.spread = 6.0
	fire.gravity = Vector3(0, 0.5, 0)
	fire.initial_velocity_min = 0.1
	fire.initial_velocity_max = 0.3
	fire.scale_amount_min = 0.6
	fire.scale_amount_max = 1.1
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 0.6))
	shrink.add_point(Vector2(0.3, 1.0))
	shrink.add_point(Vector2(1, 0.1))
	fire.scale_amount_curve = shrink
	# Les langues de feu naissent chaudes et s'éteignent en rougissant, teintées par la lumière.
	var ramp := Gradient.new()
	ramp.set_color(0, Color(1, 1, 1, 0.0))
	ramp.set_color(1, Color(1.0, color.g * 0.5, 0.2, 0.0))
	ramp.add_point(0.15, Color(1, 1, 1, 0.95))
	ramp.add_point(0.6, Color(1.0, 0.8, 0.6, 0.7))
	fire.color_ramp = ramp
	var quad := QuadMesh.new()
	quad.size = Vector2(0.95, 1.1)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	# Flamme peinte, en mélange normal : des points additifs brûlaient au blanc.
	material.albedo_texture = FLAME
	quad.material = material
	fire.mesh = quad
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return fire


static func soft_dot() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 64
	texture.height = 64
	return texture


## Ambiance : couleur de fond (salle fermée) ou ciel peint en dégradé (`ciel` : `haut`,
## `horizon`, `sol` ; lieu à ciel ouvert) ; brume (`brume` : `couleur`, `densite`).
static func _environment(ambient: Dictionary, sky: Dictionary = {},
		mist: Dictionary = {}) -> WorldEnvironment:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("090f13")
	if not sky.is_empty():
		environment.background_mode = Environment.BG_SKY
		environment.sky = sky_for(sky)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(ambient.get("color", "33434d"))
	environment.ambient_light_energy = ambient.get("energy", 1.0)
	environment.tonemap_exposure = ambient.get("exposure", 1.0)
	environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	environment.glow_enabled = true
	environment.glow_intensity = 0.6
	environment.glow_bloom = 0.1
	environment.fog_enabled = true
	environment.fog_light_color = Color(str(mist.get("couleur", "16232b")))
	environment.fog_density = float(mist.get("densite", 0.02))
	# Le ciel reste lisible derrière la brume.
	environment.fog_sky_affect = 0.25
	var world := WorldEnvironment.new()
	world.name = "Ambiance"
	world.environment = environment
	return world


## Ciel en dégradé : zénith, horizon, et sous l'horizon (au-delà des murs).
static func sky_for(sky: Dictionary) -> Sky:
	var material := ProceduralSkyMaterial.new()
	material.sky_top_color = Color(str(sky.get("haut", "0b1530")))
	material.sky_horizon_color = Color(str(sky.get("horizon", "2a3a5a")))
	material.ground_horizon_color = material.sky_horizon_color
	material.ground_bottom_color = Color(str(sky.get("sol", "0a0d10")))
	material.sun_angle_max = 1.0
	material.sky_energy_multiplier = float(sky.get("energie", 1.0))
	var result := Sky.new()
	result.sky_material = material
	# Ciel fixe : calculé une fois, rien à mettre à jour à chaque image (mobile).
	result.process_mode = Sky.PROCESS_MODE_QUALITY
	result.radiance_size = Sky.RADIANCE_SIZE_32
	return result
