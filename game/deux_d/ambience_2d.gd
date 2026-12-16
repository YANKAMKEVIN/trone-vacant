class_name Ambience2D
extends Node2D
## Vie des décors peints (`data/deux_d/ambiances/<lieu>.json`, [AmbienceData2D]) posée PAR-DESSUS la
## peinture, sous les personnages : l'eau ondule et scintille (la peinture est relue par un shader
## dans le polygone de l'eau), les flammes vacillent avec leur lueur et jettent des braises.
## Léger pour le mobile : une lueur et douze braises par flamme, un polygone par plan d'eau.

const WATER_SHADER: Shader = preload("res://game/deux_d/water_2d.gdshader")
const EMBERS: int = 10
## Portée d'une flamme sur les corps : tant de fois le rayon de sa lueur, et au moins LIGHT_MIN px [D].
const LIGHT_REACH: float = 4.2
const LIGHT_MIN: float = 340.0
const FALL_SHADER: Shader = preload("res://game/deux_d/waterfall_2d.gdshader")
const FLAME_SHADER: Shader = preload("res://game/deux_d/flame_2d.gdshader")

var _glows: Array[Dictionary] = []
var _time: float = 0.0
## Souffle d'un coup sur les flammes du fond de combat ([BattleEcho2D]).
var gust: float = 0.0
static var _glow_texture: Texture2D


## Pose l'ambiance de [param place] (sans fichier d'ambiance : rien).
static func attach(place: Node2D, layout: MapLayout2D) -> Ambience2D:
	var data := AmbienceData2D.load_place(layout.id)
	if data.is_empty() or layout.layers.is_empty():
		return null
	var layer: Dictionary = layout.layers[0]
	var painting := load(str(layer.image)) as Texture2D
	if painting == null:
		return null
	var ambience := Ambience2D.new()
	ambience.name = "Ambiance"
	ambience.z_index = int(layer.z) + 1
	place.add_child(ambience)
	ambience.build(data, painting, layout.size / painting.get_size())
	return ambience


## Pose l'ambiance `<lieu>_combat` sur le fond de combat [param rect] (image couvrant l'écran).
static func attach_backdrop(rect: TextureRect, place_id: String, tint: Color = Color.WHITE) -> Ambience2D:
	var data := AmbienceData2D.load_place(place_id + "_combat")
	if data.is_empty() or rect.texture == null:
		return null
	var image := rect.texture.get_size()
	var cover := maxf(rect.size.x / image.x, rect.size.y / image.y)
	var ambience := Ambience2D.new()
	ambience.name = "Ambiance"
	ambience.position = (rect.size - image * cover) * 0.5
	rect.add_child(ambience)
	ambience.build(data, rect.texture, Vector2.ONE * cover)
	ambience.set_ambient(tint)
	BattleEcho2D.attach(ambience, rect, cover, data.get("chutes", []))
	return ambience


