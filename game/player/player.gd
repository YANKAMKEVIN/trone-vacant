class_name Player
extends CharacterBody3D
## Le joueur (Kamé, ou Sika dans ses chapitres : [member hero]) : corps physique déplacé par [PlayerMotor], corps visible [KameModel]
## (modèle peint et animations Mixamo réglées sur la vitesse réelle).
##
## Entrée : [member forced_input] (bot) sinon le joystick tactile, sinon le stick gauche de la
## manette ou le clavier ([Manette]).

## Kamé a 12 ans et mesure 1,35 m (data/player/locomotion.json, modèle).
const HEIGHT: float = 1.35
const RADIUS: float = 0.25

var motor: PlayerMotor = PlayerMotor.load_default()
## Orientation de la caméra, pour que « vers le haut du joystick » parte devant l'écran.
var camera_yaw: float = 0.0
## Joystick tactile (facultatif).
var stick: TouchStick
## Entrée imposée par le bot ; Vector2.INF = aucune.
var forced_input: Vector2 = Vector2.INF
var forced_run: bool = false
## Milieu sous les pieds ([ClimateGround]) : vitesse et droit de courir.
var speed_scale: float = 1.0
var run_allowed: bool = true
## Course lancée permise (Kamé, dans une région continue) et portée par le Vent ([PlayerMotor]).
var sprint_allowed: bool = false
var wind_run: bool = false
## Kamé court en ce moment (le guet voit plus loin dans une gorge ou sur les toits).
var running: bool = false
var facing: float = 0.0
var model: KameModel
## Héros joué (`data/partie/heros.json`) : son modèle et ses animations. À poser avant l'entrée
## dans l'arbre.
var hero: String = PartyState.leader()
## Geste contextuel en cours ([GestureMotion]) : {kind, start, end, t} ; vide sinon.
## Un geste contextuel commence / finit (la caméra de passage s'y accroche).
signal gesture_began(kind: String)
signal gesture_ended(kind: String)
var gesture: Dictionary = {}
var gestures: GestureMotion
## Arrêt et demi-tour joués en course ([PlayerMoves]).
var moves: PlayerMoves = PlayerMoves.new()
## La nage ([PlayerSwim]) : ses eaux viennent du lieu ([method Place]).
var swim: PlayerSwim = PlayerSwim.new()
var _body: Node3D
var _grapple: GrappleFx
var dust: FootDust
var splash: FootDust
var _turn_rate: float = 0.0


func _ready() -> void:
	var shape := CapsuleShape3D.new()
	shape.radius = RADIUS
	shape.height = HEIGHT
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = HEIGHT / 2
	add_child(collider)
	_body = Node3D.new()
	_body.name = "Corps"
	add_child(_body)
	model = KameModel.new()
	model.loco = Locomotion.load_hero(hero)
	model.name = "Kame"
	_body.add_child(model)
	dust = FootDust.new()
	add_child(dust)
	splash = FootDust.new(true)
	add_child(splash)
	floor_snap_length = 0.3
	_body.rotation.y = facing


func set_facing(yaw: float) -> void:
	facing = yaw
	if _body != null:
		_body.rotation.y = yaw


func read_input() -> Vector2:
	if forced_input != Vector2.INF:
		return forced_input
	if stick != null and stick.vector != Vector2.ZERO:
		return stick.vector
	# Valeur brute (zone morte 0) : la zone morte et la course au bout du stick sont celles de
	# [PlayerMotor], comme pour le joystick tactile.
	return Input.get_vector("move_left", "move_right", "move_back", "move_forward", 0.0)


## Fait le geste [param kind] jusqu'à [param end] (le bouton d'action, [GestureLayer]) : le
## joystick ne répond plus le temps du geste. Rend faux si un geste est déjà en cours.
func perform(kind: String, end: Vector3, motion: GestureMotion) -> bool:
	if not gesture.is_empty():
		return false
	gestures = motion
	var wait := motion.signal_time(kind)
	gesture = {"kind": kind, "start": global_position, "end": end, "t": 0.0, "wait": wait,
		"signal": wait}
	if motion.anchor_height(kind) > 0.0 and _grapple == null:
		_grapple = GrappleFx.create()
		add_child(_grapple)
	velocity = Vector3.ZERO
	gesture_began.emit(kind)
	var flat := Vector2(end.x - global_position.x, end.z - global_position.z)
	if flat.length() > 0.01:
		set_facing(PlayerMotor.facing_yaw(flat))
	return true


