class_name BattleMotionTravel
extends RefCounted
## Placement physique 3D : portée de la prise, pas d'élan, puis retrait en appui.


static func applies(d: BattleDirector, uid: String, gesture: String) -> bool:
	return not d.stage is BattleStage2D and not d._motion_id.is_empty() \
		and gesture in ["melee", "estoc", "charge_longue", "bond"] \
		and _has_body(d.stage.figure(uid))


static func play(d: BattleDirector, uid: String, gesture: String, target: String) -> float:
	if AdultMasseDuel3D.applies(d, uid):
		return AdultMasseDuel3D.contact(d, uid)
	if AdultSabreDuel3D.applies(d, uid):
		return AdultSabreDuel3D.contact(d, uid)
	if AdultSpearDuel3D.attacks(d, uid, gesture):
		return AdultSpearDuel3D.contact(d, uid)
	if not AuthoredCombat3D.spec(d, uid, gesture).is_empty():
		return AuthoredCombat3D.play(d, uid)
	var f := d.stage.figure(uid)
	var old := f.get_meta("retour_combat") as Tween if f.has_meta("retour_combat") else null
	if old != null and old.is_valid():
		old.kill()
	var c := d.battle.find(uid)
	var spec := BattleMotions.recipe(BattleMotions.usage(d._motion_id, c.weapon,
		gesture, d._motion_beat))
	var space: Dictionary = spec.get("espace", {})
	if d.stage.rooted(uid):
		var fixed := f.create_tween()
		d._contacts[uid] = fixed
		var marker := maxf(d._attack_clip(f, uid), 0.28)
		fixed.tween_property(f, "rotation:x", f.rotation.x - deg_to_rad(
			float(space.get("flexion_deg", 8.0))), marker / d.speed)
		return marker
	var from := f.position
	var to := destination(d, uid, target, space)
	var delta := to - from
	if delta.length_squared() > 0.01:
		f.rotation.y = atan2(-delta.x, -delta.z)
	var feet := BattleFootwork.of(f) if gesture != "bond" else null
	if feet != null:
		feet.begin(delta, d._height(uid), true)
	var tw := f.create_tween()
	d._contacts[uid] = tw
	var travel := float(space.get("pas_s", 0.26))
	var wind := d._windup(tw, d._attack_clip(f, uid), travel)
	tw.tween_method(_step.bind(f, from, to, 0.0 if feet != null else float(space.get("levee", 0.04)),
		float(space.get("lateral", 0.0))), 0.0, 1.0, travel / d.speed)
	return wind + travel


static func destination(d: BattleDirector, uid: String, target: String,
		space: Dictionary) -> Vector3:
	var from := d.stage.figure(uid).position
	if d.stage.rooted(uid) or d.stage.figure(target) == null or uid == target:
		return from
	var goal := d.stage.figure(target).position
	var direction := (goal - from).normalized()
	var reach := float(space.get("portee_reelle_m",
		float(space.get("portee", 0.85)) * d._height(uid) / 1.7))
	if BattleEquipment.skeleton_of(d.stage.figure(uid)) == null:
		reach = _native_reach(d.stage.figure(uid), direction)
	return goal - direction * minf(reach, from.distance_to(goal))


