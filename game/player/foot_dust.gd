class_name FootDust
extends Node3D
## Poussière sous les pas du héros (`data/player/poussiere.json`) : tous les pas_marche ou
## pas_course mètres parcourus, un petit nuage se lève sous ses pieds et retombe. Réserve de
## nuages réutilisés (un appel de dessin chacun, tant qu'il vit), aucun calcul quand le héros
## est immobile, dans l'eau ou en l'air, coupé au niveau de graphismes « bas ».

const DUST_PATH: String = "res://data/player/poussiere.json"
const SPLASH_PATH: String = "res://data/player/eclaboussures.json"

static var _data: Dictionary = {}
static var _splash: Dictionary = {}

## Réglages de ce nuage : la poussière des pas ou les éclaboussures de la nage.
var spec: Dictionary = {}

var _pool: Array[GPUParticles3D] = []
var _next: int = 0
var _walked: float = 0.0
var enabled: bool = true


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DUST_PATH)
	return _data


static func splash_data() -> Dictionary:
	if _splash.is_empty():
		_splash = DataFile.load_dict(SPLASH_PATH)
	return _splash


## [param splashes] : éclaboussures de l'eau au lieu de la poussière des pas.
func _init(splashes: bool = false) -> void:
	spec = splash_data() if splashes else data()
	name = "Eclaboussures" if splashes else "Poussiere"
	top_level = true
	for i in int(spec.get("reserve", 6)):
		var puff := _make_puff()
		add_child(puff)
		_pool.append(puff)


## À appeler à chaque image physique : [param at] position des pieds, [param speed] vitesse
## réelle (m/s), [param running] course, [param grounded] pieds au sol.
func feed(at: Vector3, speed: float, running: bool, grounded: bool, delta: float) -> void:
	if not enabled or not grounded or speed < 0.3:
		return
	_walked += speed * delta
	var stride := float(spec.get("pas_course" if running else "pas_marche", 1.1))
	if _walked < stride:
		return
	_walked = fmod(_walked, stride)
	puff_at(at)


## Lève un nuage en [param at] ; rend ce nuage. [param strength] : gonfle la gerbe (entrée dans l'eau).
func puff_at(at: Vector3, strength: float = 1.0) -> GPUParticles3D:
	var puff := _pool[_next]
	_next = (_next + 1) % _pool.size()
	puff.global_position = at + Vector3(0, 0.03, 0)
	puff.scale = Vector3.ONE * strength
	puff.restart()
	return puff


func in_flight() -> int:
	var count := 0
	for puff in _pool:
		if puff.emitting:
			count += 1
	return count


func _make_puff() -> GPUParticles3D:
	var puff := GPUParticles3D.new()
	puff.amount = int(spec.get("particules", 5))
	puff.lifetime = float(spec.get("duree", 0.7))
	puff.one_shot = true
	puff.explosiveness = 1.0
	puff.emitting = false
	puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	puff.local_coords = false
	var material := ParticleProcessMaterial.new()
	material.direction = Vector3.UP
	material.spread = 70.0
	material.initial_velocity_min = 0.2
	material.initial_velocity_max = float(spec.get("montee", 0.35))
	material.gravity = Vector3(0, -0.15, 0)
	material.damping_min = 0.6
	material.damping_max = 1.0
	material.scale_min = 0.6
	material.scale_max = 1.2
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	var ramp := GradientTexture1D.new()
	ramp.gradient = fade
	material.color_ramp = ramp
	puff.process_material = material
	var quad := QuadMesh.new()
	var size := float(spec.get("taille", 0.16))
	quad.size = Vector2(size, size)
	var draw := StandardMaterial3D.new()
	draw.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	draw.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	draw.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	draw.vertex_color_use_as_albedo = true
	var color := Color(str(spec.get("couleur", "#b8a58a")))
	color.a = float(spec.get("opacite", 0.28))
	draw.albedo_color = color
	draw.albedo_texture = _soft_disc()
	quad.material = draw
	puff.draw_pass_1 = quad
	return puff


## Disque au bord fondu : sans lui, chaque grain du nuage se voit comme un carré.
static func _soft_disc() -> GradientTexture2D:
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	var disc := GradientTexture2D.new()
	disc.gradient = fade
	disc.fill = GradientTexture2D.FILL_RADIAL
	disc.fill_from = Vector2(0.5, 0.5)
	disc.fill_to = Vector2(0.5, 0.0)
	disc.width = 32
	disc.height = 32
	return disc
