class_name DialogueGesture
extends RefCounted
## Rend le corps à l'écoute, sans interrompre une marche ou un tableau d'interprétation.


static func rest(body: Dictionary) -> void:
	var frame: Variant = body.get("frame")
	var model: Variant = body.get("model")
	if not is_instance_valid(frame) or not is_instance_valid(model): return
	if model.has_meta("garde_pose") or model.has_meta("marche_scene3d"): return
	model.play("idle")


## Une prise possède déjà posture et regard ; le dialogue conserve seulement la voix et le visage.
static func owns_pose(body: Dictionary) -> bool:
	var frame: Node3D = body.get("frame")
	return is_instance_valid(frame) and frame.has_meta("garde_pose")