static func retreat(d: BattleDirector, uid: String) -> bool:
	if d.stage is BattleStage2D:
		return false
	var f := d.stage.figure(uid)
	if f == null or not _has_body(f):
		return false
	if d.stage.rooted(uid):
		var fixed := f.create_tween()
		fixed.tween_property(f, "rotation", d.stage.home_of(uid).basis.get_euler(), 0.25 / d.speed)
		return true
	var to := d.stage.home_of(uid).origin
	var feet := BattleFootwork.of(f)
	if f.position.distance_to(to) < 0.08:
		if feet != null and feet.active:
			feet.release(d.speed)
		return false
	if BattleBurstTravel.applies(d, uid):
		var burst := BattleBurstTravel.start(d, uid, to, true)
		f.set_meta("retour_combat", burst)
		burst.tween_property(f, "rotation", d.stage.home_of(uid).basis.get_euler(), 0.1 / d.speed)
		return true
	var usage := BattleMotions.usage(d._motion_id,
		d.battle.find(uid).weapon, d._motion_gesture, d._motion_beat)
	var spec := BattleMotions.recipe(usage)
	var space: Dictionary = spec.get("espace", {})
	var tw := f.create_tween()
	f.set_meta("retour_combat", tw)
	var seconds := float(space.get("retour_s", 0.38))
	if feet != null:
		var model := AuthoredCombat3D.body(f)
		if (model != null and model.battle_guard) or GuardLivingDuel3D.active(f):
			feet.begin_guarded(to - f.position, d._height(uid))
		else:
			feet.begin(to - f.position, d._height(uid))
		seconds = maxf(seconds, feet.travel_seconds(f.position.distance_to(to),
			float(BattleMotions.data().appuis.retrait_m_s)))
	var guard := usage + ":retour" if spec.has("retour") else \
		String(BattleMotions.data().appuis.retour_usage) if feet != null else "esquive"
	guard = AdultSpearDuel3D.guard_usage(d, uid, guard)
	guard = AdultSabreDuel3D.guard_usage(d, uid, guard)
	guard = AdultMasseDuel3D.guard_usage(d, uid, guard)
	var living := AuthoredCombat3D.body(f)
	var guard_body := GuardLivingDuel3D.body(f) if GuardLivingDuel3D.active(f) else null
	var continuous := (living != null and living.living_guard(guard)) or guard_body != null
	if continuous:
		if living != null: living.set_battle_guard(guard)
		else: guard_body.play("idle")
	else:
		d.stage.play_clip(uid, guard)
	if feet != null and not continuous:
		for body in f.get_children():
			if body is KameModel or body is CharacterModel:
				var player: AnimationPlayer = body.player
				var clip := AuthoredCombatClips.name_of(guard, player)
				if clip.is_empty():
					clip = CombatClips.LIBRARY + "/" + CombatClips.clip_of(guard)
				if player.has_animation(clip):
					var end := seconds + float(BattleMotions.data().appuis.rassembler_s) \
						+ float(BattleMotions.data().appuis.fondu_s)
					body.play_combat(guard, d.speed * player.get_animation(clip).length / end)
	tw.tween_method(_step.bind(f, f.position, to,
		0.0 if feet != null else float(space.get("retrait_levee", 0.08)), 0.0),
		0.0, 1.0, seconds / d.speed)
	if feet != null:
		tw.tween_callback(feet.release.bind(d.speed))
	tw.tween_property(f, "rotation", d.stage.home_of(uid).basis.get_euler(), 0.1 / d.speed)
	return true


static func _step(k: float, f: Node3D, from: Vector3, to: Vector3,
		height: float, side: float) -> void:
	if not is_instance_valid(f):
		return
	var direction := (to - from).normalized()
	var lateral := Vector3(-direction.z, 0, direction.x)
	var phase := smoothstep(0, 1, k)
	f.position = from.lerp(to, phase) + (Vector3.UP * height + lateral * side) * sin(PI * k)
	var sk := BattleEquipment.skeleton_of(f)
	var feet := sk.get_node_or_null("AppuisCombat") as BattleFootwork if sk != null else null
	if feet != null and feet.active:
		feet.progress = phase


static func _has_body(f: Node3D) -> bool:
	if f == null:
		return false
	for child in f.get_children():
		if child is KameModel or child is CharacterModel:
			return true
	return false


static func _native_reach(f: Node3D, direction: Vector3) -> float:
	var reach := 0.2
	for mesh: MeshInstance3D in f.find_children("*", "MeshInstance3D", true, false):
		var box := mesh.get_aabb()
		for i in 8:
			var point := mesh.to_global(box.get_endpoint(i)) - f.global_position
			reach = maxf(reach, point.dot(f.get_parent().global_basis * direction))
	return reach + 0.12
