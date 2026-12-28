class_name FollowCamera
extends Node3D
## Caméra à la troisième personne qui suit le joueur ; le pouce droit la fait tourner
## ([method rotate_by]) et l'incline entre deux limites ([method tilt_by]), appelés par
## [TouchStick] côté droit. Un bras à ressort
## ([SpringArm3D]) la rapproche quand un mur ou une colonne passe derrière le joueur : elle ne
## sort jamais de la salle. Réglages : `data/player/camera.json`.

const PATH: String = "res://data/player/camera.json"
## À l'arrivée : recul voulu derrière le héros (m), sinon la caméra cherche un angle plus dégagé [D].
const ROOM_BEHIND: float = 3.0
const TURNS: Array[float] = [0.0, 0.6, -0.6, 1.2, -1.2, 1.8, -1.8, PI]

var settings: Dictionary = DataFile.load_dict(PATH)

var target: Node3D
var yaw: float = 0.0
## Inclinaison du bras (négative : la caméra regarde vers le bas).
var pitch: float = deg_to_rad(float(settings.get("pitch_deg", -28.0)))
var arm: SpringArm3D
var camera: Camera3D
## Lieu en plein air (remplissage plus reculé) et région continue (cadrage qui montre l'horizon).
var open_air: bool = false
var wide: bool = false
## Vrai pendant une scène de récit : plan sur l'épaule ([method set_dialogue]).
var in_dialogue: bool = false
var _height: float = float(settings.get("target_height", 1.0))
## Taille du héros suivi rapportée à celle de l'enfant pour laquelle camera.json est réglé :
## les hauteurs visées suivent le héros devenu adulte ([method height_scale_for]).
var height_scale: float = 1.0
var _tween: Tween
## Vrai pendant un franchissement ou son plan d'arrivée ([method begin_passage]).
var in_passage: bool = false
var _settle: int = 0  ## images physiques avant de vérifier le recul d'une arrivée
var _arrived: Vector3 = Vector3.ZERO
## Recul que les ramures laissent à la caméra ([method _process]).
var _canopy_room: float = INF


func _ready() -> void:
	_height = float(settings.get("target_height", 1.0)) * height_scale
	if wide:
		pitch = deg_to_rad(float(settings.get("pitch_region_deg", -14.0)))
	arm = SpringArm3D.new()
	arm.name = "Bras"
	arm.spring_length = float(settings.get("distance", 6.0))
	var after := AfterArm.new()
	after.name = "ApresBras"
	after.rig = self
	after.process_physics_priority = 1
	add_child(after)
	arm.margin = 0.3
	var probe := SphereShape3D.new()
	probe.radius = 0.3
	arm.shape = probe
	arm.rotation.x = arm_pitch()
	if target is CollisionObject3D:
		arm.add_excluded_object((target as CollisionObject3D).get_rid())
	add_child(arm)
	camera = Camera3D.new()
	camera.name = "Camera"
	camera.fov = float(settings.get("fov_deg", 42.0))
	camera.near = float(settings.get("near", 0.1))
	camera.far = float(settings.get("far", 80.0))
	arm.add_child(camera)
	camera.rotation.x = gaze()
	camera.make_current()
	_add_fill_light()
	rotation.y = yaw


func rotate_by(radians: float) -> void:
	yaw = wrapf(yaw + radians, -PI, PI)
	rotation.y = yaw


## Incline la caméra : positif pour regarder plus haut. Bornée par `pitch_min_deg` (le plus
## plongeant) et `pitch_max_deg` (le plus à l'horizontale) pour ne jamais passer sous le sol.
func tilt_by(radians: float) -> void:
	var low := deg_to_rad(float(settings.get("pitch_min_deg", -60.0)))
	var high := deg_to_rad(float(settings.get("pitch_max_deg", -10.0)))
	pitch = clampf(pitch + radians, low, high)
	if arm != null:
		arm.rotation.x = arm_pitch()
		camera.rotation.x = gaze()


## Inclinaison du bras : il s'arrête à `bras_max_deg`, au-dessus du sol ; plus haut, c'est la caméra
## seule qui lève les yeux vers le ciel ([method gaze]).
func arm_pitch() -> float:
	return minf(pitch, deg_to_rad(float(settings.get("bras_max_deg", -6.0))))


func gaze() -> float:
	return pitch - arm_pitch()


func snap() -> void:
	if target != null:
		global_position = _goal()
		_settle = 2
		_arrived = target.global_position


