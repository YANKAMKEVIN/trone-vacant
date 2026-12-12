class_name AttackTurn
extends RefCounted
## L'action choisie ne se résout qu'après ses timings ; le directeur joue gestes et caméra.

var scene: BattleScene


func _init(target: BattleScene) -> void:
	scene = target


func play(action: BattleAction) -> bool:
	if scene.autoplay or scene.defense_mode == "auto" or not BattleTiming.eligible(scene.battle, action):
		return false
	if not scene.battle.rules.check(action).is_empty():
		return false
	var intent := BattleDefense.preview(scene.battle, action)
	var tech := scene.battle.resolver.technique_for(scene.battle.find(action.actor), action.id)
	var count := BattleTiming.hits(tech)
	var view := scene.attack_view
	view.window_scale = float(BattleDefense.mode(scene.defense_mode).get("echelle", 1.0))
	var state := {"grades": [] as Array[String], "events": [] as Array[Dictionary]}
	var director := scene.director
	var on_ahead := func(_a: String, _t: Array, seconds: float) -> void:
		view.open(seconds, (state.grades as Array).size() + 1, count)
	director.impact_ahead.connect(on_ahead)
	director.impact_retimed.connect(view.retime)
	director.impact_gate = func(_a: String, _t: Array) -> void:
		var grade := await view.resolve()
		(state.grades as Array).append(grade)
		scene.hud.float_text(action.actor, ReactionFeedback.word(view.last_result) if grade == "rate"
			else BattleTiming.text(grade), "critique" if grade == "parfait" else "mot")
		if grade == "parfait":
			scene.stage.flare(action.actor)
			UiStyle.vibrate("parade_parfaite")
	if tech.get("categorie", "") != "liee":
		var part := PartitionPlay.new(director, action.id)
		part.groups.clear()
		for k in count:
			part.groups.append({"feintes": 0, "genre": "coup"})
		director.partition = part
	var group: Array[Dictionary] = []
	var partner := scene.battle.rules.partner_for(scene.battle.find(action.actor), tech) \
		if tech.get("categorie", "") == "liee" else null
	if partner != null:
		group.append({"type": "liee", "uid": partner.uid})
	scene.hud.hide_actions()
	scene.hud.reaction(true)
	scene.hud.banner(str(intent.nom).to_upper(), "OR", 0.5)
	await director.play(intent, group, func() -> void:
		action.timing = ",".join(state.grades as Array)
		var events := scene.battle.perform(action)
		state.events = events
		scene.show_impact(events, false))
	scene.hud.reaction(false)
	director.impact_gate = Callable()
	director.partition = null
	director.impact_ahead.disconnect(on_ahead)
	director.impact_retimed.disconnect(view.retime)
	var events: Array[Dictionary] = state.events
	if not events.is_empty() and events[0]["type"] == "refus":
		scene.hud.float_text(action.actor, str(events[0]["raison"]), "mot")
		return true
	await scene.play_events(events.slice(scene.first_group_end(events)))
	return true
