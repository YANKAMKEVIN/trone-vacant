class_name Weather2D
extends Node2D
## La météo du récit sur un lieu peint : les mêmes conditions et les mêmes réglages qu'en 3D
## ([PlaceClimate], [SkyProfile], `data/climat/rendu.json`) : pluie et ses ronds au sol, brume qui
## passe devant les corps, fumée, grains portés par le vent, lucioles, éclairs.
## Le nœud suit la caméra et couvre la vue ; les particules vivent dans le monde (elles ne glissent
## pas avec Kamé). Rien en intérieur ; au niveau de graphismes bas, ni nappe ni fumée.

## Au-dessus des corps et de l'avant-plan peint, sous les commandes.
const Z: int = 60
## Part des particules de la 3D (elles y remplissent un volume, ici une vue) [D].
const SHARE: float = 0.5
## Part de l'opacité d'une nappe : elle passe devant les corps, qui doivent rester nets [D].
const MIST_SHARE: float = 0.95
## Lumière du lieu au plus fort d'un éclair : la peinture s'éclaire, elle n'est pas voilée de blanc ;
## un quart avec « mouvements réduits » [D].
const FLASH: float = 1.0
## Vitesse d'une nappe (px d'écran par seconde) [D].
const DRIFT: float = 26.0

static var _cloud: Texture2D
static var _ring: Texture2D

var effects: Array[Dictionary] = []
## Vue couverte (px du parent) et taille d'un px d'écran dans ce repère.
var view: Vector2 = Vector2(1920, 1080)
var unit: float = 1.0
var camera: Camera2D
var _mists: Array[Sprite2D] = []
## Lumière du lieu ([CanvasModulate]) que l'éclair relève, et sa teinte au repos.
var _light: CanvasModulate
var _rest: Color = Color.WHITE
## Les feux peints portent leur propre teinte du lieu : elle suit l'éclair, sinon un carré sombre reste.
var _ambience: Ambience2D
var _bolt: Dictionary = {}
## Part en milieu de période : pas d'éclair pendant le fondu d'arrivée.
var _time: float = 3.5


## Météo de [param place], null s'il fait beau ou en intérieur.
static func attach(place: Place2D) -> Weather2D:
	TerrainMark2D.attach(place)
	# Un lieu peint en intérieur (la Tour de Mvondo) n'a pas de ciel, même si la 3D l'ouvre.
	if bool(place.layout.data.get("interieur", false)):
		return null
	var found := effects_of(PlaceSound2D.conditions(place.layout.id, place.state), Graphics.tier)
	if found.is_empty():
		return null
	var screen := place.get_viewport_rect().size / place.camera.zoom.x
	var node := create(found, screen, 1.0 / place.camera.zoom.x)
	node.camera = place.camera
	node.position = place.camera.position
	node._light = place.get_node_or_null("Eclairage") as CanvasModulate
	node._ambience = place.get_node_or_null("Ambiance") as Ambience2D
	place.add_child(node)
	return node


## La même sur le fond de combat [param rect]  ; les nappes y sont déjà peintes et animées, et l'éclair
## du lieu éclaire aussi le combat.
static func attach_backdrop(rect: Control, place_id: String, state: GameState) -> Weather2D:
	TerrainMark2D.attach_backdrop(rect, place_id, state)
	var found := effects_of(PlaceSound2D.conditions(place_id, state), Graphics.tier).filter(
		func(e: Dictionary) -> bool: return not str(e.famille) in ["nappes", "eclairs"])
	if found.is_empty():
		return null
	var node := create(found, rect.size, rect.size.x / 1920.0)
	node.position = rect.size / 2.0
	rect.add_child(node)
	return node


## Effets à dessiner sous [param conditions] au niveau [param tier].
static func effects_of(conditions: Dictionary, tier: String) -> Array[Dictionary]:
	if conditions.is_empty() or bool(conditions.get("interieur", false)):
		return []
	var found: Array[Dictionary] = []
	for effect: Dictionary in SkyProfile.build(conditions, tier).effets:
		if tier != "bas" or not str(effect.famille) in ["nappes", "volutes"]:
			found.append(effect)
	return found


static func create(found: Array[Dictionary], size: Vector2, px: float) -> Weather2D:
	var node := Weather2D.new()
	node.name = "Meteo"
	node.z_index = Z
	node.effects = found
	node.view = size
	node.unit = px
	return node


func _ready() -> void:
	for effect in effects:
		if effect.has("assombrit") and str(effect.famille) in ["pluie", "eclairs"]:
			var dim := float(effect.assombrit)
			_veil("Voile", CanvasItemMaterial.BLEND_MODE_MUL).color = Color(dim, dim * 1.02, minf(1.0, dim * 1.08))
		match str(effect.famille):
			"pluie":
				_rain(effect)
			"nappes":
				_add_mists(effect)
			"volutes":
				_wisps(effect)
			"grains":
				_grains(effect)
			"lucioles":
				_fireflies(effect)
			"eclairs":
				_bolt = effect
				if _light == null:
					_light = CanvasModulate.new()
					_light.name = "Eclair"
					add_child(_light)
				_rest = _light.color


