class_name LinkedPlay
extends RefCounted
## Une chronologie de duo suit les contacts des gestes disponibles sur ses vrais modèles.


static func aligned_beats(d: BattleDirector, plan: Dictionary, actor: String,
		partner: String, targets: Array[String]) -> Array[Dictionary]:
	d._motion_id = String(plan.get("technique", ""))
	d._motion_beat = 0
	var beats: Array = (plan.temps as Array).duplicate(true)
	beats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.a) < float(b.a))
	var impact := INF
	for beat: Dictionary in beats:
		if beat.get("impact", false):
			impact = float(beat.a)
			break
	var last_by_body := {}
	for index in beats.size():
		var beat: Dictionary = beats[index]
		var gesture := String(beat.get("geste", ""))
		if float(beat.a) > impact or not gesture in ["melee", "estoc", "bond", "charge_longue",
				"tir", "incantation", "fantome"]:
			continue
		var who := d._who(String(beat.get("qui", "acteur")), actor, partner, targets)
		var uid := who[0] if not who.is_empty() else actor
		last_by_body[uid] = {"index": index, "seconds": BattleGestures.contact_time(d, uid, gesture)}
	var contacts := {}
	for last: Dictionary in last_by_body.values():
		contacts[int(last.index)] = float(last.seconds)
	return BattleChoreography.align(beats, contacts,
		float(d.staging.data.liees.get("cinematique_max", 2.0)))


static func play(d: BattleDirector, plan: Dictionary, actor: String, partner: String,
		targets: Array[String], show: Callable) -> void:
	BattleMotionWarm.action(d, plan, actor, partner, targets)
	await BattleApproach.warmed(d.stage)
	await BattleApproach.linked(d, plan, actor, partner, targets)
	d._contacts.clear()
	var beats := aligned_beats(d, plan, actor, partner, targets)
	var color := Color(String(plan.couleur))
	await PartitionPlay.announce_linked(d, beats, actor, targets)
	var limit := float(d.staging.data.liees.get("cinematique_max", 2.0))
	var clock := d.stage.create_tween()
	clock.tween_interval((maxf(limit, BattleStaging.scene_length({"temps": beats})) + 0.3) / d.speed)
	var shown := false
	for beat in beats:
		var now := clock.get_total_elapsed_time() * d.speed
		if float(beat.a) > now:
			await d._wait(float(beat.a) - now)
		if not shown:
			PartitionPlay.retime_linked(d, beats, clock.get_total_elapsed_time() * d.speed)
		var who := d._who(String(beat.get("qui", "acteur")), actor, partner, targets)
		if beat.has("camera"):
			d._beat_camera(String(beat.camera), actor, partner, targets)
		if beat.has("geste"):
			d._gesture(who[0] if not who.is_empty() else actor, String(beat.geste),
				targets[0] if not targets.is_empty() else actor)
		if beat.has("trajet") and not targets.is_empty():
			d.fx.travel(String(beat.trajet), BattleEmission.origin(d, actor),
				d._center(targets) + Vector3.UP * 0.6,
				color, 0.42)
		var striking := bool(beat.get("impact", false)) and not shown
		if striking:
			clock.pause()
			for uid: String in d._contacts:
				await d._wait_contact(uid)
			d.impact_retimed.emit(0.0)
		d._sound(String(beat.get("son", "")))
		for kind: String in beat.get("fx", []):
			if String(beat.get("qui", "")) == "centre" or kind in ["chaine", "arc_electrique"]:
				d._zone([kind], who if who.size() > 1 else targets, color)
			else:
				for uid in who:
					d.fx.spawn(kind, d._feet(uid), color, d._height(uid), d._chest(actor), 1.4)
		d._vibrate(String(beat.get("vibration", "")), color)
		if striking:
			BattleContact.mark(d, actor, targets, 0)
			if d.impact_gate.is_valid():
				await d.impact_gate.call(actor, targets)
			clock.play()
			shown = true
			show.call()
	if not shown:
		show.call()
	var remaining := maxf(0.0, limit - clock.get_total_elapsed_time() * d.speed)
	clock.kill()
	await d._wait(minf(0.3, remaining))
	d._return(actor)
	if partner != "":
		d._return(partner)
	await BattleApproach.wait_return(d, actor)
	if partner != "":
		await BattleApproach.wait_return(d, partner)
