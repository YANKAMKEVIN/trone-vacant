class_name ScenePerformance
extends Node
## Jeu des acteurs dans le vrai lieu, avant une réplique : trajectoires, poses et silence.
## Aucun double de personnage. Passer et mouvements réduits rejoignent le même tableau final.
## Les poses finales restent jusqu'à la fin de la scène (Massamba ne se redresse pas pour parler).

signal finished

const PATH := "res://data/regions/savanes_interpretation.json"
var place: Place
var spec: Dictionary
var id: String
var camera: Camera3D
var time: float = 0.0
var beat: int = -1
var beat_time: float = 0.0
var playing: bool = false
var actors: Dictionary = {}


static func play(d: StoryDirector, key: String) -> void:
	if not d.host.casts_3d() or not RegionStory.active(d.host.state.flags):
		return
	var data: Dictionary = DataFile.load_dict(PATH).get("scenes", {}).get(key, {})
	if data.is_empty():
		return
	var take := ScenePerformance.new()
	take.name = "Interpretation"
	take.place = d.place
	take.spec = data
	take.id = key
	d.place.add_child(take)
	await take.run()


func run() -> void:
	place.story.cast.refresh()
	for who: String in spec.get("acteurs", {}):
		var body := StagingCast.find(place, place.story.cast, who)
		var model: CharacterModel = body.get("model")
		if model == null or body.get("body") == null:
			continue
		var pose := PerformancePose.attach(model)
		if pose == null:
			continue
		actors[who] = {"body": body.body, "model": model, "pose": pose,
			"life": model.life.external if model.life != null else -1.0}
		model.set_meta("garde_pose", true)
		model.play("idle")
		if model.life != null:
			model.life.external = 0.0
	place.story.scene_finished.connect(_scene_done, CONNECT_ONE_SHOT)
	if not place.shots_enabled or Settings.values.switch("mouvements_reduits"):
		settle()
		return
	camera = Camera3D.new()
	camera.name = "CameraJeu"
	camera.far = place.camera_rig.camera.far
	camera.near = 0.05
	add_child(camera)
	# Rebond doux des feux sur les corps seulement : pas de nouvelle ombre ni de décor surexposé.
	var fill := OmniLight3D.new()
	fill.light_color = Color("ffd9b2")
	fill.light_energy = 0.65
	fill.light_specular = 0.0
	fill.omni_range = 6.0
	fill.light_cull_mask = CharacterModel.CHARACTER_LAYER
	fill.position = Vector3(0, 0.4, -0.5)
	camera.add_child(fill)
	playing = true
	_apply(0.0)
	camera.make_current()
	await finished


func _process(delta: float) -> void:
	if not playing:
		return
	time = minf(time + delta, float(spec.duree))
	_apply(time)
	if time >= float(spec.duree):
		settle()


func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	var tap := event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed
	tap = tap or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed)
	if tap or event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		settle()


func settle() -> void:
	_apply(float(spec.duree))
	var was_playing := playing
	playing = false
	beat = -1
	if camera != null:
		camera.queue_free()
		camera = null
	place.camera_rig.camera.make_current()
	if was_playing:
		finished.emit()


func _apply(at: float) -> void:
	for who: String in actors:
		var frames: Array = spec.acteurs[who]
		var sample := _sample(frames, at)
		var actor: Dictionary = actors[who]
		var body := actor.body as Node3D
		var p: Array = sample.position
		body.position = Vector3(p[0], place.layout.ground_y(p[0], p[1]), p[1])
		body.rotation.y = deg_to_rad(float(sample.yaw))
		(actor.pose as PerformancePose).angles = sample.pose
		(actor.pose as PerformancePose).breath = float(sample.get("souffle", 0.0))
		var walking := bool(sample.get("marche", false)) and at < float(spec.duree)
		(actor.model as CharacterModel).play("walk" if walking else "idle")
	if camera == null:
		return
	var elapsed := 0.0
	for i in (spec.plans as Array).size():
		var shot: Dictionary = spec.plans[i]
		if at <= elapsed + float(shot.duree) or i == (spec.plans as Array).size() - 1:
			beat = i
			beat_time = at - elapsed
			var k := smoothstep(0.0, float(shot.duree), beat_time)
			camera.position = _world(shot.de).lerp(_world(shot.get("a", shot.de)), k)
			var aim := _world(shot.regard).lerp(_world(shot.get("regard_fin", shot.regard)), k)
			camera.look_at(aim)
			camera.fov = float(shot.get("champ", 40.0))
			break
		elapsed += float(shot.duree)


func _sample(frames: Array, at: float) -> Dictionary:
	var from: Dictionary = frames[0]
	var to: Dictionary = frames.back()
	for i in range(1, frames.size()):
		if at <= float(frames[i].temps):
			from = frames[i - 1]
			to = frames[i]
			break
	var k := smoothstep(float(from.temps), maxf(float(to.temps), float(from.temps) + 0.001), at)
	var a: Dictionary = spec.get("poses", {}).get(str(from.get("pose", "")), {})
	var b: Dictionary = spec.get("poses", {}).get(str(to.get("pose", "")), {})
	var poses := {}
	var bones := a.keys()
	for bone in b:
		if not bone in bones: bones.append(bone)
	for bone: String in bones:
		var aa: Array = a.get(bone, [0, 0, 0])
		var bb: Array = b.get(bone, [0, 0, 0])
		poses[bone] = [lerpf(aa[0], bb[0], k), lerpf(aa[1], bb[1], k), lerpf(aa[2], bb[2], k)]
	var p := Vector2(from.position[0], from.position[1]).lerp(Vector2(to.position[0], to.position[1]), k)
	return {"position": [p.x, p.y], "yaw": rad_to_deg(lerp_angle(deg_to_rad(from.yaw), deg_to_rad(to.yaw), k)),
		"pose": poses, "souffle": lerpf(float(from.get("souffle", 0)), float(to.get("souffle", 0)), k),
		"marche": from.position != to.position and k > 0.0 and k < 1.0}


func _world(p: Array) -> Vector3:
	return Vector3(p[0], place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])


func _scene_done(_key: String) -> void:
	queue_free()


func _exit_tree() -> void:
	for actor: Dictionary in actors.values():
		if is_instance_valid(actor.pose): actor.pose.queue_free()
		if is_instance_valid(actor.model):
			actor.model.remove_meta("garde_pose")
			if actor.model.life != null: actor.model.life.external = actor.life