func _process(delta: float) -> void:
	_time += delta
	if camera != null:
		position = camera.position
	for i in _mists.size():
		_drift(_mists[i], i, delta)
	if _light != null and not _bolt.is_empty():
		var power := SkyProfile.flash(_time, float(_bolt.get("periode", 7.0)), float(_bolt.get("duree", 0.3)))
		power = minf(1.0, power * float(_bolt.get("energie", 1.0)))
		if Settings.values.switch("mouvements_reduits"):
			power *= 0.25
		var lit := Color(str(_bolt.get("couleur", "#ffffff"))) * FLASH
		var now := _rest.lerp(Color(lit.r, lit.g, lit.b), power)
		if now != _light.color:
			_light.color = now
			if _ambience != null:
				_ambience.set_ambient(now)


## Une nappe garde sa place dans le monde, suit le vent, et revient de l'autre côté hors de la vue.
func _drift(mist: Sprite2D, i: int, delta: float) -> void:
	var phase := float(i) * 1.7
	var home: Vector2 = mist.get_meta("monde")
	home.x += DRIFT * unit * float(mist.get_meta("allure")) * delta
	mist.set_meta("monde", home)
	var half := mist.texture.get_size() * mist.scale / 2.0
	var span := view / 2.0 + half
	mist.position = Vector2(wrapf(home.x - position.x, -span.x, span.x), wrapf(home.y - position.y, -span.y, span.y))
	mist.modulate.a = float(mist.get_meta("voile")) * (0.8 + 0.2 * sin(_time * 0.4 + phase))


func _add_mists(effect: Dictionary) -> void:
	var count := int(effect.get("nappes", 0))
	var color := Color(str(effect.get("couleur", "#ffffff")))
	for i in count:
		var mist := Sprite2D.new()
		mist.name = "Nappe_%d" % _mists.size()
		mist.texture = cloud_texture()
		mist.scale = Vector2(7.0, 2.8) * unit * lerpf(0.8, 1.3, fposmod(i * 0.382, 1.0))
		mist.flip_h = i % 2 == 1
		mist.modulate = color
		# Suite de Halton : des nappes réparties sans hasard ni alignement.
		var home := position + Vector2(fposmod(i * 0.5 + floorf(i / 2.0) * 0.25, 1.0) - 0.5, fposmod(i * 0.618, 1.0) - 0.5) * view * 1.3
		mist.set_meta("monde", home)
		mist.set_meta("allure", lerpf(0.5, 1.2, fposmod(i * 0.618, 1.0)))
		mist.set_meta("voile", float(effect.get("opacite", 0.3)) * MIST_SHARE)
		add_child(mist)
		_mists.append(mist)
		_drift(mist, i, 0.0)


func _rain(effect: Dictionary) -> void:
	var speed := float(effect.get("vitesse", 10.0)) * 110.0 * unit
	var drops := _particles("Pluie", effect, Vector2(view.x * 0.6, 4.0), view.y * 1.15 / speed)
	drops.position.y = -view.y * 0.58
	drops.direction = Vector2(-0.12, 1.0)
	drops.spread = 1.5
	drops.initial_velocity_min = speed
	drops.initial_velocity_max = speed * 1.15
	drops.texture = streak_texture()
	drops.particle_flag_align_y = true
	drops.scale_amount_min = float(effect.get("longueur", 0.5)) * 1.1 * unit
	drops.scale_amount_max = drops.scale_amount_min * 1.5
	# Ronds des gouttes sur le sol.
	var rings := _particles("Ronds", effect, view * 0.5, 0.45)
	rings.amount = maxi(8, drops.amount / 3)
	rings.texture = ring_texture()
	rings.scale_amount_min = 0.45 * unit
	rings.scale_amount_max = 0.8 * unit
	rings.scale_amount_curve = _grow()
	rings.color_ramp = _ramp(false)


func _wisps(effect: Dictionary) -> void:
	var p := _particles("Volutes", effect, view * 0.5, 6.0)
	p.amount = maxi(4, p.amount / 2)
	p.color.a *= 0.6
	p.texture = cloud_texture()
	p.direction = Vector2(0.2, -1.0)
	p.spread = 15.0
	p.initial_velocity_min = float(effect.get("vitesse", 0.5)) * 30.0 * unit
	p.initial_velocity_max = p.initial_velocity_min * 1.6
	p.scale_amount_min = float(effect.get("taille", 2.0)) * 0.35 * unit
	p.scale_amount_max = p.scale_amount_min * 1.5
	p.color_ramp = _ramp(true)


