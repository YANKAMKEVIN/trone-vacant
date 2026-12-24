class_name StrayBolt3D
extends Node
## Révélation involontaire d'Alma : emprunter son vrai corps, cadrer ses mains et les deux gardes,
## puis rendre le tableau au récit. Aucun double, aucune incantation, aucun changement de dégâts.

const COLOR := Color("8ccfe7")
const LENGTH := 2.2
var stage: BattleStage
var source: Node3D
var model: CharacterModel
var pose: PerformancePose
var targets: Array[Node3D] = []
var original: Transform3D
var old_camera: Transform3D
var old_fov: float
var clock := 0.0
var flashed := false
var restored := false
var life := -1.0
var hand_points: Array[Vector3] = []


static func cast(on: BattleStage, id: String, foes: Array[Combatant]) -> StrayBolt3D:
	if on is BattleStage2D or id != "etincelle_alma": return null
	var parent: Node = on.get_parent()
	while parent != null and not parent is Place: parent = parent.get_parent()
	var place := parent as Place
	if place == null or place.story == null: return null
	var body := StagingCast.find(place, place.story.cast, "alma")
	if body.get("model") == null or body.get("body") == null: return null
	var shown: Array[Node3D] = []
	for foe in foes:
		var figure := on.figure(foe.uid)
		if figure != null and figure.visible: shown.append(figure)
	if shown.is_empty(): return null
	var take := StrayBolt3D.new()
	take.name = "EtincelleAlma"
	take.stage = on
	take.source = body.body
	take.model = body.model
	take.targets = shown
	on.add_child(take)
	take._begin(place)
	return take


func _begin(place: Place) -> void:
	original = source.global_transform
	old_camera = stage.camera.transform
	old_fov = stage.camera.fov
	var at := stage.to_global(Vector3(-4.2, 0, -0.5))
	at.y = place.layout.ground_y(at.x, at.z)
	source.global_transform = Transform3D(stage.global_basis * Basis(Vector3.UP, -PI / 2), at)
	pose = PerformancePose.attach(model)
	model.play("idle")
	if model.life != null:
		life = model.life.external
		model.life.external = 0.0
	var face := FaceLife.of(model)
	if face != null: face.feel("peur", 0.85)
	# Coupe large : Alma à gauche, gardes à droite ; ni zoom brutal ni flash plein écran.
	stage.camera.position = Vector3(-1.0, 2.4, 8.5)
	stage.camera.look_at(stage.to_global(Vector3(-0.2, 0.9, 0.3)))
	stage.camera.fov = 49.0
	_apply_pose(0.0)


func _process(delta: float) -> void:
	if not is_instance_valid(stage) or not is_instance_valid(source):
		queue_free()
		return
	clock += delta * stage.speed
	_apply_pose(clock)
	if not flashed and clock >= 0.45:
		flashed = true
		_strike()
	if clock >= LENGTH: queue_free()


func _apply_pose(at: float) -> void:
	if pose == null: return
	var recoil := sin(PI * clampf((at - 0.45) / 0.85, 0.0, 1.0))
	var open := smoothstep(0.0, 0.3, at) * (1.0 - smoothstep(1.25, LENGTH, at))
	# Réflexe de protection, mains ouvertes devant le corps ; le choc la fait reculer du buste.
	pose.angles = {"Spine2": [-8.0 * recoil, 0, 0], "Head": [-6.0 * open, 0, 0],
		"LeftArm": [-32.0 * open, 0, -12.0 * open], "RightArm": [-32.0 * open, 0, 12.0 * open],
		"LeftForeArm": [-48.0 * open, 0, 0], "RightForeArm": [-48.0 * open, 0, 0]}


func _strike() -> void:
	if model.skeleton == null or stage.fx == null: return
	hand_points.clear()
	for side: String in ["Left", "Right"]:
		var bone := DialoguePose.bone_of(model.skeleton, side + "Hand")
		if bone < 0: continue
		var point: Vector3 = pose.last_points.get(side + "Hand", Vector3.INF) if pose != null else Vector3.INF
		if point == Vector3.INF:
			point = model.skeleton.global_transform * model.skeleton.get_bone_global_pose(bone).origin
		hand_points.append(stage.to_local(point))
	if hand_points.is_empty(): return
	for i in targets.size():
		var figure := targets[i]
		if not is_instance_valid(figure): continue
		var chest := figure.position + Vector3.UP * float(figure.get_meta("taille", 1.7)) * 0.6
		stage.fx._bolt(hand_points[i % hand_points.size()], chest, COLOR,
			0.0 if stage.reduced_motion else 0.45, 0.55, 0.045 if stage.reduced_motion else 0.065)
		stage.fx.spawn("etincelles", figure.position, COLOR, 1.6)
	if not stage.reduced_motion:
		stage.fx._light(hand_points[0], COLOR, 0.35)


func _exit_tree() -> void:
	_restore()


func _restore() -> void:
	if restored: return
	restored = true
	if is_instance_valid(source): source.global_transform = original
	if is_instance_valid(model) and model.life != null: model.life.external = life
	if is_instance_valid(pose): pose.queue_free()
	if is_instance_valid(stage) and is_instance_valid(stage.camera):
		stage.camera.transform = old_camera
		stage.camera.fov = old_fov
