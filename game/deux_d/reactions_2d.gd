class_name Reactions2D
extends Node2D
## Le décor peint répond aux personnages : poussière ou brins sous les pas, herbe qui s'écarte,
## brume qui s'ouvre, et flammes qui éclairent les corps en jetant leur ombre de l'autre côté.
## Au niveau de graphismes bas, l'herbe reste immobile (elle relit la peinture).

const GRASS_SHADER: Shader = preload("res://game/deux_d/grass_2d.gdshader")
const GRASS_RADIUS: float = 70.0
## Grains soulevés par un pas, selon le bruit du sol : couleur, nombre, taille (px), élan (px/s) [D].
const PUFFS: Dictionary = {
	"pas_terre": {"color": Color(0.86, 0.72, 0.52, 0.34), "amount": 7, "size": 26.0, "speed": 26.0, "life": 0.7},
	"pas_herbe": {"color": Color(0.55, 0.68, 0.34, 0.75), "amount": 5, "size": 5.0, "speed": 55.0, "life": 0.45},
}
## Éclat qu'une flamme toute proche ajoute à un corps, et noirceur de l'ombre jetée [D].
const BODY_LIGHT: float = 0.9
const SHADOW_ALPHA: float = 0.38
const PUFF_POOL: int = 4

var place: Place2D
var ambience: Ambience2D
var _mists: Array[ShaderMaterial] = []
var _grass: Polygon2D
var _to_map: Vector2 = Vector2.ONE
var _trail: Vector2
var _puffs: Array[CPUParticles2D] = []
var _next_puff: int = 0
var _last_step: int = 0
var _effort: float = 0.0


static func attach(target: Place2D) -> Reactions2D:
	var node := Reactions2D.new()
	node.name = "Reactions"
	node.place = target
	target.add_child(node)
	return node


func _ready() -> void:
	ambience = place.get_node_or_null("Ambiance") as Ambience2D
	_trail = place.hero.position
	if not place.layout.layers.is_empty():
		var layer: Dictionary = place.layout.layers[0]
		var painting := load(str(layer.image)) as Texture2D
		_to_map = place.layout.size / painting.get_size()
		z_index = int(layer.z) + 1
		if Graphics.tier != "bas":
			_build_grass(painting)
	if ambience != null:
		for mist in ambience.find_children("Brume_*", "Polygon2D", false, false):
			_mists.append((mist as Polygon2D).material as ShaderMaterial)
	var puff: Dictionary = PUFFS.get(str(PlaceSound2D.entry(place.layout.id).get("pas", "")), {})
	if not puff.is_empty():
		for i in PUFF_POOL:
			_puffs.append(_puff(puff))


func _process(delta: float) -> void:
	var feet := place.hero.position
	var figure := place.hero.figure
	var walking := figure != null and figure.walking
	_effort = move_toward(_effort, 1.0 if walking else 0.0, delta * 5.0)
	_trail = _trail.lerp(feet, minf(1.0, delta * 1.6))
	var at := feet / _to_map
	var behind := _trail / _to_map
	for mist in _mists:
		mist.set_shader_parameter("walker", Vector4(at.x, at.y, behind.x, behind.y))
	if _grass != null:
		_move_grass(at)
	var step := figure.steps_done() if walking else 0
	if step > _last_step and not _puffs.is_empty():
		_raise_dust(feet)
	_last_step = step
	if ambience != null:
		for node in get_tree().get_nodes_in_group(Figure2D.GROUP):
			var body := node as Figure2D
			if body.sprite != null and body.is_visible_in_tree() and place.is_ancestor_of(body):
				_light(body, ambience.light_at(place.to_local(body.global_position)))


## Teinte le corps de la couleur des flammes proches et couche son ombre à l'opposé.
func _light(body: Figure2D, light: Dictionary) -> void:
	var power := float(light.power)
	var glow: Color = light.color
	body.sprite.self_modulate = Color(1.0 + glow.r * BODY_LIGHT, 1.0 + glow.g * BODY_LIGHT, 1.0 + glow.b * BODY_LIGHT)
	var shade := body.get_node_or_null("OmbreDeFlamme") as Sprite2D
	if shade == null:
		if power < 0.02:
			return
		shade = _shade(body)
	shade.visible = power >= 0.02
	if not shade.visible:
		return
	shade.frame = body.sprite.frame
	shade.self_modulate = Color(0, 0, 0, SHADOW_ALPHA * smoothstep(0.0, 0.45, power))
	shade.transform = shade_transform(place.to_local(body.global_position) - (light.from as Vector2), power, body.sprite.scale.x)


## Silhouette couchée au sol dans la direction [param away] (px, de la flamme vers le corps) : longue
## loin de la flamme, courte tout près. Le sol est vu de trois quarts, donc tassé en hauteur.
static func shade_transform(away: Vector2, power: float, size: float) -> Transform2D:
	var ground := Vector2(away.x, away.y * 1.4)
	ground = ground.normalized() if ground.length() > 1.0 else Vector2.DOWN
	var side := Vector2(-ground.y, ground.x)
	if side.x < 0.0:
		side = -side
	var length := lerpf(0.95, 0.5, clampf(power, 0.0, 1.0))
	return Transform2D(Vector2(side.x, side.y * 0.5) * size, Vector2(ground.x, ground.y * 0.5) * -length * size, Vector2.ZERO)


func _shade(body: Figure2D) -> Sprite2D:
	var shade := Sprite2D.new()
	shade.name = "OmbreDeFlamme"
	shade.texture = body.sprite.texture
	shade.hframes = body.sprite.hframes
	shade.vframes = body.sprite.vframes
	shade.centered = false
	shade.offset = body.sprite.offset
	body.add_child(shade)
	body.move_child(shade, 0)
	return shade


func _build_grass(painting: Texture2D) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = GRASS_SHADER
	mat.set_shader_parameter("radius", GRASS_RADIUS)
	var box := Rect2(-GRASS_RADIUS, -GRASS_RADIUS, GRASS_RADIUS * 2.0, GRASS_RADIUS * 2.0)
	_grass = AmbienceAir2D.polygon("Herbe", AmbienceData2D.corners(box), painting, _to_map, mat)
	add_child(_grass)


func _move_grass(at: Vector2) -> void:
	_grass.visible = _effort > 0.01
	_grass.position = at * _to_map
	_grass.texture_offset = at
	var mat := _grass.material as ShaderMaterial
	mat.set_shader_parameter("feet", at)
	mat.set_shader_parameter("strength", _effort)


func _raise_dust(feet: Vector2) -> void:
	var puff := _puffs[_next_puff]
	_next_puff = (_next_puff + 1) % _puffs.size()
	puff.position = feet
	puff.restart()


func _puff(spec: Dictionary) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Pas_%d" % _puffs.size()
	p.emitting = false
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = int(spec.amount)
	p.lifetime = float(spec.life)
	p.texture = Ambience2D.glow_texture()
	p.direction = Vector2.UP
	p.spread = 75.0
	p.gravity = Vector2(0, 30)
	p.damping_min = 30.0
	p.damping_max = 50.0
	p.initial_velocity_min = float(spec.speed) * 0.4
	p.initial_velocity_max = float(spec.speed)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 9.0
	var grain := float(spec.size) / float(p.texture.get_width())
	p.scale_amount_min = grain * 0.6
	p.scale_amount_max = grain * 1.3
	p.color = spec.color
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	add_child(p)
	return p
