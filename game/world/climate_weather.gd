class_name ClimateWeather
extends Node3D
## La météo visible autour de Kamé ([SkyProfile] `effets`) : pluie, nappes de brume, fumée ou
## vapeur qui monte, grains (poussière, givre, vent, insectes), lucioles. Le nœud suit la cible
## (le joueur) : les particules vivent dans le monde (elles ne glissent pas avec lui), les
## nappes se replacent quand il s'éloigne. Les éclairs sont dans [ClimateSky].
##
## Coût mobile : un appel de dessin par effet de particules (quads, sans ombre), un par nappe ;
## les quantités viennent déjà réduites par le niveau de graphismes.

## Côté de la zone couverte autour du joueur, en mètres [D].
const AREA: float = 28.0
## Vent qui pousse les nappes (m/s, [D]) : lent, la brume ne file pas.
const WIND: Vector2 = Vector2(0.35, 0.12)
## Hauteur d'où tombe la pluie au-dessus du joueur [D].
const RAIN_TOP: float = 12.0
## Distance (m) où une particule commence et finit d'apparaître devant la caméra [D].
const NEAR_FADE: Vector2 = Vector2(1.5, 4.0)

var target: Node3D
var _mists: Array[MeshInstance3D] = []
var _time: float = 0.0
var _near: float = 8.0


## Construit les effets de [param effects] ; [param fog_color] teinte les nappes à la lumière
## du moment (une nappe ne luit pas la nuit).
## [param near] : distance minimale d'une nappe au joueur (elle ne passe pas devant la caméra).
static func create(effects: Array[Dictionary], fog_color: Color, near: float = 8.0) -> ClimateWeather:
	var weather := ClimateWeather.new()
	weather.name = "Meteo"
	weather.top_level = true
	weather._near = near
	for effect in effects:
		match String(effect.get("famille")):
			"pluie":
				weather.add_child(_rain(effect))
			"nappes":
				weather._add_mists(effect, fog_color, near)
			"volutes":
				weather.add_child(_wisps(effect))
			"grains":
				weather.add_child(_grains(effect))
			"lucioles":
				weather.add_child(_fireflies(effect))
	return weather


func _process(delta: float) -> void:
	_time += delta
	if target == null or not is_instance_valid(target):
		return
	var at := target.global_position
	global_position = Vector3(at.x, 0.0, at.z)
	# Nappes : chacune reste à sa place dans le monde, et revient de l'autre côté quand Kamé
	# s'en éloigne de plus d'une demi-zone ; elles dérivent lentement.
	for i in _mists.size():
		var mist := _mists[i]
		var home: Vector3 = mist.get_meta("monde")
		# Chaque nappe suit le vent à sa vitesse (les basses vont plus lentement), se gonfle et
		# se dégonfle, et s'éclaircit par moments : la brume vit au lieu de rester posée.
		var phase := float(i) * 1.7
		home.x += WIND.x * mist.get_meta("allure") * delta
		home.z += WIND.y * mist.get_meta("allure") * delta
		home.x += sin(_time * 0.11 + phase) * 0.15 * delta
		mist.set_meta("monde", home)
		var breath := 1.0 + 0.12 * sin(_time * 0.17 + phase)
		mist.scale = Vector3(breath, 1.0 + 0.08 * sin(_time * 0.23 + phase * 2.0), 1.0)
		mist.transparency = clampf(float(mist.get_meta("voile")) + 0.18 * sin(_time * 0.13 + phase), 0.0, 0.9)
		var offset := Vector3(wrapf(home.x - at.x, -AREA / 2, AREA / 2), home.y,
			wrapf(home.z - at.z, -AREA / 2, AREA / 2))
		var flat := Vector2(offset.x, offset.z)
		if flat.length() < _near:
			flat = flat.normalized() * _near if flat.length() > 0.01 else Vector2(0, -_near)
		mist.position = Vector3(flat.x, offset.y, flat.y)


func _add_mists(effect: Dictionary, fog_color: Color, near: float) -> void:
	var count := int(effect.get("nappes", 0))
	var height := float(effect.get("hauteur", 1.0))
	var width := float(effect.get("taille", 12.0))
	var color := fog_color.lerp(Color(String(effect.get("couleur", "#ffffff"))), 0.5)
	color.a = float(effect.get("opacite", 0.4))
	var material := _soft_material(color, false, BaseMaterial3D.BILLBOARD_FIXED_Y)
	material.albedo_texture = _mist_texture()
	var quad := QuadMesh.new()
	quad.size = Vector2(width, height * 2.0)
	quad.material = material
	for i in count:
		# Angle d'or : des nappes réparties sans hasard autour du joueur.
		var angle := i * 2.39996
		var radius := lerpf(near, AREA * 0.5, float(i + 1) / count)
		var mist := MeshInstance3D.new()
		mist.name = "Nappe%d" % i
		mist.mesh = quad
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Posée sur le sol (bord bas transparent) : aucune arête là où elle croiserait le sol.
		var home := Vector3(cos(angle) * radius, height, sin(angle) * radius)
		mist.set_meta("monde", home)
		mist.set_meta("allure", lerpf(0.4, 1.0, fposmod(i * 0.618, 1.0)))
		mist.set_meta("voile", 0.15 + 0.2 * fposmod(i * 0.382, 1.0))
		mist.position = home
		add_child(mist)
		_mists.append(mist)


