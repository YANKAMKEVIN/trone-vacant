class_name DialogueBusiness
extends RefCounted
## Ce qu'une réplique demande aux corps, en plus du regard et de la posture
## (docs/tech/mise_en_scene.md) : « au_sol » (un personnage reste à terre jusqu'à la fin de la
## scène, dernière image du clip de chute), « ecarter » (un compagnon s'éloigne du héros pour ne
## pas se coller à lui à l'image), « figurants » (des corps le temps d'une réplique).

var _down: Dictionary = {}
var _moved: Array[Dictionary] = []
var _extras: Array[Node3D] = []
var _heads: Array[SkeletonModifier3D] = []


## Le clip de chute renverse la tête : le crâne passe sous le sol et il ne reste pas de visage à
## filmer. La nuque et la tête reprennent leur pose de repos, dans l'axe du buste couché.
class HeadRest:
	extends SkeletonModifier3D
	const BONES: Array[String] = ["mixamorig_Neck", "mixamorig_Head"]

	func _process_modification() -> void:
		var skeleton := get_skeleton()
		for bone in BONES:
			var i := skeleton.find_bone(bone)
			if i >= 0:
				skeleton.set_bone_pose_rotation(i, skeleton.get_bone_rest(i).basis.get_rotation_quaternion())


## Applique la réplique [param step] ; les figurants de la précédente s'en vont.
func apply(place: Place, cast: StoryCast, step: Dictionary) -> void:
	_clear_extras()
	if step.has("au_sol"):
		_lay_down(StagingCast.find(place, cast, str(step.au_sol)), str(step.au_sol))
	var apart: Dictionary = step.get("ecarter", {})
	for id: String in apart:
		_move_aside(place, id, float(apart[id]))
	for extra: Dictionary in step.get("figurants", []):
		_add(place, extra)


## Vrai si [param id] est à terre : ni posture, ni geste ne le relèvent.
func is_down(id: String) -> bool:
	return _down.has(id)


## Fin de la scène : tout le monde se relève, les compagnons reprennent leur place.
func clear() -> void:
	_clear_extras()
	for id: String in _down:
		var model: Variant = _down[id]
		if is_instance_valid(model):
			(model as CharacterModel).play("idle")
	_down.clear()
	for head in _heads:
		if is_instance_valid(head):
			head.get_parent().remove_child(head)
			head.queue_free()
	_heads.clear()
	for follower in _moved:
		follower.erase("ecart")
	_moved.clear()


func _lay_down(body: Dictionary, id: String) -> void:
	var model: CharacterModel = body.get("model")
	if model == null or model.play_combat("chute") <= 0.0:
		return
	model.player.seek(model.player.current_animation_length, true)
	if model.feet != null:
		model.feet.influence = 0.0
	for skeleton: Skeleton3D in model.find_children("*", "Skeleton3D", true, false):
		var rest := HeadRest.new()
		rest.name = "TeteATerre"
		skeleton.add_child(rest)
		_heads.append(rest)
	_down[id] = model


func _move_aside(place: Place, id: String, metres: float) -> void:
	if place.followers == null:
		return
	var hero := place.player
	var across := Vector3(cos(hero.facing), 0.0, -sin(hero.facing))
	for follower: Dictionary in place.followers.followers:
		if follower.has("ecart") or not id in [str(follower.figure), StagingCast.story_id(follower)]:
			continue
		var body: Node3D = follower.body
		var side := 1.0 if (body.global_position - hero.global_position).dot(across) >= 0.0 else -1.0
		follower["ecart"] = across * side * metres
		body.global_position += follower.ecart as Vector3
		_moved.append(follower)


## Un figurant : {"corps", "position": [x, z], "orientation_deg", "depuis_heros"}.
func _add(place: Place, extra: Dictionary) -> void:
	var model := CharacterModel.create(str(extra.get("corps", "")))
	if model == null:
		return
	var spot: Array = extra.get("position", [0, 0])
	var at := Vector2(float(spot[0]), float(spot[1]))
	if bool(extra.get("depuis_heros", false)):
		at += Vector2(place.player.global_position.x, place.player.global_position.z)
	var body := Node3D.new()
	body.name = "Figurant"
	body.add_child(model)
	place.add_child(body)
	body.position = Vector3(at.x, place.layout.ground_y(at.x, at.y), at.y)
	body.rotation.y = deg_to_rad(float(extra.get("orientation_deg", 0.0)))
	_extras.append(body)


func _clear_extras() -> void:
	for body in _extras:
		if is_instance_valid(body):
			body.queue_free()
	_extras.clear()
