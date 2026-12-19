class_name BattleBurstTravel
extends RefCounted
## Bond court du duel : poussée, vol rasant et réception avant le geste offensif.
## Les bras gardent leur clip ; seuls la racine et les appuis sont déplacés.


static func applies(d: BattleDirector, uid: String) -> bool:
	if d.stage is BattleStage2D or d.stage.rooted(uid):
		return false
	if AdultSpearDuel3D.matches(d.stage, d.battle, uid) or AdultSabreDuel3D.matches(d.stage, d.battle, uid) \
			or AdultMasseDuel3D.matches(d.stage, d.battle, uid) or SpearStorm3D.matches(d, uid):
		return true
	if AuthoredDuel3D.guard_basic(d, uid):
		var model := AuthoredCombat3D.body(d.stage.figure(d.battle.side_of(Combatant.ALLY)[0].uid))
		return str(model.player.get_meta("figure_originale", "")) == "kame" \
			or AdultSpearDuel3D.matches(d.stage, d.battle) or AdultSabreDuel3D.matches(d.stage, d.battle) or AdultMasseDuel3D.matches(d.stage, d.battle)
	var gesture := BattleMotions.gesture(d._motion_id, d.battle.find(uid).weapon,
		d._motion_gesture, d._motion_beat)
	return d.battle.side_of(Combatant.ALLY).size() == 1 \
		and d.battle.side_of(Combatant.ENEMY).size() == 1 \
		and not AuthoredCombat3D.spec(d, uid, gesture).is_empty() \
		and BattleEquipment.skeleton_of(d.stage.figure(d.battle.side_of(Combatant.ENEMY)[0].uid)) != null


static func data() -> Dictionary:
	return BattleSettings.presentation().duel_lance.deplacement


static func start(d: BattleDirector, uid: String, to: Vector3, returning: bool = false) -> Tween:
	var figure := d.stage.figure(uid)
	var from := figure.position
	var feet := BattleFootwork.of(figure)
	var spec := data()
	var scale_ := d._height(uid) / 1.7
	feet.begin_burst(to - from, d._height(uid))
	var pace := float(spec.retour_m_s if returning else spec.aller_m_s)
	var duration := clampf(from.distance_to(to) / pace,
		float(spec.duree_min_s), float(spec.duree_max_s))
	var tw := figure.create_tween()
	figure.set_meta("trajet_combat", "bond_retrait" if returning else "bond_approche")
	tw.tween_method(_move.bind(figure, feet, from, to, scale_), 0.0, 1.0, duration / d.speed)
	tw.tween_callback(feet.release.bind(d.speed))
	return tw


## Courbe commune au bassin et aux pieds : pas de pied retenu au sol pendant le vol.
static func phases(k: float) -> Dictionary:
	if k <= 0.0 or k >= 1.0:
		return {"avance": 0.0 if k <= 0.0 else 1.0, "vol": 0.0, "hauteur": 0.0}
	var spec := data()
	var launch := float(spec.preparation_part)
	var landing := 1.0 - float(spec.reception_part)
	var flight := clampf((k - launch) / (landing - launch), 0.0, 1.0)
	var arc := sin(PI * flight)
	var crouch := sin(PI * k / launch) if k < launch else \
		sin(PI * (k - landing) / (1.0 - landing)) if k > landing else 0.0
	return {"avance": smoothstep(0.0, 1.0, flight), "vol": arc,
		"hauteur": float(spec.levee_m) * arc - float(spec.flexion_m) * crouch}


static func _move(k: float, figure: Node3D, feet: BattleFootwork,
		from: Vector3, to: Vector3, scale_: float) -> void:
	var phase := phases(k)
	figure.position = from.lerp(to, float(phase.avance)) + Vector3.UP * float(phase.hauteur) * scale_
	feet.progress = k