func _step_gesture(delta: float) -> void:
	var kind := str(gesture.kind)
	if float(gesture.wait) > 0.0:
		# Signal lumineux avant l'action : le héros ne bouge pas, l'anneau se resserre.
		gesture.wait = float(gesture.wait) - delta
		model.animate(0.0, 0.0, delta)
		if _grapple != null:
			_grapple.pulse(1.0 - maxf(float(gesture.wait), 0.0) / maxf(float(gesture.signal), 0.01))
		return
	var start: Vector3 = gesture.start
	var end: Vector3 = gesture.end
	var flat := Vector2(end.x - start.x, end.z - start.z).length()
	var length := gestures.duration(kind, flat)
	var clip := str(gestures.gesture(kind).get("clip", ""))
	var with_clip := model.has_clip(clip)
	gesture.t = float(gesture.t) + delta / length
	var pace := model.clip_pace(clip, gestures.clip_frame(gesture.t, model.clip_length(clip),
		length).time) if with_clip else {}
	var frame := gestures.sample(kind, start, end, gesture.t, with_clip, pace)
	global_position = frame.position
	if _grapple != null:
		_grapple.pulse(0.0)
		var anchor := end + Vector3.UP * gestures.anchor_height(kind)
		_grapple.rope(float(gesture.t) < 1.0, global_position + Vector3.UP * GrappleFx.HAND_HEIGHT,
			anchor)
	var gliding := float(frame.glide)
	var stride := flat / length if float(gesture.t) < 1.0 else 0.0
	if with_clip:
		# Le clip Mixamo du geste, étiré sur sa durée, par-dessus la course.
		var at := gestures.clip_frame(gesture.t, model.clip_length(clip), length)
		model.animate(stride, 0.0, delta)
		model.pose_clip(clip, float(at.time), float(at.weight))
		model.glide(gliding, false)
	else:
		# Mouvement de remplacement : en vol plané, les jambes ne courent plus.
		model.animate(stride * (1.0 - gliding), 0.0, delta)
		model.crouch(float(frame.crouch))
		model.glide(gliding)
	if float(gesture.t) >= 1.0:
		gesture = {}
		gesture_ended.emit(kind)
		if _grapple != null:
			_grapple.clear()
		model.crouch(0.0)
		model.glide(0.0)
		model.pose_clip(clip, 0.0, 0.0)


func _physics_process(delta: float) -> void:
	if not gesture.is_empty():
		_step_gesture(delta)
		return
	var raw := read_input()
	var push := motor.shape_input(raw).length()
	moves.fade(model, delta)
	if moves.active() and _step_move(push, delta):
		return
	var run := forced_run if forced_input != Vector2.INF else Input.is_action_pressed("run")
	if swim.step(self, raw, run, delta):
		running = false
		return
	var wanted := PlayerMotor.facing_yaw(PlayerMotor.world_direction(motor.shape_input(raw), camera_yaw))
	if push == 0.0:
		motor.track_sprint(false, false, false, 0.0, delta)
	var move := moves.rules.trigger(ground_speed(), motor.run_speed, push, facing, wanted)
	if move != "" and moves.start(move, model, facing, wanted) and _step_move(push, delta):
		return
	running = motor.runs(raw, run, run_allowed)
	motor.track_sprint(running, sprint_allowed, wind_run, ground_speed(), delta)
	var flat := motor.step_velocity(Vector2(velocity.x, velocity.z), raw, run, camera_yaw, delta,
		run_allowed, speed_scale)
	velocity.x = flat.x
	velocity.z = flat.y
	velocity.y = 0.0 if is_on_floor() else velocity.y - motor.gravity * delta
	move_and_slide()
	var before := facing
	if flat.length() > 0.05:
		set_facing(motor.turn_toward(facing, PlayerMotor.facing_yaw(flat), delta))
	_turn_rate = wrapf(facing - before, -PI, PI) / delta if delta > 0.0 else 0.0
	# Vitesse réellement parcourue (après les collisions) : un mur arrête aussi les pas.
	model.animate(ground_speed(), _turn_rate, delta)
	model.rush(wind_run and motor.sprinting())
	dust.enabled = Graphics.tier != "bas"
	dust.feed(global_position, ground_speed(), running, is_on_floor(), delta)


## Un pas de l'arrêt ou du demi-tour joué ; faux quand il est fini ou coupé (le joueur reprend
## la main dans la même image).
func _step_move(push: float, delta: float) -> bool:
	var flat := moves.step(model, push, delta)
	if flat == Vector2.INF:
		if not is_nan(moves.arrived_yaw):
			set_facing(moves.arrived_yaw)
			moves.arrived_yaw = NAN
			# Il repart dans l'autre sens à l'allure de course.
			var dir := Vector2(-sin(facing), -cos(facing))
			velocity = Vector3(dir.x, velocity.y, dir.y) * motor.run_speed
		return false
	velocity.x = flat.x
	velocity.z = flat.y
	velocity.y = 0.0 if is_on_floor() else velocity.y - motor.gravity * delta
	move_and_slide()
	return true


## Vitesse horizontale réellement parcourue (m/s).
func ground_speed() -> float:
	var real := get_real_velocity()
	return Vector2(real.x, real.z).length()
