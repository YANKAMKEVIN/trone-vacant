class_name BattleEcho2D
extends Node2D
## Le fond de combat peint répond aux coups : feuillages et tissus fouettés par le souffle, brume
## chassée, eau qui se ride, flammes couchées, feuilles ou poussière décrochées par un coup lourd,
## et la lueur d'un coup de feu ou de foudre sur le décor. Posé sur l'[Ambience2D] du fond ;
## [BattleFx2D] et [BattleStage2D] l'appellent par son groupe.

const GROUP: String = "echo_decor_2d"
## Effets d'impact qui soufflent, et leur force (1 : coup franc) [D].
const BLOWS: Dictionary = {"trainee": 0.6, "estoc": 0.6, "griffes": 0.6, "eclat": 0.8, "tourbillon": 1.0, "onde": 1.0,
	"eclat_lourd": 1.5, "onde_large": 1.7, "colonne": 1.5, "eclair_ciel": 1.8, "flammes": 1.1, "eclaboussure": 0.8}
## Effets qui éclairent le décor, et leur puissance [D].
const LIGHTS: Dictionary = {"flammes": 0.38, "eclair_ciel": 0.6, "colonne": 0.36, "dome": 0.24, "eclat_lourd": 0.16}
## À partir de cette force, le décor lâche feuilles ou poussière.
const HEAVY: float = 1.4
## Portée du souffle (part de la largeur de la peinture), rappel et battement du balancement [D].
const REACH: float = 0.75
const DECAY: float = 2.6
const BEAT: float = 11.0
const SWAY_PX: float = 13.0
const MIST_SECONDS: float = 1.5
const MIST_OPENING: float = 330.0
const RIPPLE_SECONDS: float = 2.2
const GLOW_SECONDS: float = 0.45
## Marge d'image gardée autour de l'écran pour que la secousse ne montre jamais un bord vide.
const MARGIN: float = 0.02

var _rect: Control
var _ambience: Ambience2D
var _cover: float = 1.0
var _painting: Vector2
var _home: Vector2
var _camera: Camera3D
var _sways: Array[Dictionary] = []
var _drops: Array[CPUParticles2D] = []
var _mist_at: Vector2
var _mist_age: float = INF
var _mist_force: float = 0.0
var _ripple_at: Vector2
var _ripple_age: float = INF
var _ripple_force: float = 0.0
var _glow: Sprite2D
var _glow_age: float = INF
var _glow_power: float = 0.0
var _gust: float = 0.0


static func attach(ambience: Ambience2D, rect: TextureRect, cover: float, falls: Array) -> BattleEcho2D:
	var echo := BattleEcho2D.new()
	echo.name = "Echo"
	echo._rect = rect
	echo._ambience = ambience
	echo._cover = cover
	echo._painting = rect.texture.get_size()
	# Le fond déborde un peu de l'écran : la secousse le déplace sans découvrir de bord.
	rect.pivot_offset = rect.size * 0.5
	rect.scale = Vector2.ONE * (1.0 + MARGIN)
	echo._home = rect.position
	ambience.add_child(echo)
	echo._build(falls)
	return echo


func _build(falls: Array) -> void:
	add_to_group(GROUP)
	for node in _ambience.find_children("Souffle_*", "Polygon2D", false, false):
		var box := _bounds((node as Polygon2D).uv)
		_sways.append({"mat": (node as Polygon2D).material, "at": box.get_center(), "blow": 0.0, "age": INF, "dir": 1.0})
	_glow = Sprite2D.new()
	_glow.name = "LueurDeCoup"
	_glow.texture = Ambience2D.glow_texture()
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_glow.material = mat
	_glow.visible = false
	add_child(_glow)
	for fall: Dictionary in falls:
		_drops.append(_drop(fall))


static func _bounds(points: PackedVector2Array) -> Rect2:
	var box := Rect2(points[0], Vector2.ZERO)
	for p in points:
		box = box.expand(p)
	return box


## Feuilles ou poussière décrochées de « zone » : {"zone", "genre": feuilles|poussiere, "couleurs", "taille", "nombre"}.
func _drop(fall: Dictionary) -> CPUParticles2D:
	var zone := AmbienceData2D.rect_of(fall.zone)
	var leaf := str(fall.get("genre", "feuilles")) == "feuilles"
	var p := CPUParticles2D.new()
	p.name = "Chute_%d" % _drops.size()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.75
	p.position = zone.get_center() * _cover
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = zone.size * 0.5 * _cover
	p.amount = maxi(4, int(fall.get("nombre", 14)) / (2 if Graphics.tier == "bas" else 1))
	p.lifetime = 2.4 if leaf else 1.5
	p.direction = Vector2(0, 1)
	p.spread = 70.0
	p.gravity = Vector2(0, 90.0 if leaf else 60.0) * _cover
	p.initial_velocity_min = 10.0 * _cover
	p.initial_velocity_max = 70.0 * _cover
	p.damping_min = 12.0
	p.damping_max = 30.0
	p.angle_max = 360.0
	p.angular_velocity_min = -160.0 if leaf else -20.0
	p.angular_velocity_max = 160.0 if leaf else 20.0
	p.texture = _leaf_texture() if leaf else Ambience2D.glow_texture()
	var grain := float(fall.get("taille", 12.0)) * _cover / float(p.texture.get_width())
	p.scale_amount_min = grain * 0.6
	p.scale_amount_max = grain * 1.3
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.1, 0.75, 1.0])
	var full := 1.0 if leaf else 0.3
	ramp.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, full), Color(1, 1, 1, full), Color(1, 1, 1, 0)])
	p.color_ramp = ramp
	var tints := Gradient.new()
	var colors: Array = fall.get("couleurs", ["5d7a3a"])
	tints.set_color(0, Color(str(colors[0])))
	tints.set_color(1, Color(str(colors[colors.size() - 1])))
	p.color_initial_ramp = tints
	add_child(p)
	return p


