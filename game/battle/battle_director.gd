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
## Tweens de contact des corps, possédés par la scène et attendus avant les effets.
var _contacts: Dictionary = {}
var _motion_id: String = ""
var _motion_beat: int = 0
var _motion_gesture: String = "melee"
var _motion_plan: Dictionary = {}


func _init(stage_: BattleStage, battle_: Battle, staging_: BattleStaging = null) -> void:
	stage = stage_
	battle = battle_
	staging = staging_ if staging_ != null else BattleStaging.shared()
	fx = stage.fx
	speed = stage.speed
	cam = BattleCamera.new(stage.camera, staging)
	cam.clear = stage.clear_of_walls
	cam.speed = speed
	cam.reduced_motion = stage.reduced_motion


## Plan de l'action [param e] (événement `action`).
func plan_of(e: Dictionary) -> Dictionary:
	var actor := battle.find(String(e["uid"]))
	var id := String(e.get("technique", ""))
	var tech := battle.catalog.technique(id)
	var plan := staging.plan_for(id, tech, actor.weapon if actor != null else "",
		actor.imprint if actor != null else "")
	if id == "frapper_sabre" and AdultSabreDuel3D.matches(stage, battle, String(e["uid"])):
		plan.camera = "sabre_croise"
		plan.impact = ["contact_lance"]
		plan.zone = []
	plan = AdultMasseDuel3D.plan(self, String(e["uid"]), id, plan)
	return SpearProjection3D.plan(self, String(e["uid"]), id, plan)


## Joue l'action [param e] ; [param group] : ses conséquences ; [param show] les affiche.
func play(e: Dictionary, group: Array[Dictionary], show: Callable) -> void:
	speed = stage.speed
	fx.speed = speed
	cam.speed = speed
	_contacts.clear()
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
	await AdultSpearDuel3D.settle_defense_camera(self, actor)
	cam.back()


func _action(plan: Dictionary, actor: String, targets: Array[String], show: Callable) -> void:
	BattleMotionWarm.action(self, plan, actor, "", targets)
	await BattleApproach.warmed(stage)
	_motion_id = String(plan.get("technique", ""))
	_motion_beat = 0
	plan = AuthoredDuel3D.plan(self, plan, actor)
	plan = plan.duplicate(true)
	var storm := SpearStorm3D.create(self, plan, actor, targets)
	_motion_plan = plan
	var color := Color(String(plan["couleur"]))
	var first := targets[0] if not targets.is_empty() else actor
	var gesture := String(plan["geste"])
	var close_in := gesture in ["melee", "estoc", "charge_longue", "bond"] and first != actor
	if storm != null:
		await storm.charge()
	await BattleApproach.close(self, actor, first, gesture)
	if not close_in:
		cam.aim(String(plan["camera"]), SpearProjection3D.focus(self, actor, targets,
			_focus(gesture, actor, first)), _feet(actor))
	_sound(String(plan["son_lancer"]))
	for kind: String in plan["lancer"]:
		if kind == "flammes_main" and stage is BattleStage2D and (stage as BattleStage2D).has_flame(actor):
			continue  # sa torche peinte brûle déjà : pas de seconde flamme sur le corps
		fx.spawn(kind, _feet(actor), color, _height(actor))
	var windup := float(plan["anticipation"])
	var path := String(plan["trajet"])
	var travel_base := 0.0 if path == "" else (0.18 if path == "fleche" else 0.32)
	var travel_s := BattleFx.travel_duration(path, travel_base)
	var reach := BattleGestures.contact_time(self, actor, gesture)
	var lead := _read_lead(actor) if impact_gate.is_valid() else 0.0
	var feints := partition.feints_before(0) if partition != null else 0.0
	impact_ahead.emit(actor, impact_targets if not impact_targets.is_empty() else targets,
		lead + (windup + reach + travel_s + feints) / speed)
	if lead > 0.0:
		await _readable_windup(actor, first, lead)
	if windup > 0.0:
		_gesture(actor, "soi", first, windup)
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
			cam.turn_to(AdultSpearDuel3D.defense_frame(stage, battle, first))
		else:
			cam.aim(String(plan["camera"]), _focus(gesture, actor, first), _feet(actor))
	impact_retimed.emit((approach + travel_s) / speed)
	await _wait_contact(actor, approach)
	if path != "":
		BattleEquipment.release(stage.figure(actor), path)
		impact_retimed.emit(travel_s / speed)
		for i in range(1, targets.size()):
			fx.travel(path, BattleEmission.origin(self, actor), _chest(targets[i]), color, travel_base)
		await fx.travel(path, BattleEmission.origin(self, actor), _chest(first), color, travel_base)
	if impact_gate.is_valid():
		BattleContact.reach(0, self, plan, actor, targets)
		if partition != null:
			partition.strike_fx(targets, 0)
		await impact_gate.call(actor, targets)
		if partition != null:
			partition.release()
			await partition.play_rest(actor, targets, BattleContact.reach.bind(self, plan, actor, targets))
			if battle.find(actor).is_ally():
				for k in range(partition.groups.size(), int(plan.coups)):
					await BattleFollow.play(self, actor, targets, k)
					BattleContact.reach(k, self, plan, actor, targets)
	if impact_gate.is_valid():
		show.call()
	else:
		await BattleContact.play(self, plan, actor, targets, show)
	await _wait(float(BattleSettings.presentation().get("arret_impact", 0.07)))
	if not await AuthoredCombat3D.finish(self, actor) or not await AdultSpearDuel3D.finish(self, actor):
		if storm != null: storm.queue_free()
		return
	if storm != null:
		if not battle.find(actor).is_up():
			storm.queue_free()
			return
		await storm.recover()
	_return(actor)
	await BattleApproach.wait_return(self, actor)
	if storm != null: storm.finish()


