extends Node3D
## Le dallage cérémoniel remplace le sol modelé trop épais pendant l’épilogue seulement.
## Aucun déplacement du terrain, des personnages ou des collisions du lieu.
@export var original_floor: NodePath
var _floor: Node3D
var _was_visible := true

func _ready() -> void:
 var mosaic := get_node_or_null("Mosaique") as MeshInstance3D
 if mosaic != null:mosaic.material_override = KitWind.material()
 var place: Node = get_parent()
 while place != null and not place is Place:place = place.get_parent()
 if place == null:return
 _floor = place.get_node_or_null(original_floor) as Node3D
 if _floor == null:return
 _was_visible = _floor.visible
 _floor.visible = false

func _exit_tree() -> void:
 if is_instance_valid(_floor):_floor.visible = _was_visible
