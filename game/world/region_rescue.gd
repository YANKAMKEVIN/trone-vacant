class_name RegionRescue
extends Node
## Tomber dans un creux sans chemin de retour ne bloque pas la partie : après un instant, l'image se voile et le héros se retrouve sur
## le dernier chemin foulé. Les creux sont calculés d'avance ([RegionMap].trapped, `tools/region/pieges.py`).

## Temps passé au fond avant le retour (on voit où l'on est tombé), et durée du voile (s) [D].
const WAIT: float = 1.4
const VEIL: float = 0.35

var place: Place
var last_path: Vector3
var rescues: int = 0
var _down: float = 0.0
var _shade: ColorRect


static func attach(target: Place) -> RegionRescue:
	if target.layout.region == null or not target.layout.region.has_traps():
		return null
	var node := RegionRescue.new()
	node.name = "Remontee"
	node.place = target
	node.last_path = target.player.position
	target.add_child(node)
	return node


func _physics_process(delta: float) -> void:
	var player := place.player
	if player == null or not player.is_physics_processing() or not player.is_on_floor():
		return
	var at := Vector2(player.global_position.x, player.global_position.z)
	if place.layout.region.matter_at(at) == RegionMap.Matter.CHEMIN \
			and absf(player.global_position.y - place.layout.ground_y(at.x, at.y)) < 0.6:
		last_path = player.global_position
	# Sur un pont au-dessus du creux, on est loin du fond.
	var fallen := place.layout.region.trapped(at) and player.global_position.y - place.layout.ground_y(at.x, at.y) < 1.0
	_down = _down + delta if fallen else 0.0
	if _down >= WAIT and not (place.story != null and place.story.is_playing()):
		_down = 0.0
		_bring_back()


func _bring_back() -> void:
	rescues += 1
	if _shade == null:
		var layer := CanvasLayer.new()
		layer.layer = 40
		add_child(layer)
		_shade = ColorRect.new()
		_shade.color = Color("0a1424")
		_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(_shade)
	_shade.modulate.a = 0.0
	place.player.set_physics_process(false)
	var tween := create_tween()
	tween.tween_property(_shade, "modulate:a", 1.0, VEIL)
	tween.tween_callback(_land)
	tween.tween_property(_shade, "modulate:a", 0.0, VEIL * 1.6)


func _land() -> void:
	var player := place.player
	player.global_position = last_path + Vector3.UP * 0.05
	player.velocity = Vector3.ZERO
	player.set_physics_process(true)
	place.camera_rig.snap()
	if place.followers != null:
		place.followers.snap()
