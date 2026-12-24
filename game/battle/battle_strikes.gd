class_name BattleStrikes
extends RefCounted
## Les gestes de frappe du [BattleDirector] : clip joué par le combattant, instant de l'impact
## d'un geste et anticipation lisible d'un coup. Découpé du directeur, qui garde des renvois
## (`_attack_clip`, `_strike_impact`, `_motion_clip`, `_readable_windup`) pour ses appelants.


static func readable_windup(d: BattleDirector, actor: String, target: String, lead: float) -> void:
	if PaintedLanceMotion2D.tell(d.stage, actor, d._motion_id):
		await PartitionPlay.wait_span(d.stage, lead)
		return
	var f := d.stage.figure(actor)
	var home := d.stage.home_of(actor).origin
	var goal := d.stage.home_of(target).origin if d.stage.figure(target) != null and not d.stage.rooted(actor) else home
	if not d.battle.find(actor).is_ally():
		if not BattleWeaponTell3D.show(d.stage, actor, lead): d.stage.flare(actor)
		BattleThreatRing.show(d.stage, d.impact_targets if not d.impact_targets.is_empty() else [target], lead)
	var feet := BattleFootwork.of(f) if not d.stage is BattleStage2D else null
	var from := f.position if feet != null else home
	var reach := float(BattleMotions.data().appuis.retrait_annonce_m) if feet != null else 0.35
	var back := from + (from - goal).normalized() * reach if not goal.is_equal_approx(from) else from
	var tw := f.create_tween()
	if feet != null:
		feet.begin(back - from, d._height(actor), true)
		tw.tween_method(BattleMotionTravel._step.bind(f, from, back, 0.0, 0.0), 0.0, 1.0, lead)
	else:
		tw.tween_property(f, "position", back, lead).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	await tw.finished


## Geste de frappe : clip de l'arme du combattant ([CombatClips]), sinon la frappe commune ;
## une bête joue son attaque. Rend le temps (s, ×1) jusqu'à l'impact du clip, -1 sans clip.
static func attack_clip(d: BattleDirector, f: Node3D, uid: String = "") -> float:
	var own := motion_clip(d, uid, d._motion_gesture, true)
	if own >= 0.0:
		return own
	var c := d.battle.find(uid) if not uid.is_empty() else null
	var impact := d.stage.play_clip(uid, "frappe_" + c.weapon) if c != null else -1.0
	if impact < 0.0 and c != null:
		impact = d.stage.play_clip(uid, "frappe")
	if impact < 0.0:
		for child in f.get_children():
			if child is CharacterModel:
				(child as CharacterModel).play_once("attack")
	return impact


## Instant d'impact (s, ×1) du clip que [method _gesture] jouera pour [param gesture], ou -1.
static func strike_impact(d: BattleDirector, uid: String, gesture: String) -> float:
	var own := motion_clip(d, uid, gesture, false)
	if own >= 0.0:
		return own
	if gesture in ["tir", "incantation"]:
		return d.stage.clip_impact(uid, gesture)
	if not gesture in ["melee", "estoc", "charge_longue", "bond"]:
		return -1.0
	var c := d.battle.find(uid)
	var impact := d.stage.clip_impact(uid, "frappe_" + c.weapon) if c != null else -1.0
	return impact if impact >= 0.0 else d.stage.clip_impact(uid, "frappe")


## Clip du mouvement du combat en cours ([member BattleDirector._motion_id]) : joué si [param play],
## sinon seulement l'instant d'impact ; -1 sans mouvement.
static func motion_clip(d: BattleDirector, uid: String, gesture: String, play: bool) -> float:
	var actor := d.battle.find(uid)
	if d._motion_id.is_empty() or actor == null:
		return -1.0
	if AdultMasseDuel3D.applies(d, uid):
		return AdultMasseDuel3D.play(d, uid) if play else AdultMasseDuel3D.marker(d._motion_id)
	if AdultSabreDuel3D.applies(d, uid):
		return AdultSabreDuel3D.play(d, uid) if play else AdultSabreDuel3D.marker(d._motion_beat)
	if SpearProjection3D.applies(d, uid, d._motion_id):
		return SpearProjection3D.play(d, uid) if play else SpearProjection3D.marker(d._motion_id)
	if AdultSpearDuel3D.attacks(d, uid, gesture):
		return AdultSpearDuel3D.play(d, uid) if play else AdultSpearAttacks3D.marker(d._motion_id)
	var usage := BattleMotions.usage(d._motion_id, actor.weapon, gesture, d._motion_beat)
	return d.stage.play_clip(uid, usage) if play else d.stage.clip_impact(uid, usage)