func _grains(effect: Dictionary) -> void:
	var raw: Array = effect.get("direction", [1.0, 0.0, 0.0])
	var p := _particles("Grains_%s" % effect.get("id", ""), effect, view * 0.6, 4.0)
	p.direction = Vector2(float(raw[0]), -float(raw[1]) + float(raw[2]) * 0.3).normalized()
	p.spread = 60.0 if bool(effect.get("pres", false)) else 8.0
	p.initial_velocity_min = float(effect.get("vitesse", 1.0)) * 70.0 * unit
	p.initial_velocity_max = p.initial_velocity_min * 1.5
	p.color_ramp = _ramp(true)
	var size := (float(effect.get("taille", 0.05)) * 60.0 + 4.0) * unit
	if effect.has("longueur"):
		p.texture = streak_texture()
		p.particle_flag_align_y = true
		size = float(effect.longueur) * unit
	else:
		p.texture = Ambience2D.glow_texture()
		size /= float(p.texture.get_width()) / 2.0
	p.scale_amount_min = size * 0.7
	p.scale_amount_max = size * 1.3


func _fireflies(effect: Dictionary) -> void:
	var p := _particles("Lucioles", effect, view * 0.5, 5.0)
	p.texture = Ambience2D.glow_texture()
	p.spread = 180.0
	p.initial_velocity_min = 8.0 * unit
	p.initial_velocity_max = 26.0 * unit
	p.scale_amount_min = 0.07 * unit
	p.scale_amount_max = 0.14 * unit
	p.color_ramp = _ramp(true)
	p.material = _blend(CanvasItemMaterial.BLEND_MODE_ADD)


## Particules de [param effect] nées dans ± [param half] autour du centre de la vue.
func _particles(node_name: String, effect: Dictionary, half: Vector2, lifetime: float) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = node_name
	p.local_coords = false
	p.amount = maxi(1, roundi(int(effect.get("quantite", 1)) * SHARE))
	p.lifetime = lifetime
	p.preprocess = lifetime
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = half
	p.gravity = Vector2.ZERO
	var color := Color(str(effect.get("couleur", "#ffffff")))
	color.a = minf(1.0, float(effect.get("opacite", 0.4)) * 1.8)
	p.color = color
	add_child(p)
	return p


func _veil(node_name: String, mode: CanvasItemMaterial.BlendMode) -> ColorRect:
	var rect := ColorRect.new()
	rect.name = node_name
	rect.size = view * 1.1
	rect.position = -rect.size / 2.0
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.material = _blend(mode)
	add_child(rect)
	return rect


static func _blend(mode: CanvasItemMaterial.BlendMode) -> CanvasItemMaterial:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = mode
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return mat


## Transparence d'une particule : [param rise] = elle paraît puis s'efface, sinon elle s'efface.
static func _ramp(rise: bool) -> Gradient:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 0.0 if rise else 1.0))
	g.set_color(1, Color(1, 1, 1, 0))
	if rise:
		g.add_point(0.3, Color.WHITE)
		g.add_point(0.7, Color.WHITE)
	return g


static func _grow() -> Curve:
	var c := Curve.new()
	c.add_point(Vector2(0, 0.2))
	c.add_point(Vector2(1, 1))
	return c


## Trait de pluie ou de vent, vertical, effacé aux deux bouts.
static func streak_texture() -> Texture2D:
	var tex := GradientTexture2D.new()
	tex.gradient = _ramp(true)
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	tex.width = 3
	tex.height = 72
	return tex


static func ring_texture() -> Texture2D:
	if _ring == null:
		var img := Image.create(48, 24, false, Image.FORMAT_RGBA8)
		for y in 24:
			for x in 48:
				var r := Vector2((x - 23.5) / 22.0, (y - 11.5) / 10.0).length()
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - absf(r - 0.85) * 7.0, 0.0, 1.0)))
		_ring = ImageTexture.create_from_image(img)
	return _ring


## Banc de brume : un bruit doux fondu vers les bords, calculé une fois.
static func cloud_texture() -> Texture2D:
	if _cloud == null:
		var noise := FastNoiseLite.new()
		noise.seed = 7
		noise.frequency = 0.014
		noise.fractal_octaves = 4
		var img := Image.create(256, 128, false, Image.FORMAT_RGBA8)
		for y in 128:
			for x in 256:
				var edge := Vector2((x - 127.5) / 127.5, (y - 63.5) / 63.5).length()
				var body := smoothstep(0.3, 0.75, 0.5 + noise.get_noise_2d(x, y * 1.8))
				img.set_pixel(x, y, Color(1, 1, 1, body * smoothstep(1.0, 0.25, edge)))
		_cloud = ImageTexture.create_from_image(img)
	return _cloud