func _physics_process(delta: float) -> void:
	if target == null:
		return
	var rate := float(settings.get("follow", 6.0))
	global_position = global_position.lerp(_goal(), clampf(rate * delta, 0.0, 1.0))
	_follow_sprint(delta)
	if _settle > 0:
		_settle -= 1
		var moved := target.global_position.distance_to(_arrived) > 0.5
		if _settle == 0 and not in_dialogue and not in_passage and not moved:
			rotate_by(open_turn())


## Après le bras à ressort ([AfterArm], même pas de physique) : la caméra s'avance devant une ramure
## ([CameraCanopy]) au lieu de s'y loger. Fait dans le pas de physique, pour que toute image dessinée
## ensuite la voie, quel que soit l'ordre du rendu.
func clear_canopy(delta: float) -> void:
	if arm == null or camera == null or in_dialogue or not camera.current:
		_canopy_room = INF
		return
	var reach := arm.get_hit_length()
	var room := CameraCanopy.room(get_tree(), arm.global_position, arm.global_basis.z, reach)
	_canopy_room = room if room < _canopy_room else minf(room, _canopy_room + CameraCanopy.RELEASE * delta)
	camera.position.z = minf(reach, _canopy_room)


## Course lancée : le champ s'ouvre un peu, on sent la vitesse (sauf « mouvements réduits »).
func _follow_sprint(delta: float) -> void:
	var fast := target is Player and (target as Player).motor.sprinting() \
		and not Settings.values.switch("mouvements_reduits")
	var wanted := float(settings.get("fov_deg", 42.0)) + (float(settings.get("fov_course_deg", 7.0)) if fast else 0.0)
	camera.fov = lerpf(camera.fov, wanted, clampf(3.0 * delta, 0.0, 1.0))


## Écart d'angle qui laisse [constant ROOM_BEHIND] de recul derrière le héros : 0 si l'angle
## voulu convient ; sinon le premier angle dégagé, sinon le plus dégagé.
func open_turn(reach: float = -1.0) -> float:
	var length := arm.spring_length if reach < 0.0 else reach
	var space := get_world_3d().direct_space_state
	var best := 0.0
	var most := -1.0
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = arm.shape
	if target is CollisionObject3D:
		probe.exclude = [(target as CollisionObject3D).get_rid()]
	for turn in TURNS:
		var back := Basis(Vector3.UP, yaw + turn) * Basis(Vector3.RIGHT, arm_pitch()) * Vector3.BACK
		# Même sonde que le bras (une sphère balayée) : ce que le bras heurtera, poteau mince compris.
		probe.transform = Transform3D(Basis(), _goal())
		probe.motion = back * length
		var free := length * float(space.cast_motion(probe)[0])
		if free >= ROOM_BEHIND:
			return turn
		if free > most:
			most = free
			best = turn
	return best


func _goal() -> Vector3:
	return target.global_position + Vector3.UP * _height


## Plan sur l'épaule pendant un dialogue ([param on]), ou retour au cadrage d'exploration ;
## sans couper : bras, inclinaison et hauteur glissent ensemble (`dialogue` de camera.json) ;
## au retour, la caméra retrouve l'inclinaison choisie par le joueur ([member pitch]).
func set_dialogue(on: bool, instant: bool = false) -> void:
	if on == in_dialogue or arm == null:
		return
	in_dialogue = on
	var shot: Dictionary = settings.get("dialogue", {}) if on else settings
	var side := float((settings.get("dialogue", {}) as Dictionary).get("side", 0.0)) if on else 0.0
	instant = instant or Settings.values.switch("mouvements_reduits")
	var duration := float((settings.get("dialogue", {}) as Dictionary).get("duration", 0.6))
	if on and target != null and "facing" in target:
		var goal_yaw: float = target.get("facing")
		yaw = wrapf(goal_yaw, -PI, PI)
	# Retour au jeu : une scène a pu laisser le héros dos à une colonne, la caméra s'en dégage.
	if not on and target != null and is_inside_tree():
		yaw = wrapf(yaw + open_turn(float(settings.get("distance", 6.0))), -PI, PI)
	if _tween != null:
		_tween.kill()
	var tilt := deg_to_rad(float(shot.get("pitch_deg", -28.0))) if on else arm_pitch()
	if instant:
		arm.spring_length = float(shot.get("distance", 6.0))
		arm.rotation.x = tilt
		camera.rotation.x = 0.0 if on else gaze()
		arm.position.x = side
		_height = float(shot.get("target_height", 1.0)) * height_scale
		rotation.y = _nearest(rotation.y, yaw)
		global_position = _goal()
		return
	_tween = create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(arm, "spring_length", float(shot.get("distance", 6.0)), duration)
	_tween.tween_property(arm, "rotation:x", tilt, duration)
	_tween.tween_property(camera, "rotation:x", 0.0 if on else gaze(), duration)
	_tween.tween_property(arm, "position:x", side, duration)
	_tween.tween_property(self, "_height", float(shot.get("target_height", 1.0)) * height_scale,
		duration)
	_tween.tween_property(self, "rotation:y", _nearest(rotation.y, yaw), duration)


