class_name AuthoredCombat3D
extends RefCounted
## Pilote Kamé enfant : prise Blender, approche avant le clip, racine fixe et récupération entière.


static func body(figure: Node3D) -> KameModel:
	if figure != null:
		for child in figure.get_children():
			if child is KameModel:
				return child
	return null


static func usage(d: BattleDirector, uid: String, gesture: String) -> String:
	return BattleMotions.usage(d._motion_id, d.battle.find(uid).weapon, gesture, d._motion_beat)


static func context(d: BattleDirector, uid: String, targets: Array[String]) -> void:
	var model := body(d.stage.figure(uid))
	if model == null or d.stage is BattleStage2D:
		return
	# Les trois gestes sont des frappes au torse humain ; les cibles basses gardent leur repli.
	var target := d.stage.figure(targets[0]) if not targets.is_empty() else null
	model.player.set_meta("originaux_autorises", target != null
		and BattleEquipment.skeleton_of(target) != null and d._height(targets[0]) >= 1.0)


static func spec(d: BattleDirector, uid: String, gesture: String) -> Dictionary:
	var model := body(d.stage.figure(uid))
	if model == null or d.stage is BattleStage2D:
		return {}
	var value := usage(d, uid, gesture)
	return AuthoredCombatClips.entry(value, model.player) \
		if AuthoredCombatClips.supports(value, model.player) else {}


static func space(d: BattleDirector, uid: String, gesture: String, base: Dictionary) -> Dictionary:
	var own := spec(d, uid, gesture)
	var out := base.duplicate()
	if AdultMasseDuel3D.applies(d, uid):
		out["portee_reelle_m"] = AdultMasseDuel3D.reach(d.stage.figure(uid), d._motion_id)
		return out
	if AdultSabreDuel3D.applies(d, uid):
		out["portee_reelle_m"] = AdultSabreDuel3D.reach(d.stage.figure(uid))
		return out
	if AdultSpearDuel3D.attacks(d, uid, gesture):
		out["portee_reelle_m"] = AdultSpearAttacks3D.reach(d.stage.figure(uid), d._motion_id)
		return out
	if not own.is_empty():
		out["portee_reelle_m"] = float(own.portee_m)
	return out


static func play(d: BattleDirector, uid: String) -> float:
	var f := d.stage.figure(uid)
	BattleFootwork.stop(f)
	var marker := d._attack_clip(f, uid)
	var model := body(f)
	var value := usage(d, uid, d._motion_gesture)
	var name := AuthoredCombatClips.name_of(value, model.player)
	var old := f.get_meta("fin_geste_original") as Tween if f.has_meta("fin_geste_original") else null
	if old != null and old.is_valid():
		old.kill()
	var end := f.create_tween()
	end.tween_interval(model.player.get_animation(name).length / d.speed)
	f.set_meta("fin_geste_original", end)
	var contact := f.create_tween()
	contact.tween_interval(marker / d.speed)
	d._contacts[uid] = contact
	return marker


static func finish(d: BattleDirector, uid: String) -> bool:
	var f := d.stage.figure(uid)
	if f == null or not f.has_meta("fin_geste_original"):
		return true
	var end := f.get_meta("fin_geste_original") as Tween
	if end != null and end.is_running():
		await end.finished
	var model := body(f)
	if model != null:
		model.tree.set("parameters/guard_rate/scale", 1.0)
	f.remove_meta("fin_geste_original")
	return d.battle.find(uid).is_up()


static func initial(figure: Node3D, c: Combatant) -> void:
	var model := body(figure)
	if model == null:
		return
	var value := BattleMotions.usage(c.strike_technique(), c.weapon,
		BattleMotions.gesture(c.strike_technique(), c.weapon, "melee"))
	model.set_battle_guard(BattleGuardPose.usage_for(value, model.player))
	if AuthoredCombatClips.supports(value, model.player):
		BattleEquipment.update(figure, value)
	model.tree.advance(0.0)


static func equipment(figure: Node3D, value: String) -> void:
	var model := body(figure)
	if model == null:
		return
	var own := AuthoredCombatClips.entry(value, model.player)
	var valid := AuthoredCombatClips.supports(value, model.player)
	if not valid and not bool(figure.get_meta("prise_originale", false)):
		return
	var weapon := str(figure.get_meta("arme_combat", ""))
	var grip: Dictionary = own.prise if valid else ArmamentMesh.data().armes.get(weapon, {})
	for socket: Node3D in figure.get_meta("prises_combat", []):
		var mesh := socket.get_node_or_null("Arme_" + weapon) as MeshInstance3D
		if mesh == null:
			continue
		var angles: Array = grip.rotation_deg
		var offset: Array = grip.position
		mesh.rotation_degrees = Vector3(float(angles[0]), float(angles[1]), float(angles[2]))
		mesh.position = Vector3(float(offset[0]), float(offset[1]), float(offset[2]))
	figure.set_meta("prise_originale", valid)
	var guard := AuthoredCombatClips.prepare(value.get_slice(":", 0) + ":"
		+ value.get_slice(":", 1) + ":lance:" + value.get_slice(":", 3) + ":0:retour",
		model.player, model.skeleton) if valid else ""
	model.combat_guard(guard)
