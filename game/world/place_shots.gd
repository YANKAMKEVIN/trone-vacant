class_name PlaceShots
extends Node
## Plans de caméra du voyage (voie C, lot C3, [ShotPlan]) : la découverte à la première venue dans
## un lieu, et le regard vers le lieu suivant avant le fondu d'un voyage. Pendant un plan, Kamé
## attend et l'interface se cache ; un toucher passe le plan. Mouvements réduits, bot, tests et
## captures : aucun plan ([member Place.shots_enabled] est faux hors du jeu lancé par une personne).

signal finished

var place: Place
var camera: Camera3D
var _from_eye: Vector3
var _from_aim: Vector3
var _to_eye: Vector3
var _to_aim: Vector3
var _duration: float = 1.0
var _time: float = 0.0
var _hidden: Array[CanvasLayer] = []
## Vrai pendant un plan.
var playing: bool = false


static func attach(owner_place: Place) -> PlaceShots:
	var shots := PlaceShots.new()
	shots.name = "PlansVoyage"
	shots.place = owner_place
	owner_place.add_child(shots)
	return shots


func can_play() -> bool:
	return place.shots_enabled and not Settings.values.switch("mouvements_reduits")


## Découverte du lieu à la première venue : du point haut vers la caméra derrière Kamé.
func play_arrival() -> void:
	var shot := ShotPlan.arrival(place.layout.data, place.state.flags)
	if shot.is_empty() or not can_play():
		return
	place.state.flags[ShotPlan.seen_flag(place.layout.id)] = true
	# Le bras à ressort et sa recherche d'angle se règlent en physique. Au
	# chargement, sa caméra est encore au pivot : ne pas y terminer le plan.
	playing = true
	place.player.process_mode = Node.PROCESS_MODE_DISABLED
	for frame in 3:
		await get_tree().physics_frame
	await get_tree().process_frame
	var rest := _follow_pose()
	await _play(_world(shot.depuis), _world(shot.vise), rest.oeil, rest.vise, float(shot.duree))


## Regard vers [param destination] avant le fondu du voyage.
func play_threshold(destination: String) -> void:
	var shot := ShotPlan.threshold(place.layout.data, destination)
	if shot.is_empty() or not can_play():
		return
	var start := _follow_pose()
	await _play(start.oeil, start.vise, _world(shot.depuis), _world(shot.vise), float(shot.duree))


func _play(from_eye: Vector3, from_aim: Vector3, to_eye: Vector3, to_aim: Vector3, duration: float) -> void:
	_from_eye = from_eye
	_from_aim = from_aim
	_to_eye = to_eye
	_to_aim = to_aim
	_duration = duration
	_time = 0.0
	camera = Camera3D.new()
	camera.name = "CameraVoyage"
	camera.fov = place.camera_rig.camera.fov
	camera.far = place.camera_rig.camera.far
	place.add_child(camera)
	_apply(0.0)
	camera.make_current()
	_hidden.clear()
	for layer in place.find_children("*", "CanvasLayer", true, false):
		if (layer as CanvasLayer).visible:
			(layer as CanvasLayer).visible = false
			_hidden.append(layer)
	place.player.process_mode = Node.PROCESS_MODE_DISABLED
	playing = true
	await finished


func _process(delta: float) -> void:
	if not playing or camera == null:
		return
	_time += delta
	_apply(_time / _duration)
	if _time >= _duration:
		_end()


func _unhandled_input(event: InputEvent) -> void:
	if not playing or camera == null:
		return
	var tap := (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) \
		or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) \
		or event.is_action_pressed("interact")
	if tap:
		get_viewport().set_input_as_handled()
		_end()


func _apply(t: float) -> void:
	var at := ShotPlan.pose(_from_eye, _from_aim, _to_eye, _to_aim, t)
	camera.global_position = at.oeil
	if not (at.oeil as Vector3).is_equal_approx(at.vise):
		camera.look_at(at.vise)


func _end() -> void:
	playing = false
	for layer in _hidden:
		if is_instance_valid(layer):
			layer.visible = true
	_hidden.clear()
	place.player.process_mode = Node.PROCESS_MODE_INHERIT
	place.camera_rig.camera.make_current()
	camera.queue_free()
	camera = null
	finished.emit()


## Pose de la caméra qui suit Kamé : œil et point visé.
func _follow_pose() -> Dictionary:
	var follow := place.camera_rig.camera
	var eye := follow.global_position
	return {"oeil": eye, "vise": eye - follow.global_transform.basis.z * 6.0}


## Point du lieu (données) dans le monde.
func _world(local: Vector3) -> Vector3:
	return place.to_global(local)
