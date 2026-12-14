class_name FaunaBeast
extends Node3D
## Une bête de la faune ambiante au sol ou dans l'eau : le corps du bestiaire ([CharacterModel])
## mené par [FaunaMind] (pâture, fuite, plongée). Aucune collision : elle ne gêne jamais Kamé.

## Au-delà de cette distance de Kamé, la bête n'est plus animée (elle reste posée) [D].
const SLEEP_RANGE: float = 55.0
## Part du corps sous l'eau pour une bête d'eau en surface ; plongée complète au-delà [D].
const FLOAT_SINK: float = 0.55
const DIVE_SINK: float = 1.5

var mind: FaunaMind
var body: CharacterModel
var layout: RoomLayout
## Surface de l'eau pour une bête d'eau (NAN au sol).
var water_y: float = NAN
var sink: float = 0.0
var _usage: String = ""


## Bête [param def] posée en [param at] (x, sol ou surface, z) ; null sans modèle.
static func create(def: Dictionary, at: Vector3, seed: int, target_layout: RoomLayout,
		shadows: bool) -> FaunaBeast:
	var model_id := String(def.get("modele", ""))
	var model := CharacterModel.create(model_id)
	if model == null:
		return null
	var beast := FaunaBeast.new()
	beast.name = "Bete_" + model_id
	beast.layout = target_layout
	beast.body = model
	beast.mind = FaunaMind.create(Vector2(at.x, at.z), def, seed)
	if beast.mind.aquatic:
		beast.water_y = at.y
		beast.sink = float(def.get("plonge", 0.6))
	var ratio := float(def.get("taille", model.height())) / maxf(model.height(), 0.01)
	model.scale = Vector3.ONE * ratio
	for mesh: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows \
			else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beast.add_child(model)
	beast._place()
	return beast


## Fait avancer la bête de [param delta] secondes, Kamé étant en [param player].
func advance(delta: float, player: Vector3) -> void:
	var flat := Vector2(player.x, player.z)
	if flat.distance_to(mind.position) > SLEEP_RANGE:
		return
	mind.step(delta, flat)
	_place()
	var wanted := mind.usage()
	if wanted != _usage:
		_usage = wanted
		body.play(wanted)


func _place() -> void:
	var at := mind.position
	var y: float
	if is_nan(water_y):
		y = FaunaSpots.visible_ground(layout, at)
	else:
		y = water_y - sink * lerpf(FLOAT_SINK, DIVE_SINK, mind.depth)
	position = Vector3(at.x, y, at.y)
	# Le modèle regarde vers −z : cap + demi-tour.
	rotation.y = mind.heading + PI
	visible = mind.depth < 0.98
