class_name BattleApproach
extends RefCounted
## L'approche précède l'horloge offensive ; le coup conserve son marqueur et ses fenêtres.


static func warmed(stage: BattleStage) -> void:
	# Les tweens ne doivent pas absorber le grand delta de l'image qui vient de cuire les clips.
	await stage.get_tree().process_frame
	await stage.get_tree().process_frame


static func close(d: BattleDirector, uid: String, target: String, gesture: String) -> void:
	if not gesture in ["melee", "estoc", "charge_longue"] or d.stage is BattleStage2D \
			or d.stage.rooted(uid):
		return
	var f := d.stage.figure(uid)
	if f == null or d.stage.figure(target) == null or uid == target:
		return
	var feet := BattleFootwork.of(f)
	if feet == null:
		return
	# Les deux coupes d’un même échange ne poursuivent pas le petit recul de réaction.
	if AdultSabreDuel3D.applies(d, uid) and d._motion_beat > 0:
		return
	var old := f.get_meta("retour_combat") as Tween if f.has_meta("retour_combat") else null
	if old != null and old.is_valid():
		old.kill()
	var c := d.battle.find(uid)
	var usage := BattleMotions.usage(d._motion_id, c.weapon, gesture, d._motion_beat)
	var model := AuthoredCombat3D.body(f)
	if model != null:
		var guard := SpearStorm3D.guard_usage(d, uid, usage, BattleGuardPose.usage_for(usage, model.player))
		model.set_battle_guard(AdultMasseDuel3D.guard_usage(d, uid, AdultSabreDuel3D.guard_usage(d, uid, guard)))
	var spec := BattleMotions.recipe(usage)
	var space := AuthoredCombat3D.space(d, uid, gesture, spec.get("espace", {}))
	var to := BattleMotionTravel.destination(d, uid, target, space)
	var direction := (to - f.position).normalized()
	var lunge := 0.0 if space.has("portee_reelle_m") else \
		float(BattleMotions.data().appuis.poussee_m) * d._height(uid) / 1.7
	if f.position.distance_to(to) <= lunge:
		return
	to -= direction * lunge
	f.rotation.y = atan2(-direction.x, -direction.z)
	var from := f.position
	if BattleBurstTravel.applies(d, uid):
		await BattleBurstTravel.start(d, uid, to).finished
		await feet.wait_idle()
		return
	if model != null and model.battle_guard:
		feet.begin_guarded(to - from, d._height(uid))
	else:
		feet.begin(to - from, d._height(uid))
	var seconds := feet.travel_seconds(from.distance_to(to), float(BattleMotions.data().appuis.approche_m_s))
	var tw := f.create_tween()
	_locomotion(f, true)
	tw.tween_method(_move.bind(f, feet, from, to), 0.0, 1.0, seconds / d.speed)
	await tw.finished
	_locomotion(f, false)
	feet.release(d.speed)
	await feet.wait_idle()


static func linked(d: BattleDirector, plan: Dictionary, actor: String, partner: String,
		targets: Array[String]) -> void:
	d._motion_id = String(plan.get("technique", ""))
	d._motion_beat = 0
	var visited := {}
	for beat: Dictionary in plan.temps:
		var gesture := String(beat.get("geste", ""))
		if not gesture in ["melee", "estoc", "charge_longue"]:
			continue
		for uid in d._who(String(beat.get("qui", "acteur")), actor, partner, targets):
			if not visited.has(uid):
				visited[uid] = true
				await close(d, uid, targets[0] if not targets.is_empty() else actor, gesture)


static func wait_return(d: BattleDirector, uid: String, hold_camera: bool = false) -> void:
	if d.stage is BattleStage2D:
		await SpearDuel2D.wait_return(d, uid)
		return
	var f := d.stage.figure(uid)
	if f == null:
		return
	var tw := f.get_meta("retour_combat") as Tween if f.has_meta("retour_combat") else null
	if tw != null and tw.is_running():
		# Le plan de défense couvre le retour ; un gros plan offensif reprend le plan large.
		if not hold_camera and not AdultSpearDuel3D.hold_defense_camera(d, uid): d.cam.back()
		await tw.finished
	var sk := BattleEquipment.skeleton_of(f)
	var feet := sk.get_node_or_null("AppuisCombat") as BattleFootwork if sk != null else null
	if feet != null:
		await feet.wait_idle()


static func _move(k: float, f: Node3D, feet: BattleFootwork, from: Vector3, to: Vector3) -> void:
	var phase := smoothstep(0, 1, k)
	f.position = from.lerp(to, phase)
	feet.progress = phase
	for body in f.get_children():
		if body is KameModel:
			var kame := body as KameModel
			if kame.battle_guard:
				continue
			var speed := float(BattleMotions.data().appuis.approche_m_s) * 4 * k * (1 - k)
			kame.phase = feet.gait_phase()
			kame.animate(speed, 0.0, 0.0)


static func _locomotion(f: Node3D, moving: bool) -> void:
	for body in f.get_children():
		if body is KameModel:
			var kame := body as KameModel
			if kame.battle_guard:
				continue
			if moving:
				kame.tree.set("parameters/combat/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT)
			else:
				kame.animate(0.0, 0.0, 0.0)
		elif body is CharacterModel:
			(body as CharacterModel).play("run" if moving else "idle")
