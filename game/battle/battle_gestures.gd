class_name BattleGestures
extends RefCounted
## Gestes du corps ; durée rendue jusqu’au contact en secondes de clip (vitesse ×1).


static func play(d: BattleDirector, uid: String, gesture: String, target: String,
		hold: float = 0.0) -> float:
	d._wound = 0.0
	var f := d.stage.figure(uid)
	if f == null:
		return 0.0
	if gesture in ["bond", "fantome"]:
		BattleFootwork.stop(f)
	d._contacts.erase(uid)
	if SpearDuel2D.applies(d, uid, target, gesture):
		return SpearDuel2D.play(d, uid, target)
	if BattleMotionTravel.applies(d, uid, gesture):
		return BattleMotionTravel.play(d, uid, gesture, target)
	var home := d.stage.home_of(uid).origin
	var goal := d.stage.home_of(target).origin if d.stage.figure(target) != null \
		and not d.stage.rooted(uid) else home
	var tw := f.create_tween()
	if gesture in ["melee", "estoc", "charge_longue", "bond", "tir", "fantome"]:
		d._contacts[uid] = tw
	match gesture:
		"melee", "estoc", "charge_longue":
			var reach := {"melee": 0.62, "estoc": 0.72, "charge_longue": 0.84}[gesture] as float
			var t := {"melee": 0.28, "estoc": 0.2, "charge_longue": 0.4}[gesture] as float
			var wind := d._windup(tw, d._attack_clip(f, uid), t)
			tw.tween_property(f, "position", home.lerp(goal, reach), t / d.speed) \
				.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			return t + wind
		"bond":
			var wind := d._windup(tw, d._attack_clip(f, uid), 0.42)
			tw.tween_method(_hop.bind(f, home, home.lerp(goal, 0.62)), 0.0, 1.0, 0.42 / d.speed)
			return 0.42 + wind
		"tir":
			var marker := d._motion_clip(uid, "tir", true)
			if marker < 0.0:
				marker = d.stage.play_clip(uid, "tir")
			var wind := d._windup(tw, marker, 0.1)
			tw.tween_property(f, "position", home + (home - goal).normalized() * 0.22, 0.1 / d.speed)
			return 0.1 + wind
		"incantation":
			var own := d._motion_clip(uid, "incantation", true)
			var impact := maxf(own if own >= 0.0 else d.stage.play_clip(uid, "incantation"), 0.2)
			var contact := f.create_tween()
			contact.tween_interval(impact / d.speed)
			d._contacts[uid] = contact
			if own >= 0.0:
				tw.kill()
			else:
				tw.tween_interval(impact / d.speed)
			return impact
		"soi", "cri":
			var own := d._motion_clip(uid, gesture, true) if hold <= 0.0 else -1.0
			if own >= 0.0:
				tw.kill()
				var marker := f.create_tween()
				marker.tween_interval(own / d.speed)
				d._contacts[uid] = marker
				return own
			if not d.stage is BattleStage2D:
				tw.tween_interval(maxf(hold, 0.12) / d.speed)
				return 0.12
			if gesture == "cri":
				tw.tween_property(f, "position", home.lerp(goal, 0.08), 0.12 / d.speed)
			tw.parallel().tween_property(f, "scale", Vector3.ONE * 1.09, 0.12 / d.speed) \
				.set_ease(Tween.EASE_OUT)
			tw.tween_property(f, "scale", Vector3.ONE, 0.18 / d.speed)
			return 0.12
		"fantome":
			var wind := d._windup(tw, d._attack_clip(f, uid), 0.2)
			tw.tween_property(f, "scale", Vector3(0.05, 1.2, 0.05), 0.1 / d.speed)
			tw.tween_callback(func() -> void: f.position = home.lerp(goal, 0.7))
			tw.tween_property(f, "scale", Vector3.ONE, 0.1 / d.speed)
			return 0.2 + wind
	return 0.0


## Prédit le même contact que play, sans lancer de clip ni modifier un corps.
static func contact_time(d: BattleDirector, uid: String, gesture: String) -> float:
	var fallback := float({"melee": 0.28, "estoc": 0.2, "charge_longue": 0.4, "bond": 0.42,
		"tir": 0.1, "soi": 0.12, "cri": 0.12, "fantome": 0.2, "incantation": 0.2}.get(gesture, 0.0))
	return maxf(fallback, d._strike_impact(uid, gesture))


static func _hop(k: float, f: Node3D, from: Vector3, to: Vector3) -> void:
	if is_instance_valid(f):
		f.position = from.lerp(to, k) + Vector3.UP * 0.9 * sin(PI * k)

