class_name BattleFollow
extends RefCounted
## Les contacts suivants utilisent la technique en cours, pas systématiquement une mêlée.


static func spec(d: BattleDirector, actor: String, beat: int) -> Dictionary:
	d._motion_beat = beat
	var c := d.battle.find(actor)
	var gesture := BattleMotions.gesture(d._motion_id, c.weapon,
		String(d._motion_plan.get("geste", "melee")), beat)
	var recipe := BattleMotions.recipe(BattleMotions.usage(d._motion_id, c.weapon, gesture, beat))
	var path := String(recipe.get("trajet", d._motion_plan.get("trajet", "")))
	var travel := 0.0 if path.is_empty() else (0.18 if path == "fleche" else 0.32)
	return {"geste": gesture, "trajet": path, "voyage": BattleFx.travel_duration(path, travel),
		"voyage_base": travel,
		"contact": BattleGestures.contact_time(d, actor, gesture)}


static func play(d: BattleDirector, actor: String, targets: Array[String], beat: int,
		announce: bool = false) -> void:
	var step := spec(d, actor, beat)
	var target := targets[0] if not targets.is_empty() else actor
	await BattleApproach.close(d, actor, target, String(step.geste))
	if announce:
		d.impact_ahead.emit(actor, d.impact_targets if not d.impact_targets.is_empty() else targets,
			(float(step.contact) + float(step.voyage)) / d.speed)
	var contact := d._gesture(actor, String(step.geste), target)
	if d.impact_gate.is_valid():
		d.impact_retimed.emit((contact + float(step.voyage)) / d.speed)
	await d._wait_contact(actor, contact)
	if not String(step.trajet).is_empty():
		BattleEquipment.release(d.stage.figure(actor), String(step.trajet))
		if d.impact_gate.is_valid():
			d.impact_retimed.emit(float(step.voyage) / d.speed)
		var color := Color(String(d._motion_plan.get("couleur", "f4eedd")))
		for i in targets.size():
			if i == targets.size() - 1:
				await d.fx.travel(String(step.trajet),
					BattleEmission.origin(d, actor), d._chest(targets[i]),
					color, float(step.voyage_base))
			else:
				d.fx.travel(String(step.trajet),
					BattleEmission.origin(d, actor), d._chest(targets[i]),
					color, float(step.voyage_base))
