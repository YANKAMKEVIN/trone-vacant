class_name BattleContact
extends RefCounted
## Effets et sons au contact visible, avant l'attente éventuelle d'un toucher tardif.


static func mark(d: BattleDirector, actor: String, targets: Array[String], beat: int) -> void:
	if d.stage is BattleStage2D:
		PaintedLanceMotion2D.contact(SpearDuel2D.sprite(d.stage, actor), d.speed)
		PaintedGuardReaction2D.prepare(d.stage, actor, targets, d._motion_id)
	AdultSpearReactions3D.mark(d, actor, targets)
	d.impact_reached.emit(actor, targets, beat, Time.get_ticks_usec())
	if d.impact_gate.is_valid() and d.battle.find(actor).is_ally():
		var wave := BattleHitStagger.delays(d.stage, actor, targets)
		for uid in targets:
			BattleHitStagger.play_hit(d.stage, uid, false, actor, float(wave.get(uid, 0.0)))
		# Chaque technique a son poids : secousse et arrêt d'image différents.
		var rhythm: Dictionary = ReactionFeedback.data().rythme
		var weight: Dictionary = (rhythm.poids as Dictionary).get(d._motion_id, rhythm.poids.defaut)
		d.stage.shake(float(rhythm.secousse_contact) * float(weight.secousse))
		d.stage.slow_motion(float(rhythm.arret_echelle), float(weight.arret_s))


static func reach(beat: int, d: BattleDirector, plan: Dictionary, actor: String,
		targets: Array[String]) -> void:
	var color := Color(String(plan.couleur))
	for uid in targets:
		if SpearDuel2D.impact(d, actor, uid) or SpearProjection3D.contact(d, actor, uid) \
				or AdultMasseDuel3D.contact_fx(d,plan,actor,uid) or AuthoredDuel3D.contact(d, actor, uid):
			continue
		for kind: String in plan.impact:
			d.fx.spawn(kind, SpearDuel2D.effect_feet(d, actor, uid), color, d._height(uid), d._chest(actor),
				float(plan.lumiere))
	var sound := String(plan.son_impact)
	if sound.is_empty() and d.impact_gate.is_valid():
		sound = String(ReactionFeedback.data().rythme.son_contact)
	d._sound(sound)
	if beat == 0:
		d._zone(plan.zone, targets, color)
		if SpearDuel2D.basic(d, actor):
			UiStyle.vibrate(String(plan.vibration))
		else:
			d._vibrate(String(plan.vibration), color)
	mark(d, actor, targets, beat)


## Sans timing actif : conserve les coups de la mise en scène et un seul bilan logique.
static func play(d: BattleDirector, plan: Dictionary, actor: String,
		targets: Array[String], show: Callable) -> void:
	for k in clampi(int(plan.coups), 1, 5):
		if k > 0:
			await BattleFollow.play(d, actor, targets, k)
		reach(k, d, plan, actor, targets)
		if k == 0:
			show.call()
		if k < clampi(int(plan.coups), 1, 5) - 1:
			await d._wait(float(ReactionFeedback.data().rythme.ecart_impacts_s))