static var _leaf: Texture2D


static func _leaf_texture() -> Texture2D:
	if _leaf == null:
		var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var u := (x - 15.5) / 15.0
				var v := absf(y - 15.5) / 15.0
				var edge := 0.42 * (1.0 - u * u) * (1.0 - 0.25 * u)
				var shade := 0.72 if v < 0.06 else (1.0 if y < 16 else 0.86)
				image.set_pixel(x, y, Color(shade, shade, shade, clampf((edge - v) * 9.0, 0.0, 1.0)))
		image.generate_mipmaps()
		_leaf = ImageTexture.create_from_image(image)
	return _leaf


## Un effet [param kind] éclate au point [param at] de l'écran (0 à 1) ; [param calm] : mouvements
## réduits, seule la lueur reste.
func strike(kind: String, at: Vector2, color: Color, strength: float, calm: bool) -> void:
	var hit := (at * _rect.size - _ambience.position) / _cover
	if LIGHTS.has(kind):
		_light(hit, color, float(LIGHTS[kind]) * clampf(strength, 0.8, 1.5))
	if calm or not BLOWS.has(kind):
		return
	var force := float(BLOWS[kind]) * clampf(strength, 0.8, 1.4)
	_gust = maxf(_gust, force)
	for sway in _sways:
		var gap := (sway.at as Vector2) - hit
		var near := 1.0 - minf(1.0, gap.length() / (_painting.x * REACH))
		var push := force * near
		if push > _left(sway):
			sway.blow = push
			sway.age = 0.0
			sway.dir = signf(gap.x) if gap.x != 0.0 else 1.0
	_mist_at = hit
	_mist_age = 0.0
	_mist_force = force
	_ripple_at = hit
	_ripple_age = 0.0
	_ripple_force = force
	if force >= HEAVY:
		for drop in _drops:
			if not drop.emitting:
				drop.restart()


func _light(hit: Vector2, color: Color, power: float) -> void:
	if power < _glow_power * (1.0 - minf(1.0, _glow_age / GLOW_SECONDS)):
		return
	_glow.position = hit * _cover
	_glow.scale = Vector2(1.0, 0.62) * _painting.x * _cover * 0.85 / float(_glow.texture.get_width())
	_glow.modulate = Color(color.r, color.g, color.b, power)
	_glow_power = power
	_glow_age = 0.0
	_glow.visible = true


## La caméra du combat tremble : le fond tremble avec elle, sinon les corps glissent devant lui.
func follow(camera: Camera3D) -> void:
	_camera = camera


func _left(sway: Dictionary) -> float:
	return float(sway.blow) * exp(-DECAY * float(sway.age)) if float(sway.age) < 4.0 else 0.0


func _process(delta: float) -> void:
	_shift()
	for sway in _sways:
		if float(sway.age) > 4.0:
			continue
		sway.age = float(sway.age) + delta
		var swing := _left(sway) * cos(float(sway.age) * BEAT) * float(sway.dir)
		(sway.mat as ShaderMaterial).set_shader_parameter("blow", Vector2(swing, absf(swing) * 0.25) * SWAY_PX)
	_gust = move_toward(_gust, 0.0, delta * 2.2)
	_ambience.gust = _gust
	_sweep(delta)
	if _glow.visible:
		_glow_age += delta
		_glow.modulate.a = _glow_power * pow(1.0 - minf(1.0, _glow_age / GLOW_SECONDS), 1.6)
		_glow.visible = _glow_age < GLOW_SECONDS


func _shift() -> void:
	if not is_instance_valid(_camera):
		return
	var metre := _rect.size.y / (2.0 * maxf(1.0, _camera.position.z) * tan(deg_to_rad(_camera.fov) * 0.5))
	var room := _rect.size * MARGIN * 0.5
	var shift := Vector2(-_camera.h_offset, _camera.v_offset) * metre
	_rect.position = _home + shift.clamp(-room, room)


## La brume s'ouvre à l'impact puis se referme ; l'eau reçoit un anneau qui s'élargit.
func _sweep(delta: float) -> void:
	if _mist_age < MIST_SECONDS:
		_mist_age += delta
		var k := minf(1.0, _mist_age / MIST_SECONDS)
		var open := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.3, 1.0, k)) * MIST_OPENING * minf(1.5, _mist_force)
		_tell("Brume_*", "walker", Vector4(_mist_at.x, _mist_at.y, -9999.0, -9999.0) if k < 1.0 else Vector4.ONE * -9999.0)
		_tell("Brume_*", "opening", maxf(1.0, open))
	if _ripple_age < RIPPLE_SECONDS:
		_ripple_age += delta
		var fade := 1.0 - minf(1.0, _ripple_age / RIPPLE_SECONDS)
		_tell("Eau_*", "ripple", Vector4(_ripple_at.x, _ripple_at.y, _ripple_age, _ripple_force * fade))


func _tell(pattern: String, key: String, value: Variant) -> void:
	for node in _ambience.find_children(pattern, "Polygon2D", false, false):
		((node as Polygon2D).material as ShaderMaterial).set_shader_parameter(key, value)
