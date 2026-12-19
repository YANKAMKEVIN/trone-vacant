class_name SpearStorm3D
extends Node3D
## Présentation locale de Percée/Foudre : charge, fer suivi, contact puis récupération.
## Aucun appel de résolution ni modification d'une règle de combat.

const PATH := "res://data/battle/percee_foudre_3d.json"
var director: BattleDirector
var actor: String
var targets: Array[String] = []
var visual: StormSpearFx
var phases: Array[String] = []


static func data() -> Dictionary:
	return DataFile.load_dict(PATH)


static func matches(d: BattleDirector, uid: String) -> bool:
	var c := d.battle.find(uid)
	return not d.stage is BattleStage2D and d._motion_id == "percee" and c != null \
		and c.base_id == "kame" and c.weapon == "lance" and c.imprint == "foudre" \
		and AuthoredCombat3D.body(d.stage.figure(uid)) != null and not d.stage.rooted(uid)


static func create(d: BattleDirector, plan: Dictionary, uid: String,
		victims: Array[String]) -> SpearStorm3D:
	if not matches(d, uid) or victims.is_empty():
		return null
	var spear := d.stage.figure(uid).find_child("Arme_lance", true, false) as MeshInstance3D
	if spear == null:
		return null
	var node := SpearStorm3D.new()
	node.name = "PerceeFoudre"
	node.director = d
	node.actor = uid
	node.targets = victims.duplicate()
	d.stage.add_child(node)
	node.visual = StormSpearFx.new()
	node.visual.spear = spear
	node.visual.camera = d.stage.camera
	node.visual.rate = d.speed
	node.visual.reduced = d.stage.reduced_motion
	node.visual.lights = bool(d.fx.load.get("lumieres", false))
	node.visual.detail = bool(d.fx.load.get("detail", false))
	node.add_child(node.visual)
	# Une copie locale : ne pas modifier la mise en scène partagée, ni la version 2D.
	plan.impact = []
	plan.zone = []
	plan.lancer = []
	plan.son_impact = "foudre"
	plan.vibration = ""
	plan.camera = "percee_foudre"
	var staging := BattleStaging.new(d.staging.data.duplicate(true))
	staging.data.cameras["percee_foudre"] = data().camera
	d.cam.staging = staging
	d.impact_reached.connect(node._contact)
	return node


static func guard_usage(d: BattleDirector, uid: String, usage: String, fallback: String) -> String:
	if AdultSpearDuel3D.matches(d.stage, d.battle, uid):
		return AdultSpearDuel3D.guard_usage(d, uid, fallback)
	if matches(d, uid) and not AuthoredCombat3D.spec(d, uid, "estoc").is_empty():
		return fallback
	return usage + ":retour" if matches(d, uid) else fallback


func charge() -> void:
	phases.append("preparation")
	var figure := director.stage.figure(actor)
	var model := AuthoredCombat3D.body(figure)
	var usage := BattleMotions.usage("percee", "lance", "estoc")
	model.set_battle_guard(guard_usage(director, actor, usage,
		BattleGuardPose.usage_for(usage, model.player)))
	model.tree.advance(0.0)
	var feet := BattleFootwork.of(figure)
	feet.begin(Vector3.ZERO, director._height(actor), true)
	var home := figure.position
	var spec := data()
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		figure.position = home - Vector3.UP * sin(PI * k) * float(spec.flexion_m)
		visual.power = smoothstep(0.0, 1.0, k), 0.0, 1.0, float(spec.charge_s) / director.speed)
	await tw.finished
	figure.position = home
	feet.release(director.speed)
	await feet.wait_idle()
	visual.tracing = true
	phases.append("execution")
	figure.set_meta("signature_phases", phases)


func _contact(uid: String, victims: Array, _beat: int, _at: int) -> void:
	if uid != actor:
		return
	phases.append("contact")
	visual.tracing = false
	for victim: String in victims:
		var figure := director.stage.figure(victim)
		if figure == null:
			continue
		figure.set_meta("reaction_percee_foudre", data().reaction)
		visual.contact(figure.global_position + Vector3.UP * director._height(victim) * 0.6,
			figure.global_position)
	_recovery_started.call_deferred()


func _recovery_started() -> void:
	if not "recuperation" in phases:
		phases.append("recuperation")


func recover() -> void:
	_recovery_started()
	var model := AuthoredCombat3D.body(director.stage.figure(actor))
	# La source adulte est procédurale, l'enfant a ses pistes originales : attendre le vrai OneShot.
	while is_instance_valid(model) and model.is_inside_tree() \
			and bool(model.tree.get("parameters/combat/active")):
		await get_tree().process_frame
	var tw := create_tween()
	tw.tween_property(visual, "power", 0.0, float(data().extinction_s) / director.speed)
	await tw.finished
	for uid in targets:
		var figure := director.stage.figure(uid)
		if figure != null and figure.has_meta("reaction_percee_foudre"):
			figure.remove_meta("reaction_percee_foudre")


func finish() -> void:
	phases.append("garde")
	director.stage.figure(actor).set_meta("signature_phases", phases.duplicate())
	queue_free()


func _exit_tree() -> void:
	if director == null or not is_instance_valid(director.stage):
		return
	for uid in targets:
		var figure := director.stage.figure(uid)
		if is_instance_valid(figure) and figure.has_meta("reaction_percee_foudre"):
			figure.remove_meta("reaction_percee_foudre")
	director.cam.staging = director.staging
	director = null
