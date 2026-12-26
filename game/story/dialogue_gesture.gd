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


## Joue le geste de parole [param gesture] de [param who]. Un seul clip sert tout le monde : chacun le
## prend à sa propre phase et à son propre tempo, pour que deux voisins ne fassent pas le même geste
## au même instant.
static func speak(model: CharacterModel, gesture: String, who: String) -> void:
	var clip := model.play(gesture)
	if clip.is_empty() or model.player == null:
		return
	var seed_ := float(absi(hash(who)) % 1000) / 1000.0
	model.player.play(clip, CharacterModel.BLEND, lerpf(0.82, 1.12, seed_))
	model.player.seek(fmod(seed_ * 7.0, 1.0) * model.player.get_animation(clip).length, false)
