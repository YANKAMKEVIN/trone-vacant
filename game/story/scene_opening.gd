class_name SceneOpening
extends Node
## Ouverture filmée d'une scène du récit dans une région (`data/regions/savanes_mises_en_scene.json`) :
## quelques plans de caméra sans un mot, des figurants qui vivent leur vie, puis la première réplique.
## Un toucher passe au dialogue. Sans écran ou pour un robot ([member PlaceShots]), rien ne se joue.
##
## Un plan : `de` et `a` (œil), `regard` et `regard_fin` (points visés), en mètres [x, hauteur au-dessus du sol, z] ;
## `duree`, `champ` (degrés), `evenement` (« reveil » : la lumière revient, [RegionEnergy]).
## Un figurant : `corps` ([CharacterModel]) ou `piece` ([KitWind]), `de` et `a` [x, z], `attente`, `duree` (s),
## `orientation_deg`, `geste`. Il reste jusqu'à la fin de la scène.

const PATH: String = "res://data/regions/savanes_mises_en_scene.json"

signal finished

var place: Place
var spec: Dictionary = {}
var camera: Camera3D
var _shot: int = -1
var _time: float = 0.0
var _clock: float = 0.0
var _extras: Array[Dictionary] = []


## Mise en scène de [param scene_id] dans [param target], ou {} hors d'une partie jouée dans une région.
static func of(target: Place, scene_id: String) -> Dictionary:
	if RegionStory.of(target.layout.id).is_empty() and not RegionStory.active(target.state.flags):
		return {}
	var found: Dictionary = (DataFile.load_dict(PATH).scenes as Dictionary).get(scene_id, {})
	return found if StoryScene.holds(str(found.get("si", "")), target.state.flags) else {}


## Lance l'ouverture ; faux s'il n'y a rien à filmer (la scène commence aussitôt).
static func play(target: Place, scene_id: String, then: Callable) -> bool:
	var found := of(target, scene_id)
	if found.is_empty() or not target.shots_enabled or Settings.values.switch("mouvements_reduits"):
		return false
	var opening := SceneOpening.new()
	opening.name = "Ouverture"
	opening.place = target
	opening.spec = found
	opening.finished.connect(then, CONNECT_ONE_SHOT)
	target.add_child(opening)
	return true


func _ready() -> void:
	for extra: Dictionary in spec.get("figurants", []):
		if StoryScene.holds(str(extra.get("si", "")), place.state.flags):
			_add_extra(extra)
	place.story.scene_finished.connect(func(_id: String) -> void: queue_free(), CONNECT_ONE_SHOT)
	camera = Camera3D.new()
	camera.far = place.camera_rig.camera.far
	add_child(camera)
	_next()


func _process(delta: float) -> void:
	_clock += delta
	var field := place.get_node_or_null("Rencontres") as EncounterField
	if field != null and field.busy:  # au combat, les vrais adversaires prennent la place des figurants
		for extra in _extras:
			(extra.body as Node3D).queue_free()
		_extras.clear()
	for extra in _extras:
		_move(extra, delta)
	if _shot < 0:
		return
	_time += delta
	while _shot >= 0:
		var shot: Dictionary = spec.plans[_shot]
		_frame(shot, clampf(_time / float(shot.duree), 0.0, 1.0))
		if _time < float(shot.duree):
			break
		var remainder := _time - float(shot.duree)
		_next()
		_time = remainder


func _unhandled_input(event: InputEvent) -> void:
	if _shot < 0:
		return
	var tap := (event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed) \
		or (event is InputEventMouseButton and (event as InputEventMouseButton).pressed) or event.is_action_pressed("interact")
	if tap:
		get_viewport().set_input_as_handled()
		# Passer le film doit laisser les figurants au même endroit que sa lecture complète.
		var duration := 0.0
		for shot: Dictionary in spec.plans:
			duration += float(shot.duree)
		_clock = maxf(_clock, duration)
		for extra in _extras:
			_move(extra, 0.0)
		_shot = (spec.plans as Array).size() - 1
		_next()


