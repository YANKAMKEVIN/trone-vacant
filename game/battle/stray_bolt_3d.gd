class_name StrayBolt3D
extends Node
## Révélation involontaire d'Alma : emprunter son vrai corps, cadrer ses mains et les deux gardes,
## puis rendre le tableau au récit. Aucun double, aucune incantation, aucun changement de dégâts.

const COLOR := Color("8ccfe7")
const LENGTH := 2.5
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
var sparks: Array[MeshInstance3D] = []
var target_uids: Array[String] = []
var wide := false
var hud: Control
var hud_visible := false
var paths: Array[Array] = []


static func cast(on: BattleStage, id: String, foes: Array[Combatant], overlay: Control = null) -> StrayBolt3D:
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
	take.hud = overlay
	take.source = body.body
	take.model = body.model
	take.targets = shown
	for foe in foes:
		if on.figure(foe.uid) in shown: take.target_uids.append(foe.uid)
	on.add_child(take)
	take._begin(place)
	return take


func _begin(place: Place) -> void:
	if place.story.staging != null: place.story.staging.suspend_camera()
	stage.camera.make_current()
	if hud != null:
		hud_visible = hud.visible
		hud.hide()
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
	if stage.reduced_motion:
		_wide_frame()
	else:
		stage.camera.position = stage.to_local(source.global_position) + Vector3(0, 1.1, 2.2)
		stage.camera.look_at(source.global_position + Vector3.UP * model.height() * 0.7)
		stage.camera.fov = 37.0
	for side in 2:
		var spark := stage.fx._orb("esprit", 0.028, COLOR)
		var material := spark.material_override as StandardMaterial3D
		material.albedo_color = Color(COLOR, 0.35)
		material.emission = COLOR * 0.4
		stage.fx.add_child(spark)
		spark.hide()
		sparks.append(spark)
	_apply_pose(0.0)


func _process(delta: float) -> void:
	if not is_instance_valid(stage) or not is_instance_valid(source):
		queue_free()
		return
	clock += delta * stage.speed
	_apply_pose(clock)
	_hands()
	for i in sparks.size():
		var envelope := smoothstep(0.1, 0.55, clock) * (1.0 - smoothstep(1.0, 1.6, clock))
		sparks[i].visible = envelope > 0.01 and hand_points.size() > i
		if hand_points.size() > i: sparks[i].position = hand_points[i]
		sparks[i].scale = Vector3.ONE * maxf(0.01, envelope * (0.5 if stage.reduced_motion else 1.0))
	if not wide and clock >= 0.65: _wide_frame()
	if not flashed and clock >= 0.85:
		flashed = true
		_strike()
	if clock >= LENGTH: queue_free()


func _apply_pose(at: float) -> void:
	if pose == null: return
	var recoil := sin(PI * clampf((at - 0.85) / 0.85, 0.0, 1.0))
	var open := smoothstep(0.0, 0.3, at) * (1.0 - smoothstep(1.25, LENGTH, at))
	# Réflexe de protection, mains devant le corps ; le choc la fait reculer du buste.
	pose.angles = {"Spine2": [-8.0 * recoil, 0, 0], "Head": [-6.0 * open, 0, 0],
		"LeftArm": [-32.0 * open, 0, -12.0 * open], "RightArm": [-32.0 * open, 0, 12.0 * open],
		"LeftForeArm": [-48.0 * open, 0, 0], "RightForeArm": [-48.0 * open, 0, 0]}


func _hands() -> void:
	if model.skeleton == null: return
	hand_points.clear()
	for side: String in ["Left", "Right"]:
		var bone := DialoguePose.bone_of(model.skeleton, side + "Hand")
		if bone < 0: continue
		var point: Vector3 = pose.last_points.get(side + "Hand", Vector3.INF) if pose != null else Vector3.INF
		if point == Vector3.INF:
			point = model.skeleton.global_transform * model.skeleton.get_bone_global_pose(bone).origin
		hand_points.append(stage.to_local(point))


func _wide_frame() -> void:
	wide = true
	stage.camera.position = Vector3(-0.2, 2.0, 6.6)
	stage.camera.look_at(stage.to_global(Vector3(-0.2, 0.9, 0.3)))
	stage.camera.fov = 45.0


func _strike() -> void:
	if stage.fx == null: return
	_hands()
	if hand_points.is_empty(): return
	for uid in target_uids: stage.play_hit(uid, true)
	for i in targets.size():
		var figure := targets[i]
		if not is_instance_valid(figure): continue
		var chest := figure.position + Vector3.UP * float(figure.get_meta("taille", 1.7)) * 0.6
		var from := hand_points[i % hand_points.size()]
		# Monter avant de traverser le groupe : la décharge ne passe pas à travers Fatou et Kamé.
		var path: Array[Vector3] = [from, from + Vector3.UP * 1.35, Vector3(-0.2, 2.45, 0.4), chest]
		paths.append(path)
		for k in path.size() - 1:
			stage.fx._bolt(path[k], path[k + 1], COLOR,
				0.0 if stage.reduced_motion else 0.3, 0.55, 0.045 if stage.reduced_motion else 0.065)
		stage.fx.spawn("etincelles", figure.position, COLOR, 1.6)
	if not stage.reduced_motion:
		stage.fx._light(hand_points[0], COLOR, 0.35)


func _exit_tree() -> void:
	_restore()


func _restore() -> void:
	if restored: return
	restored = true
	if is_instance_valid(hud): hud.visible = hud_visible
	for spark in sparks:
		if is_instance_valid(spark): spark.queue_free()
	if is_instance_valid(source): source.global_transform = original
	if is_instance_valid(model) and model.life != null: model.life.external = life
	if is_instance_valid(pose): pose.queue_free()
	if is_instance_valid(stage) and is_instance_valid(stage.camera):
		stage.camera.transform = old_camera
		stage.camera.fov = old_fov
		stage.camera.make_current()
