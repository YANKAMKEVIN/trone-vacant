class_name FaunaFlier
extends Node3D
## Un oiseau ou une chauve-souris du bestiaire en vol au-dessus du lieu ([FaunaPaths]) : il
## plane en cercle, traverse le lieu ou volette, penché dans ses virages. Jamais d'ombre ni de
## collision.

var body: CharacterModel
var path: String = "cercle"
var centre: Vector3
var radius: float = 12.0
var height: float = 18.0
var speed: float = 6.0
var phase: float = 0.0
var time: float = 0.0
var _heading: float = 0.0


## Oiseau [param def] autour de [param at] (sol du lieu) ; [param seed] fixe son trajet.
static func create(def: Dictionary, at: Vector3, seed: int) -> FaunaFlier:
	var model_id := String(def.get("modele", ""))
	var model := CharacterModel.create(model_id)
	if model == null:
		return null
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var flier := FaunaFlier.new()
	flier.name = "Vol_" + model_id
	flier.body = model
	flier.path = String(def.get("trajet", "cercle"))
	flier.centre = at
	var heights: Array = def.get("hauteur", [15.0, 20.0])
	var radii: Array = def.get("rayon", [10.0, 15.0])
	flier.height = rng.randf_range(float(heights[0]), float(heights[heights.size() - 1]))
	flier.radius = rng.randf_range(float(radii[0]), float(radii[radii.size() - 1]))
	flier.speed = float(def.get("vitesse", 6.0))
	flier.phase = rng.randf() * TAU
	if rng.randf() < 0.5:
		flier.speed = -flier.speed
	var ratio := float(def.get("taille", model.height())) / maxf(model.height(), 0.01)
	model.scale = Vector3.ONE * ratio
	for mesh: GeometryInstance3D in model.find_children("*", "GeometryInstance3D", true, false):
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	flier.add_child(model)
	model.play("walk")
	flier.advance(0.0)
	return flier


## Avance de [param delta] secondes sur le trajet.
func advance(delta: float) -> void:
	var before := position
	time += delta
	position = FaunaPaths.flier(path, time, centre, radius, height, speed, phase)
	if delta <= 0.0:
		var ahead := FaunaPaths.flier(path, time + 0.1, centre, radius, height, speed, phase)
		_heading = FaunaPaths.heading(position, ahead)
		rotation.y = _heading + PI
		return
	var now := FaunaPaths.heading(before, position)
	var roll := FaunaPaths.bank(_heading, now, delta)
	_heading = now
	rotation = Vector3(0.0, _heading + PI, lerpf(rotation.z, roll, minf(1.0, delta * 3.0)))