## Début d'un geste [param kind] : si le geste a sa caméra de passage, plonge vers le vide.
## [param instant] (mouvements réduits) : pas de glissement, le cadrage ne bouge pas.
func begin_passage(kind: String, instant: bool = false) -> void:
	var data: Dictionary = settings.get("passage", {})
	if arm == null or in_dialogue or instant or not PassageShot.applies(kind, data):
		return
	in_passage = true
	var shot := PassageShot.dive(data)
	_glide_to(float(shot.distance), deg_to_rad(float(shot.pitch_deg)), float(shot.duration))


## Fin du geste : plan large à l'arrivée, tenu un instant, puis retour au cadrage du joueur.
func end_passage() -> void:
	if not in_passage or arm == null:
		return
	var shot := PassageShot.arrival(settings.get("passage", {}))
	_glide_to(float(shot.distance), deg_to_rad(float(shot.pitch_deg)), float(shot.duration))
	_tween.chain().tween_interval(float(shot.hold_s))
	_tween.chain().tween_property(arm, "spring_length", float(settings.get("distance", 6.0)),
		float(shot.return_s))
	_tween.parallel().tween_property(arm, "rotation:x", arm_pitch(), float(shot.return_s))
	_tween.parallel().tween_property(camera, "rotation:x", gaze(), float(shot.return_s))
	_tween.chain().tween_callback(func() -> void: in_passage = false)


func _glide_to(distance: float, tilt: float, duration: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween().set_parallel().set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(arm, "spring_length", distance, duration)
	_tween.tween_property(arm, "rotation:x", tilt, duration)
	_tween.tween_property(camera, "rotation:x", 0.0, duration)


## Rapport de taille du héros jouable [param hero] : adulte (19 ans) sur enfant, quand le jeu
## le montre adulte ([method Locomotion.hero_path]) ; 1 sinon.
static func height_scale_for(hero: String, flags: Dictionary = HeroNames.flags) -> float:
	var figure := CharacterAge.figure_of_hero(hero)
	if figure.is_empty() or Locomotion.hero_path(hero, flags) == Locomotion.hero_path(hero, {}):
		return 1.0
	var child := float(CharacterModel.entry_of(figure).get("taille", 1.0))
	return CharacterAge.height_of(figure, child, flags) / maxf(child, 0.01)


## Angle équivalent à [param goal] le plus proche de [param from] (tourner par le plus court).
static func _nearest(from: float, goal: float) -> float:
	return from + wrapf(goal - from, -PI, PI)


## Lumière douce qui suit la caméra et n'éclaire que les personnages (couche [constant
## KameModel.CHARACTER_LAYER]) : Kamé reste lisible de dos dans la salle obscure.
func _add_fill_light() -> void:
	var data: Dictionary = settings.get("fill_light", {})
	if open_air:
		data = settings.get("fill_light_dehors", data)
	if data.is_empty():
		return
	var light := OmniLight3D.new()
	light.name = "LumierePersonnage"
	light.light_color = Color(str(data.get("color", "ffffff")))
	light.light_energy = float(data.get("energy", 0.5))
	light.omni_range = float(data.get("range", 8.0))
	light.position.y = float(data.get("height", 1.5))
	light.position.z = float(data.get("recul", 0.0))
	light.light_cull_mask = 1 << (KameModel.CHARACTER_LAYER - 1)
	light.shadow_enabled = false
	camera.add_child(light)


## Passe après le bras à ressort, qui replace la caméra à chaque pas de physique.
class AfterArm extends Node:
	var rig: FollowCamera

	func _physics_process(delta: float) -> void:
		rig.clear_canopy(delta)
