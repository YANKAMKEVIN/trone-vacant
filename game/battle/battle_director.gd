class_name BattleDirector
extends RefCounted
## Joue une action de combat selon son plan ([BattleStaging]) : caméra, anticipation, geste du
## corps, trajet, impact (effets, son, vibration) puis retour. Les attaques liées jouent leur
## cinématique, temps par temps (2 s au plus). Les conséquences (chiffres, chutes, effets) sont
## montrées par [param show], appelé une fois, au premier impact.
##
## Esquive et parade (autre fil) : juste avant chaque impact d'une action, [signal impact_ahead]
## donne le temps réel qui reste ; si [member impact_gate] est fourni, l'impact l'attend.

## Un impact arrive dans [param seconds] secondes réelles (vitesse du combat comptée).
signal impact_ahead(attacker_uid: String, target_uids: Array, seconds: float)
## Contact visuel/sonore réel, indépendant du délai de jugement et du bilan des dégâts.
signal impact_reached(attacker_uid: String, target_uids: Array, beat: int, at_us: int)
## Actualise le cercle aux transitions physiques, sans effacer le premier toucher.
signal impact_retimed(seconds: float)

## Facultatif : `func(attacker_uid: String, target_uids: Array) -> void` (peut contenir des
## await), attendu juste avant l'impact. Fournie, elle allonge aussi l'élan pour qu'on puisse
## lire le coup (`defense.json` → `anticipation_s`) : l'attaquant recule et brille.
var impact_gate: Callable
## Cibles annoncées par [signal impact_ahead] si elles diffèrent de celles de l'action (les
## alliés visés seulement, pour la fenêtre d'esquive).
var impact_targets: Array = []
## Coup ennemi en plusieurs temps ([PartitionPlay]), posé par [DefenseTurn] le temps d'une action.
var partition: PartitionPlay
var stage: BattleStage
var battle: Battle
var staging: BattleStaging
var fx: BattleFx
var cam: BattleCamera
var speed: float = 1.0
## Attente d'élan du dernier geste ([method _windup]), en secondes ×1.
var _wound: float = 0.0


func _init(stage_: BattleStage, battle_: Battle, staging_: BattleStaging = null) -> void:
	stage = stage_
	battle = battle_
	staging = staging_ if staging_ != null else BattleStaging.shared()
	fx = stage.fx
	speed = stage.speed
	cam = BattleCamera.new(stage.camera, staging)
	cam.speed = speed
	cam.reduced_motion = stage.reduced_motion


## Plan de l'action [param e] (événement `action`).
func plan_of(e: Dictionary) -> Dictionary:
	var actor := battle.find(String(e["uid"]))
	var id := String(e.get("technique", ""))
	var tech := battle.catalog.technique(id)
	return staging.plan_for(id, tech, actor.weapon if actor != null else "",
		actor.imprint if actor != null else "")


## Joue l'action [param e] ; [param group] : ses conséquences ; [param show] les affiche.
func play(e: Dictionary, group: Array[Dictionary], show: Callable) -> void:
	speed = stage.speed
	fx.speed = speed
	cam.speed = speed
	var plan := plan_of(e)
	var actor := String(e["uid"])
	var targets: Array[String] = []
	for uid: Variant in e.get("cibles", []):
		if stage.figure(String(uid)) != null:
			targets.append(String(uid))
	if stage.figure(actor) == null:
		show.call()
		return
	if plan.has("temps"):
		await _cinematic(plan, actor, _partner(group), targets, show)
	else:
		await _action(plan, actor, targets, show)
	cam.back()