## Construit les eaux et les flammes ; [param to_map] ramène les px de la peinture à ceux de la carte.
func build(data: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	for water: Dictionary in data.get("eaux", []):
		_add_water(water, painting, to_map)
	for fall: Dictionary in data.get("cascades", []):
		_add_fall(fall, painting, to_map)
	# L'air d'abord : ses zones repeignent le décor, posées après les lueurs elles les découpaient.
	AmbienceAir2D.build(self, data, painting, to_map, Graphics.tier == "bas")
	for flame: Dictionary in data.get("flammes", []):
		if flame.has("feu"):
			_add_fire(flame, painting, to_map)
		_add_flame(flame, to_map)


func _add_water(water: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	for p: Array in water.polygone:
		var at := Vector2(float(p[0]), float(p[1]))
		uvs.append(at)
		points.append(at * to_map)
	var poly := Polygon2D.new()
	poly.name = "Eau_%s" % water.get("id", "")
	poly.polygon = points
	poly.uv = uvs
	poly.texture = painting
	var mat := ShaderMaterial.new()
	mat.shader = WATER_SHADER
	mat.set_shader_parameter("amplitude", float(water.get("amplitude", 0.0016)))
	mat.set_shader_parameter("speed", float(water.get("vitesse", 1.0)))
	mat.set_shader_parameter("sparkle", float(water.get("eclats", 0.5)))
	poly.material = mat
	add_child(poly)


## Cascade et son bassin : la colonne d'eau peinte descend, l'écume bouillonne, les ondes partent
## du pied. Tout dans un seul rectangle ([method AmbienceData2D.fall_rect]).
func _add_fall(fall: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var poly := _zone("Cascade_%s" % fall.get("id", ""), AmbienceData2D.fall_rect(fall), painting, to_map, FALL_SHADER)
	var mat := poly.material as ShaderMaterial
	var top: Array = fall.haut
	var bottom: Array = fall.bas
	var pool: Array = fall.bassin
	mat.set_shader_parameter("top", Vector3(top[0], top[1], top[2]))
	mat.set_shader_parameter("bottom", Vector3(bottom[0], bottom[1], bottom[2]))
	mat.set_shader_parameter("pool", Vector4(pool[0], pool[1], pool[2], pool[3]))


## Flamme peinte qui danse (« feu » : demi-largeur, hauteur) : seuls les pixels couleur de feu
## bougent, la vasque reste droite.
func _add_fire(flame: Dictionary, painting: Texture2D, to_map: Vector2) -> void:
	var at := Vector2(float(flame.position[0]), float(flame.position[1]))
	var fire := Vector2(float(flame.feu[0]), float(flame.feu[1]))
	var poly := _zone("Feu_%d" % _glows.size(), Rect2(at - Vector2(fire.x, fire.y), Vector2(fire.x * 2.0, fire.y * 1.3)),
		painting, to_map, FLAME_SHADER)
	(poly.material as ShaderMaterial).set_shader_parameter("base", at)
	(poly.material as ShaderMaterial).set_shader_parameter("extent", fire)


func _zone(node_name: String, rect: Rect2, painting: Texture2D, to_map: Vector2, shader: Shader) -> Polygon2D:
	var mat := ShaderMaterial.new()
	mat.shader = shader
	var frame := Rect2(Vector2.ZERO, painting.get_size())
	var poly := AmbienceAir2D.polygon(node_name, AmbienceData2D.corners(rect.intersection(frame)), painting, to_map, mat)
	add_child(poly)
	return poly


func _add_flame(flame: Dictionary, to_map: Vector2) -> void:
	var at := Vector2(float(flame.position[0]), float(flame.position[1])) * to_map
	var radius := float(flame.rayon) * (to_map.x + to_map.y) * 0.5
	var color := Color(str(flame.get("couleur", "ffa347")))
	var glow := Sprite2D.new()
	glow.name = "Lueur_%d" % _glows.size()
	glow.texture = glow_texture()
	glow.position = at
	glow.scale = Vector2.ONE * radius * 2.0 / float(glow.texture.get_width())
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	glow.material = mat
	add_child(glow)
	_glows.append({"node": glow, "base": glow.scale, "color": color,
		"power": float(flame.get("intensite", 0.5)), "phase": randf() * TAU,
		"reach": maxf(radius * LIGHT_REACH, LIGHT_MIN)})
	if bool(flame.get("braises", false)):
		add_child(_embers(at, radius, color))


func _embers(at: Vector2, radius: float, color: Color) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Braises_%d" % _glows.size()
	p.position = at
	p.amount = EMBERS
	p.lifetime = 1.6
	p.direction = Vector2(0, -1)
	p.spread = 25.0
	p.gravity = Vector2(0, -18)
	p.initial_velocity_min = 14.0
	p.initial_velocity_max = 38.0
	p.scale_amount_min = 1.2
	p.scale_amount_max = 2.6
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius * 0.12
	p.color = Color(color.r, color.g * 0.85, color.b * 0.6, 0.9)
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 1))
	fade.set_color(1, Color(1, 1, 1, 0))
	p.color_ramp = fade
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	p.material = mat
	return p


## Teinte du moment sur le lieu : les flammes gardent leur couleur, pas ce qui les entoure.
func set_ambient(tint: Color) -> void:
	for fire in find_children("Feu_*", "Polygon2D", false, false):
		((fire as Polygon2D).material as ShaderMaterial).set_shader_parameter("ambient", Vector3(tint.r, tint.g, tint.b))


## Lumière reçue des flammes à [param at] (px de la carte) : {"color": teinte ajoutée, "power": 0 à 1,
## "from": flamme la plus forte}. Elle vacille avec la lueur peinte.
func light_at(at: Vector2) -> Dictionary:
	var out := {"color": Color(0, 0, 0), "power": 0.0, "from": at}
	var best := 0.0
	for g in _glows:
		var reach := float(g.reach)
		var gap := ((g.node as Sprite2D).position - at) * Vector2(1.0, 1.4)
		var near := 1.0 - minf(1.0, gap.length() / reach)
		if near <= 0.0:
			continue
		var power := near * near * AmbienceData2D.flicker(_time, float(g.phase))
		out.color += (g.color as Color) * power
		out.power = minf(1.0, float(out.power) + power)
		if power > best:
			best = power
			out.from = (g.node as Sprite2D).position
	return out


func _process(delta: float) -> void:
	_time += delta
	for g in _glows:
		var f := AmbienceData2D.flicker(_time, float(g.phase)) * (1.0 + gust * 0.35 * sin(_time * 27.0 + float(g.phase)))
		var node := g.node as Sprite2D
		node.scale = (g.base as Vector2) * (0.9 + 0.2 * f)
		var c: Color = g.color
		node.modulate = Color(c.r, c.g, c.b, float(g.power) * f)


static func glow_texture() -> Texture2D:
	if _glow_texture == null:
		var gradient := Gradient.new()
		gradient.set_color(0, Color(1, 1, 1, 1))
		gradient.set_color(1, Color(1, 1, 1, 0))
		gradient.add_point(0.35, Color(1, 1, 1, 0.45))
		var tex := GradientTexture2D.new()
		tex.gradient = gradient
		tex.fill = GradientTexture2D.FILL_RADIAL
		tex.fill_from = Vector2(0.5, 0.5)
		tex.fill_to = Vector2(1.0, 0.5)
		tex.width = 128
		tex.height = 128
		_glow_texture = tex
	return _glow_texture