static func _rain(effect: Dictionary) -> GPUParticles3D:
	var speed := float(effect.get("vitesse", 10.0))
	var process := _process_material(Vector3(AREA / 2, 0.5, AREA / 2), Vector3.DOWN, speed, 3.0)
	var color := Color(String(effect.get("couleur", "#ffffff")))
	color.a = float(effect.get("opacite", 0.3))
	var quad := QuadMesh.new()
	quad.size = Vector2(0.025, float(effect.get("longueur", 0.5)))
	quad.material = _soft_material(color, false, BaseMaterial3D.BILLBOARD_FIXED_Y)
	var particles := _particles("Pluie", effect, quad, process, (RAIN_TOP + 1.0) / speed)
	particles.position.y = RAIN_TOP
	return particles


static func _wisps(effect: Dictionary) -> GPUParticles3D:
	var process := _process_material(Vector3(AREA / 2, 0.2, AREA / 2), Vector3.UP,
		float(effect.get("vitesse", 0.5)), 15.0)
	process.scale_min = 0.6
	process.scale_max = 1.0
	process.scale_curve = _ramp_curve(0.4, 1.4)
	process.color_ramp = _fade_ramp()
	var color := Color(String(effect.get("couleur", "#ffffff")))
	color.a = float(effect.get("opacite", 0.25))
	var quad := QuadMesh.new()
	var size := float(effect.get("taille", 2.0))
	quad.size = Vector2(size, size)
	var material := _soft_material(color, false, BaseMaterial3D.BILLBOARD_ENABLED)
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	return _particles("Volutes", effect, quad, process, 6.0)


static func _grains(effect: Dictionary) -> GPUParticles3D:
	var near := bool(effect.get("pres", false))
	var half := Vector3(2.5, 1.0, 2.5) if near else Vector3(AREA / 2, 3.0, AREA / 2)
	var raw: Array = effect.get("direction", [1.0, 0.0, 0.0])
	var direction := Vector3(float(raw[0]), float(raw[1]), float(raw[2])).normalized()
	var process := _process_material(half, direction, float(effect.get("vitesse", 1.0)),
		60.0 if near else 8.0)
	process.color_ramp = _fade_ramp()
	var color := Color(String(effect.get("couleur", "#ffffff")))
	color.a = float(effect.get("opacite", 0.5))
	var quad := QuadMesh.new()
	var size := float(effect.get("taille", 0.05))
	quad.size = Vector2(float(effect.get("longueur", size)), size)
	var material := _soft_material(color, bool(effect.get("brille", false)),
		BaseMaterial3D.BILLBOARD_ENABLED)
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	var particles := _particles("Grains_" + String(effect.get("id", "")), effect, quad, process, 4.0)
	particles.position.y = half.y + (0.3 if near else 0.0)
	return particles


static func _fireflies(effect: Dictionary) -> GPUParticles3D:
	var process := _process_material(Vector3(AREA / 2.5, 1.0, AREA / 2.5), Vector3.UP,
		float(effect.get("vitesse", 0.3)), 180.0)
	process.color_ramp = _fade_ramp()
	var quad := QuadMesh.new()
	var size := float(effect.get("taille", 0.07))
	quad.size = Vector2(size, size)
	var material := _soft_material(Color(String(effect.get("couleur", "#d8f27a"))), true,
		BaseMaterial3D.BILLBOARD_ENABLED)
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = RoomLighting.soft_dot()
	quad.material = material
	var particles := _particles("Lucioles", effect, quad, process, 5.0)
	particles.position.y = 1.4
	return particles


static func _particles(node_name: String, effect: Dictionary, mesh: Mesh,
		process: ParticleProcessMaterial, lifetime: float) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = node_name
	particles.amount = maxi(1, int(effect.get("quantite", 1)))
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.local_coords = false
	particles.process_material = process
	particles.draw_pass_1 = mesh
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.visibility_aabb = AABB(Vector3(-AREA, -RAIN_TOP - 2.0, -AREA),
		Vector3(AREA * 2, RAIN_TOP * 2 + 4.0, AREA * 2))
	return particles


static func _process_material(half: Vector3, direction: Vector3, speed: float,
		spread: float) -> ParticleProcessMaterial:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = half
	process.direction = direction
	process.spread = spread
	process.initial_velocity_min = speed * 0.85
	process.initial_velocity_max = speed * 1.15
	process.gravity = Vector3.ZERO
	return process


static func _soft_material(color: Color, additive: bool, billboard: int) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	material.billboard_mode = billboard
	material.billboard_keep_scale = true
	material.albedo_color = color
	# Ce qui passe tout près de la caméra s'efface (une goutte ne barre pas l'écran).
	material.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA
	material.distance_fade_min_distance = NEAR_FADE.x
	material.distance_fade_max_distance = NEAR_FADE.y
	return material


## Rampe d'opacité : apparaît, reste, s'efface (pas de particule qui surgit d'un coup).
static func _fade_ramp() -> GradientTexture1D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 0))
	gradient.set_color(1, Color(1, 1, 1, 0))
	gradient.add_point(0.2, Color(1, 1, 1, 1))
	gradient.add_point(0.8, Color(1, 1, 1, 1))
	var texture := GradientTexture1D.new()
	texture.gradient = gradient
	return texture


static func _ramp_curve(from: float, to: float) -> CurveTexture:
	var curve := Curve.new()
	curve.max_value = maxf(from, to)
	curve.add_point(Vector2(0, from))
	curve.add_point(Vector2(1, to))
	var texture := CurveTexture.new()
	texture.curve = curve
	return texture


## Nappe : un ovale très doux, transparent sur tous ses bords (aucune arête visible).
static func _mist_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	gradient.add_point(0.5, Color(1, 1, 1, 0.55))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(0.5, 0.0)
	texture.width = 128
	texture.height = 64
	return texture