func _action(plan: Dictionary, actor: String, targets: Array[String], show: Callable) -> void:
	var color := Color(String(plan["couleur"]))
	var first := targets[0] if not targets.is_empty() else actor
	var gesture := String(plan["geste"])
	var close_in := gesture in ["melee", "estoc", "charge_longue", "bond"] and first != actor
	if not close_in:
		cam.aim(String(plan["camera"]), _focus(gesture, actor, first), _feet(actor))
	_sound(String(plan["son_lancer"]))
	for kind: String in plan["lancer"]:
		fx.spawn(kind, _feet(actor), color, _height(actor))
	var windup := float(plan["anticipation"])
	var path := String(plan["trajet"])
	var travel_s := 0.0 if path == "" else (0.18 if path == "fleche" else 0.32)
	var reach := {"melee": 0.28, "estoc": 0.2, "charge_longue": 0.4, "bond": 0.42, "tir": 0.1, "soi": 0.12,
		"cri": 0.12, "fantome": 0.2}.get(gesture, 0.0) as float
	# L'élan du clip ([method _windup]) allonge le chemin jusqu'à l'impact : la fenêtre de défense
	# doit le savoir, sinon son cercle se pose avant le coup.
	reach = maxf(reach, _strike_impact(actor, gesture))
	var lead := _read_lead(actor) if impact_gate.is_valid() else 0.0
	var feints := partition.feints_before(0) if partition != null else 0.0
	impact_ahead.emit(actor, impact_targets if not impact_targets.is_empty() else targets,
		lead + (windup + reach + travel_s + feints) / speed)
	if lead > 0.0:
		await _readable_windup(actor, first, lead)
	if windup > 0.0:
		_gesture(actor, "incantation" if gesture in ["incantation", "tir"] else "soi", first, windup)
		await _wait(windup)
	if partition != null:
		await partition.play_feints(actor, 0)
		partition.focus_before(reach + travel_s)
	var approach := _gesture(actor, gesture, first)
	if close_in:
		# L'élan du clip se lit dans le plan du tour ; la caméra suit quand le corps s'élance.
		if _wound > 0.0:
			await _wait(_wound)
			approach -= _wound
		if partition != null and not battle.find(actor).is_ally():
			# Tour ennemi défendable : la caméra se met derrière les défenseurs, face à l'attaquant.
			cam.turn_to(stage.turn_frame(first, battle))
		else:
			cam.aim(String(plan["camera"]), _focus(gesture, actor, first), _feet(actor))
	impact_retimed.emit((approach + travel_s) / speed)
	if approach > 0.0:
		await _wait(approach)
	if path != "":
		impact_retimed.emit(travel_s / speed)
		for i in range(1, targets.size()):
			fx.travel(path, _chest(actor), _chest(targets[i]), color, travel_s)
		await fx.travel(path, _chest(actor), _chest(first), color, travel_s)
	if impact_gate.is_valid():
		BattleContact.reach(0, self, plan, actor, targets)
		if partition != null:
			partition.strike_fx(targets, 0)
		await impact_gate.call(actor, targets)
		if partition != null:
			partition.release()
			await partition.play_rest(actor, targets, BattleContact.reach.bind(self, plan, actor, targets))
	if impact_gate.is_valid():
		show.call()
	else:
		await BattleContact.play(self, plan, actor, targets, show)
	await _wait(float(BattleSettings.presentation().get("arret_impact", 0.07)))
	_return(actor)


## Point visé par la caméra : la cible, ou, pour un corps à corps, le milieu entre le lanceur et
## sa cible, pour que l'élan du clip se lise avant le coup (lot A2).
func _focus(gesture: String, actor: String, first: String) -> Vector3:
	if first == actor:
		return _feet(actor)
	if gesture in ["melee", "estoc", "charge_longue", "bond"]:
		return _chest(actor).lerp(_chest(first), 0.45)
	return _chest(first)


func _zone(kinds: Array, targets: Array[String], color: Color) -> void:
	for kind: String in kinds:
		if kind in ["chaine", "arc_electrique"]:
			var points: Array[Vector3] = []
			for uid in targets:
				points.append(_chest(uid))
			fx.link(kind, points, color)
		elif not targets.is_empty():
			fx.spawn(kind, _center(targets), color)


## Cinématique d'une attaque liée : chaque temps à son instant, l'affichage au temps « impact ».
func _cinematic(plan: Dictionary, actor: String, partner: String, targets: Array[String],
		show: Callable) -> void:
	var color := Color(String(plan["couleur"]))
	var beats: Array = (plan["temps"] as Array).duplicate()
	beats.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.a) < float(b.a))
	await PartitionPlay.announce_linked(self, beats, actor, targets)
	var now := 0.0
	var shown := false
	for i in beats.size():
		var beat: Dictionary = beats[i]
		if float(beat.a) > now:
			await _wait(float(beat.a) - now)
			now = float(beat.a)
		if not shown:
			PartitionPlay.retime_linked(self, beats, now)
		var who := _who(String(beat.get("qui", "acteur")), actor, partner, targets)
		if beat.has("camera"):
			_beat_camera(String(beat.camera), actor, partner, targets)
		if beat.has("geste"):
			_gesture(who[0] if not who.is_empty() else actor, String(beat.geste), targets[0] if not targets.is_empty() else actor)
		if beat.has("trajet") and not targets.is_empty():
			fx.travel(String(beat.trajet), _chest(actor), _center(targets) + Vector3.UP * 0.6, color, 0.42)
		_sound(String(beat.get("son", "")))
		for kind: String in beat.get("fx", []):
			if String(beat.get("qui", "")) == "centre" or kind in ["chaine", "arc_electrique"]:
				_zone([kind], who if who.size() > 1 else targets, color)
			else:
				for uid in who:
					fx.spawn(kind, _feet(uid), color, _height(uid), _chest(actor), 1.4)
		_vibrate(String(beat.get("vibration", "")), color)
		if beat.get("impact", false) and not shown:
			BattleContact.mark(self, actor, targets, 0)
			if impact_gate.is_valid():
				await impact_gate.call(actor, targets)
			shown = true
			show.call()
	if not shown:
		show.call()
	await _wait(0.3)
	_return(actor)
	if partner != "":
		_return(partner)


