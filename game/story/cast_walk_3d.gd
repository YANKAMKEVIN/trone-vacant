class_name CastWalk3D
extends Node
## Les déplacements déjà écrits du récit, avec les vrais corps 3D et leurs clips de marche.
## Positions et destination se conservent lors d'une reprise au milieu de l'attente.

const RESUME_FLAG := "recit.marche3d"
var place: Place
var body: Node3D
var model: CharacterModel
var goal: Vector3
var speed: float = 2.2
var saved: Dictionary


static func run(target: Place, step: Dictionary) -> void:
	target.story.cast.refresh()
	var id := str(step.get("id", ""))
	var to: Array = step.get("vers", [])
	if id.is_empty() or to.size() < 2: return
	var root := target.story.cast.member(id)
	if root == null: return
	var scene_id := target.story.runner.scene.id if target.story.runner != null else ""
	var state: Dictionary = target.state.flags.get(RESUME_FLAG, {})
	if str(state.get("scene", "")) != scene_id:
		state = {"scene": scene_id, "acteurs": {}}
	var entry := {"position": [root.position.x, root.position.z], "vers": to.duplicate(),
		"orientation": root.rotation.y, "vitesse": maxf(0.1, float(step.get("vitesse", 2.2)))}
	state.acteurs[id] = entry
	target.state.flags[RESUME_FLAG] = state
	_start(target, id, entry)


static func restore(d: StoryDirector, scene_id: String) -> void:
	if not d.host.casts_3d(): return
	var state: Variant = d.host.state.flags.get(RESUME_FLAG, {})
	if not state is Dictionary or str(state.get("scene", "")) != scene_id: return
	for id: String in state.get("acteurs", {}):
		_start(d.place, id, state.acteurs[id])


static func forget(d: StoryDirector, scene_id: String) -> void:
	var state: Variant = d.host.state.flags.get(RESUME_FLAG, {})
	if state is Dictionary and str(state.get("scene", "")) == scene_id:
		if d.host.casts_3d():
			for id: String in state.get("acteurs", {}):
				var motion := d.place.get_node_or_null("Marche_" + id) as CastWalk3D
				if motion != null: motion._finish()
		d.host.state.flags.erase(RESUME_FLAG)


static func _start(target: Place, id: String, entry: Dictionary) -> void:
	var root := target.story.cast.member(id)
	if root == null: return
	var figure: CharacterModel
	for child in root.get_children():
		if child is CharacterModel: figure = child
	if figure == null: return
	var previous := target.get_node_or_null("Marche_" + id)
	if previous != null:
		target.remove_child(previous)
		previous.queue_free()
	var motion := CastWalk3D.new()
	motion.name = "Marche_" + id
	motion.place = target
	motion.body = root
	motion.model = figure
	motion.speed = float(entry.vitesse)
	motion.saved = entry
	var from: Array = entry.position
	var to: Array = entry.vers
	root.position = Vector3(from[0], target.layout.ground_y(from[0], from[1]), from[1])
	root.rotation.y = float(entry.get("orientation", root.rotation.y))
	motion.goal = Vector3(to[0], target.layout.ground_y(to[0], to[1]), to[1])
	target.add_child(motion)
	figure.set_meta("marche_scene3d", motion.get_instance_id())
	var posture := figure.skeleton.get_node_or_null("PostureDialogue") as DialoguePose
	if posture != null: posture.release()
	figure.play("walk")


func _process(delta: float) -> void:
	if not is_instance_valid(body) or not is_instance_valid(model):
		queue_free()
		return
	if not body.visible:
		_finish()
		return
	var direction := Vector2(goal.x - body.position.x, goal.z - body.position.z)
	if direction.length() < 0.01:
		_finish()
		return
	var yaw := atan2(-direction.x, -direction.y)
	body.rotation.y = lerp_angle(body.rotation.y, yaw, 1.0 - exp(-10.0 * delta))
	saved.orientation = body.rotation.y
	var turning := absf(angle_difference(body.rotation.y, yaw)) > 0.35
	model.player.speed_scale = 0.4 if turning else clampf(speed / (1.25 * model.height() / 1.74), 0.15, 2.4)
	if not turning:
		var next := Vector2(body.position.x, body.position.z).move_toward(Vector2(goal.x, goal.z), delta * speed)
		body.position = Vector3(next.x, place.layout.ground_y(next.x, next.y), next.y)
		saved.position = [next.x, next.y]


func _finish() -> void:
	model.player.speed_scale = 1.0
	model.play("idle")
	queue_free()


func _exit_tree() -> void:
	if is_instance_valid(model) and model.get_meta("marche_scene3d", 0) == get_instance_id():
		model.remove_meta("marche_scene3d")