## Le plan garde le porteur et sa cible dans la lecture de l’action.
## BattleCamera ajoute la hauteur du regard : le foyer est donc donné au sol.
func _focus(gesture: String, actor: String, first: String) -> Vector3:
	if first == actor:
		return _feet(actor)
	if gesture in ["melee", "estoc", "charge_longue", "bond", "incantation", "tir"]:
		return _feet(actor).lerp(_feet(first), 0.45)
	return _feet(first)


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
	await LinkedPlay.play(self, plan, actor, partner, targets, show)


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
	_motion_gesture = gesture
	return BattleGestures.play(self, uid, gesture, target, hold)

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
	if PaintedLanceMotion2D.tell(stage, actor, _motion_id):
		await PartitionPlay.wait_span(stage, lead)
		return
	var f := stage.figure(actor)
	var home := stage.home_of(actor).origin
	var goal := stage.home_of(target).origin if stage.figure(target) != null and not stage.rooted(actor) else home
	if not battle.find(actor).is_ally():
		if not BattleWeaponTell3D.show(stage, actor, lead): stage.flare(actor)
	var feet := BattleFootwork.of(f) if not stage is BattleStage2D else null
	var from := f.position if feet != null else home
	var reach := float(BattleMotions.data().appuis.retrait_annonce_m) if feet != null else 0.35
	var back := from + (from - goal).normalized() * reach if not goal.is_equal_approx(from) else from
	var tw := f.create_tween()
	if feet != null:
		feet.begin(back - from, _height(actor), true)
		tw.tween_method(BattleMotionTravel._step.bind(f, from, back, 0.0, 0.0), 0.0, 1.0, lead)
	else:
		tw.tween_property(f, "position", back, lead).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished


func _return(uid: String) -> void:
	BattleEquipment.show_held(stage.figure(uid), true)
	var f := stage.figure(uid)
	if f == null or not f.is_inside_tree():
		return
	if SpearDuel2D.retreat(self, uid) or BattleMotionTravel.retreat(self, uid):
		return
	var tw := f.create_tween()
	f.set_meta("retour_combat", tw)
	tw.tween_property(f, "position", stage.home_of(uid).origin, 0.32 / speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## Geste de frappe : clip de l'arme du combattant ([CombatClips]), sinon la frappe commune ;
## une bête joue son attaque. Rend le temps (s, ×1) jusqu'à l'impact du clip, -1 sans clip.
func _attack_clip(f: Node3D, uid: String = "") -> float:
	var own := _motion_clip(uid, _motion_gesture, true)
	if own >= 0.0:
		return own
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
	var own := _motion_clip(uid, gesture, false)
	if own >= 0.0:
		return own
	if gesture in ["tir", "incantation"]:
		return stage.clip_impact(uid, gesture)
	if not gesture in ["melee", "estoc", "charge_longue", "bond"]:
		return -1.0
	var c := battle.find(uid)
	var impact := stage.clip_impact(uid, "frappe_" + c.weapon) if c != null else -1.0
	return impact if impact >= 0.0 else stage.clip_impact(uid, "frappe")


func _motion_clip(uid: String, gesture: String, play: bool) -> float:
	var actor := battle.find(uid)
	if _motion_id.is_empty() or actor == null:
		return -1.0
	if AdultMasseDuel3D.applies(self, uid):
		return AdultMasseDuel3D.play(self, uid) if play else AdultMasseDuel3D.marker(_motion_id)
	if AdultSabreDuel3D.applies(self, uid):
		return AdultSabreDuel3D.play(self, uid) if play else AdultSabreDuel3D.marker(_motion_beat)
	if SpearProjection3D.applies(self, uid, _motion_id):
		return SpearProjection3D.play(self, uid) if play else SpearProjection3D.marker(_motion_id)
	if AdultSpearDuel3D.attacks(self, uid, gesture):
		return AdultSpearDuel3D.play(self, uid) if play else AdultSpearAttacks3D.marker(_motion_id)
	var usage := BattleMotions.usage(_motion_id, actor.weapon, gesture, _motion_beat)
	return stage.play_clip(uid, usage) if play else stage.clip_impact(uid, usage)


## Anticipation : le corps reste sur place tant que le clip prépare son coup ([param impact] s),
## puis fond sur la cible en [param travel] s pour toucher à l'impact. Rend l'attente ajoutée (×1).
func _windup(tw: Tween, impact: float, travel: float) -> float:
	var wait := maxf(0.0, impact - travel)
	_wound = wait
	if wait > 0.0:
		tw.tween_interval(wait / speed)
	return wait


## Une attente nominale peut finir une image avant le tween du corps sous charge.
func _wait_contact(uid: String, fallback: float = 0.0) -> void:
	var contact := _contacts.get(uid) as Tween
	if contact != null and contact.is_valid() and contact.is_running():
		await contact.finished
	elif contact == null and fallback > 0.0:
		await _wait(fallback)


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