## Plan d'un temps de cinématique : chaque plan regarde ce qu'il nomme (le duo, la cible, la
## zone des cibles, l'équipe), quel que soit celui qui joue le temps.
func _beat_camera(shot: String, actor: String, partner: String, targets: Array[String]) -> void:
	match shot:
		"large":
			cam.back()
		"duo":
			var other := partner if partner != "" else actor
			cam.aim(shot, (_chest(actor) + _chest(other)) * 0.5, _feet(actor))
		"equipe":
			cam.aim(shot, _center(_who("equipe", actor, partner, targets)) + Vector3.UP * 0.8, _feet(actor))
		"cible":
			cam.aim(shot, _chest(targets[0]) if not targets.is_empty() else _chest(actor), _feet(actor))
		_:
			cam.aim(shot, _center(targets) + Vector3.UP * 0.6 if not targets.is_empty() else _chest(actor), _feet(actor))


func _who(kind: String, actor: String, partner: String, targets: Array[String]) -> Array[String]:
	match kind:
		"partenaire":
			return [partner] as Array[String] if partner != "" else [actor] as Array[String]
		"cibles", "centre":
			return targets
		"equipe":
			var team: Array[String] = []
			for c in battle.side_of(battle.find(actor).side):
				if c.active and stage.figure(c.uid) != null and stage.figure(c.uid).visible:
					team.append(c.uid)
			return team
	return [actor] as Array[String]