func _next() -> void:
	_shot += 1
	_time = 0.0
	if _shot >= (spec.plans as Array).size():
		_shot = -1
		_wake()  # touché avant le plan du réveil : la lumière revient quand même
		# Le dernier plan tient jusqu'à ce que le dialogue coupe sur son premier cadre, une image plus
		# tard : rendre aussitôt la main à la caméra de marche montrait une image d'un autre endroit.
		var staging := place.story.staging
		if staging != null:
			staging.suspend_camera()
		finished.emit()
		_hand_over()
		return
	var shot: Dictionary = spec.plans[_shot]
	if str(shot.get("evenement", "")) == "reveil":
		_wake()
	_frame(shot, 0.0)
	camera.make_current()


## Rend la caméra de marche si aucun cadre de dialogue n'a pris le relais (scène sans réplique filmée).
func _hand_over() -> void:
	for i in 3:
		await get_tree().process_frame
		if not is_inside_tree() or not camera.current:
			return
	place.camera_rig.camera.make_current()


func _wake() -> void:
	var energy := place.get_node_or_null("Energie") as RegionEnergy
	if energy != null:
		energy.awaken()


## Mouvement doux : la caméra part et arrive sans à-coup.
func _frame(shot: Dictionary, t: float) -> void:
	var ease_ := smoothstep(0.0, 1.0, t)
	camera.fov = float(shot.get("champ", 46.0))
	camera.global_position = _world(shot.de).lerp(_world(shot.get("a", shot.de)), ease_)
	var aim := _world(shot.regard).lerp(_world(shot.get("regard_fin", shot.regard)), ease_)
	if not camera.global_position.is_equal_approx(aim):
		camera.look_at(aim)


func _world(p: Array) -> Vector3:
	return Vector3(p[0], place.layout.ground_y(p[0], p[2]) + float(p[1]), p[2])


func _add_extra(extra: Dictionary) -> void:
	var body := Node3D.new()
	add_child(body)
	var model: CharacterModel = null
	var pose: WorkPose = null
	if extra.has("corps"):
		model = CharacterModel.create(str(extra.corps))
		body.add_child(model)
		if extra.has("geste"):
			pose = WorkPose.attach(model.skeleton, str(extra.geste))
	else:
		var piece := (load(KitWind.model_path(str(extra.piece))) as PackedScene).instantiate() as Node3D
		for mesh: MeshInstance3D in piece.find_children("*", "MeshInstance3D", true, false):
			mesh.material_override = KitWind.material()
			if str(extra.piece) == "charrette":
				mesh.set_instance_shader_parameter("teinte_mate", Color("e4cda6"))
		body.add_child(piece)
	body.rotation.y = deg_to_rad(float(extra.get("orientation_deg", 0.0)))
	var entry := {"body": body, "model": model, "pose": pose, "spec": extra}
	_extras.append(entry)
	_move(entry, 0.0)


func _move(entry: Dictionary, _delta: float) -> void:
	var extra: Dictionary = entry.spec
	var from := Vector2(extra.de[0], extra.de[1])
	var to := Vector2(extra.a[0], extra.a[1]) if extra.has("a") else from
	var t := clampf((_clock - float(extra.get("attente", 0.0))) / float(extra.get("duree", 1.0)), 0.0, 1.0)
	var at := from.lerp(to, t)
	var body: Node3D = entry.body
	body.position = Vector3(at.x, place.layout.ground_y(at.x, at.y), at.y)
	var walking := t > 0.0 and t < 1.0 and to != from
	if from != to:
		body.rotation.y = PlayerMotor.facing_yaw(to - from) + (PI if entry.model == null else 0.0)
	if entry.get("pose") != null:
		(entry.pose as WorkPose).gesture = "" if walking else str(extra.get("geste", ""))
	if entry.model != null:
		(entry.model as CharacterModel).play("walk" if walking else "idle")
