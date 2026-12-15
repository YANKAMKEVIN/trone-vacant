class_name PlaceLight2D
extends RefCounted
## La lumière d'un lieu peint selon le moment du récit (`data/deux_d/lumiere.json`) : une même
## peinture sert le matin, le jour, le soir et la nuit. Teinte de tout le lieu ([CanvasModulate]
## « Eclairage »), air du moment et ombres de nuages (« Air »). Le récit l'emporte : `eclairages`
## et `moments` de la carte sont des teintes choisies à la main.

const DATA: String = "res://data/deux_d/lumiere.json"
const SHADER: Shader = preload("res://game/deux_d/place_light_2d.gdshader")
const MOONLIGHT: Shader = preload("res://game/deux_d/moonlight_2d.gdshader")
## Une peinture de nuit ne s'éclaircit pas au-delà : ses noirs deviendraient gris [D].
const GAIN_MAX: float = 1.7
const NOISE_PX: int = 128
## Au-dessus du sol et des corps, sous la météo ([constant Weather2D.Z]).
const Z: int = 40
const LIFT: String = "res://data/deux_d/eclat.json"
## Un corps ne passe jamais sous cette part de sa couleur, même de nuit : il reste lisible [D].
const BODY_FLOOR: float = 0.84

static var _data: Dictionary = {}
static var _clouds: ImageTexture
static var _lift: Dictionary = {}


static func data() -> Dictionary:
	if _data.is_empty():
		_data = DataFile.load_dict(DATA)
	return _data


## Éclaire [param place] ; à appeler quand ses couches et son ambiance sont posées.
static func apply(place: Place2D) -> void:
	var moment := str(PlaceSound2D.conditions(place.layout.id, place.state).get("moment", ""))
	var shade := tint(place.layout.data, place.layout.id, str(place.state.flags.get("eclairage", "")),
		place.state.moment, moment)
	var gain := lift(place.layout.id)
	shade = Color(shade.r * gain, shade.g * gain, shade.b * gain, 1.0)
	if shade != Color.WHITE:
		var lit := CanvasModulate.new()
		lit.name = "Eclairage"
		lit.color = shade
		place.add_child(lit)
		var ambience := place.get_node_or_null("Ambiance") as Ambience2D
		if ambience != null:
			ambience.set_ambient(shade)
	_daylight(place, moment)
	var air := _air(place.layout.id, moment, place.layout.size)
	if air != null:
		place.add_child(air)


## Gain de lumière d'un lieu dont la peinture est sombre (`data/deux_d/eclat.json`) ; 1 sinon.
static func lift(id: String) -> float:
	if _lift.is_empty():
		_lift = DataFile.load_dict(LIFT)
	return float((_lift.get("lieux", {}) as Dictionary).get(id, 1.0))


## Teinte du lieu : celle du récit, celle de la carte, sinon le rapport entre la lumière du moment
## et celle que la peinture montre déjà.
static func tint(map: Dictionary, id: String, lighting: String, saved: String, moment: String) -> Color:
	var chosen: Variant = (map.get("eclairages", {}) as Dictionary).get(lighting, null)
	if chosen == null:
		chosen = (map.get("moments", {}) as Dictionary).get(saved, null)
	if chosen is String:
		return Color(chosen as String)
	var spec: Dictionary = (data().get("lieux", {}) as Dictionary).get(id, {})
	var moments: Dictionary = data().get("moments", {})
	var own: Array = (spec.get("teintes", {}) as Dictionary).get(moment, [])
	if own.size() == 3:
		return Color(float(own[0]), float(own[1]), float(own[2]))
	var painted := str(spec.get("peint", ""))
	if painted == moment or not moments.has(painted) or not moments.has(moment):
		return Color.WHITE
	var want := Color(str(moments[moment].couleur))
	var have := Color(str(moments[painted].couleur))
	var ratio := Color(minf(GAIN_MAX, want.r / have.r), minf(GAIN_MAX, want.g / have.g), minf(GAIN_MAX, want.b / have.b))
	var out := Color.WHITE.lerp(ratio, float(spec.get("part", 1.0)))
	out.a = 1.0
	return out


## Les corps ne s'éclaircissent pas avec une peinture de nuit montrée de jour : ce que [param shade]
## dépasse de 1 leur est retiré ; et la nuit ne les assombrit pas sous [constant BODY_FLOOR].
static func body_balance(shade: Color) -> Color:
	return Color(_balance(shade.r), _balance(shade.g), _balance(shade.b))


static func _balance(c: float) -> float:
	return clampf(c, BODY_FLOOR, 1.0) / maxf(c, 0.001)


## Un intérieur peint sous la lune et montré de jour : la porte et la fenêtre s'éclairent.
static func _daylight(place: Place2D, moment: String) -> void:
	var spec: Dictionary = ((data().get("lieux", {}) as Dictionary).get(place.layout.id, {}) as Dictionary).get("lune", {})
	if not spec.has(moment) or place.layout.layers.is_empty():
		return
	var mat := ShaderMaterial.new()
	mat.shader = MOONLIGHT
	var day := Color(str(spec[moment]))
	mat.set_shader_parameter("daylight", Vector3(day.r, day.g, day.b))
	mat.set_shader_parameter("power", 1.0)
	var names := ["opening", "opening_b"]
	var boxes: Array = spec.get("ouvertures", [])
	for i in mini(names.size(), boxes.size()):
		var box: Array = boxes[i]
		mat.set_shader_parameter(names[i], Vector4(float(box[0]), float(box[1]), float(box[2]), float(box[3])))
	var painting := place.get_node_or_null("Couche_" + str(place.layout.layers[0].image).get_file().get_basename()) as Sprite2D
	if painting != null:
		painting.material = mat


static func _air(id: String, moment: String, size: Vector2) -> Sprite2D:
	var spec: Dictionary = (data().get("lieux", {}) as Dictionary).get(id, {})
	var light: Dictionary = (data().get("moments", {}) as Dictionary).get(moment, {})
	if spec.is_empty() or light.is_empty() or not bool(spec.get("ciel", true)):
		return null
	var mat := ShaderMaterial.new()
	mat.shader = SHADER
	var haze := Color(str(light.get("voile", "000000")))
	mat.set_shader_parameter("clouds", cloud_texture())
	mat.set_shader_parameter("haze", Vector3(haze.r, haze.g, haze.b))
	mat.set_shader_parameter("side", float(light.get("cote", -1)))
	# Le côté sombre est déjà peint au moment de la peinture.
	mat.set_shader_parameter("lean", 0.0 if moment == str(spec.get("peint", "")) else float(light.get("penche", 0.0)))
	mat.set_shader_parameter("cloud", 0.0 if Graphics.tier == "bas" else float(light.get("nuages", 0.0)))
	mat.set_shader_parameter("map_size", size)
	mat.set_shader_parameter("drift", 0.0 if Settings.values.switch("mouvements_reduits") else 1.0)
	var quad := Sprite2D.new()
	quad.name = "Air"
	quad.texture = cloud_texture()
	quad.centered = false
	quad.scale = size / float(NOISE_PX)
	quad.z_index = Z
	quad.material = mat
	return quad


## Nuage sans couture, partagé avec le rideau de combat.
static func cloud_texture() -> ImageTexture:
	if _clouds == null:
		var noise := FastNoiseLite.new()
		noise.seed = 7
		noise.frequency = 0.022
		noise.fractal_octaves = 3
		_clouds = ImageTexture.create_from_image(noise.get_seamless_image(NOISE_PX, NOISE_PX))
	return _clouds