## Geste du corps de [param uid] vers [param target] ; rend sa durée jusqu'à l'impact (vitesse
## ×1). Le retour à sa place se fait dans [method _return].
func _gesture(uid: String, gesture: String, target: String, hold: float = 0.0) -> float:
	_wound = 0.0
	var f := stage.figure(uid)
	if f == null:
		return 0.0
	var home := stage.home_of(uid).origin
	var goal := stage.home_of(target).origin if stage.figure(target) != null and not stage.rooted(uid) else home
	var tw := f.create_tween()
	match gesture:
		"melee", "estoc", "charge_longue":
			var reach := {"melee": 0.62, "estoc": 0.72, "charge_longue": 0.84}[gesture] as float
			var t := {"melee": 0.28, "estoc": 0.2, "charge_longue": 0.4}[gesture] as float
			var wind := _windup(tw, _attack_clip(f, uid), t)
			tw.tween_property(f, "position", home.lerp(goal, reach), t / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			return t + wind
		"bond":
			var wind := _windup(tw, _attack_clip(f, uid), 0.42)
			tw.tween_method(_hop.bind(f, home, home.lerp(goal, 0.62)), 0.0, 1.0, 0.42 / speed)
			return 0.42 + wind
		"tir":
			var wind := _windup(tw, stage.play_clip(uid, "tir"), 0.1)
			tw.tween_property(f, "position", home + (home - goal).normalized() * 0.22, 0.1 / speed)
			return 0.1 + wind
		"incantation":
			stage.play_clip(uid, "incantation")
			tw.tween_property(f, "position", home + Vector3.UP * 0.14, 0.2 / speed).set_ease(Tween.EASE_OUT)
			tw.parallel().tween_property(f, "scale", Vector3.ONE * 1.05, 0.2 / speed)
			tw.tween_interval(maxf(hold - 0.2, 0.05) / speed)
			tw.tween_property(f, "scale", Vector3.ONE, 0.15 / speed)
			return 0.0
		"soi", "cri":
			if gesture == "cri":
				tw.tween_property(f, "position", home.lerp(goal, 0.08), 0.12 / speed)
			tw.parallel().tween_property(f, "scale", Vector3.ONE * 1.09, 0.12 / speed).set_ease(Tween.EASE_OUT)
			tw.tween_property(f, "scale", Vector3.ONE, 0.18 / speed)
			return 0.12
		"fantome":
			tw.tween_property(f, "scale", Vector3(0.05, 1.2, 0.05), 0.1 / speed)
			tw.tween_callback(func() -> void: f.position = home.lerp(goal, 0.7))
			tw.tween_property(f, "scale", Vector3.ONE, 0.1 / speed)
			return 0.2
	return 0.0


## Élan d'un coup qu'on peut esquiver ou parer, en secondes réelles (au moins
## `anticipation_min_s`, même en ×2) ; le mode histoire l'allonge pour un coup ennemi
## ([method BattleDifficulty.read_lead]).
func _read_lead(actor: String = "") -> float:
	var spec := BattleDefense.data()
	var who := battle.find(actor) if battle != null and not actor.is_empty() else null
	var level := battle.difficulty if who != null and who.side == Combatant.ENEMY else BattleDifficulty.NORMAL
	return BattleDifficulty.read_lead(level, float(spec.get("anticipation_s", 0.6)),
		float(spec.get("anticipation_min_s", 0.45)), speed)


## L'attaquant recule et brille pendant [param lead] secondes réelles : le coup se lit.
func _readable_windup(actor: String, target: String, lead: float) -> void:
	var f := stage.figure(actor)
	var home := stage.home_of(actor).origin
	var goal := stage.home_of(target).origin if stage.figure(target) != null and not stage.rooted(actor) else home
	if not battle.find(actor).is_ally():
		stage.flare(actor)
	var back := home + (home - goal).normalized() * 0.35 if not goal.is_equal_approx(home) else home
	var tw := f.create_tween()
	tw.tween_property(f, "position", back, lead).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished


func _hop(k: float, f: Node3D, from: Vector3, to: Vector3) -> void:
	if is_instance_valid(f):
		f.position = from.lerp(to, k) + Vector3.UP * 0.9 * sin(PI * k)


func _return(uid: String) -> void:
	var f := stage.figure(uid)
	if f == null or not f.is_inside_tree():
		return
	var tw := f.create_tween()
	tw.tween_property(f, "position", stage.home_of(uid).origin, 0.32 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Geste de frappe : clip de l'arme du combattant ([CombatClips]), sinon la frappe commune ;
## une bête joue son attaque. Rend le temps (s, ×1) jusqu'à l'impact du clip, -1 sans clip.
func _attack_clip(f: Node3D, uid: String = "") -> float:
	var c := battle.find(uid) if not uid.is_empty() else null
	var impact := stage.play_clip(uid, "frappe_" + c.weapon) if c != null else -1.0
	if impact < 0.0 and c != null:
		impact = stage.play_clip(uid, "frappe")
	if impact < 0.0:
		for child in f.get_children():
			if child is CharacterModel:
				(child as CharacterModel).play_once("attack")
	return impact


## Instant d'impact (s, ×1) du clip que [method _gesture] jouera pour [param gesture], ou -1.
func _strike_impact(uid: String, gesture: String) -> float:
	if gesture == "tir":
		return stage.clip_impact(uid, "tir")
	if not gesture in ["melee", "estoc", "charge_longue", "bond"]:
		return -1.0
	var c := battle.find(uid)
	var impact := stage.clip_impact(uid, "frappe_" + c.weapon) if c != null else -1.0
	return impact if impact >= 0.0 else stage.clip_impact(uid, "frappe")


## Anticipation : le corps reste sur place tant que le clip prépare son coup ([param impact] s),
## puis fond sur la cible en [param travel] s pour toucher à l'impact. Rend l'attente ajoutée (×1).
func _windup(tw: Tween, impact: float, travel: float) -> float:
	var wait := maxf(0.0, impact - travel)
	_wound = wait
	if wait > 0.0:
		tw.tween_interval(wait / speed)
	return wait


func _partner(group: Array[Dictionary]) -> String:
	for g in group:
		if String(g.get("type", "")) == "liee":
			return String(g.get("uid", ""))
	return ""


func _feet(uid: String) -> Vector3:
	var f := stage.figure(uid)
	return f.position if f != null else Vector3.ZERO


func _chest(uid: String) -> Vector3:
	return _feet(uid) + Vector3.UP * _height(uid) * 0.6


func _height(uid: String) -> float:
	var f := stage.figure(uid)
	return float(f.get_meta("taille", 1.6)) if f != null else 1.6


func _center(uids: Array[String]) -> Vector3:
	var sum := Vector3.ZERO
	for uid in uids:
		sum += _feet(uid)
	return sum / maxf(uids.size(), 1)


func _sound(id: String) -> void:
	if id != "":
		Audio.play_sound(id)


func _vibrate(id: String, color: Color = Color.WHITE) -> void:
	if id != "":
		UiStyle.vibrate(id)
		fx.screen_flash(color, 0.28 if id == "attaque_liee" else 0.14)


func _wait(seconds: float) -> void:
	await PartitionPlay.wait_span(stage, seconds / speed)
