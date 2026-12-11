class_name DefenseTurn
extends RefCounted
## Le coup d'un ennemi qu'on peut esquiver ou parer ([BattleDefense]), joué par [BattleScene] :
## l'aperçu de l'action (rien n'est résolu), l'élan, la fenêtre ([DefenseWindow]) ouverte sur
## [signal BattleDirector.impact_ahead], le jugement à l'impact ([member BattleDirector.impact_gate]),
## puis seulement [method Battle.perform] avec le résultat, et ses conséquences.
## Mode « auto » : le jeu esquive pour le joueur une fois sur quatre [D], sans fenêtre.

var _scene: BattleScene
var _reflexes := RandomNumberGenerator.new()


func _init(scene: BattleScene, seed_: int) -> void:
	_scene = scene
	_reflexes.seed = seed_ * 31337 + 7


## Mode des Réglages (`normale`, `large`, `tres_large`, `auto`), ou celui du bot.
func mode() -> Dictionary:
	if _scene.autoplay:
		return {} if _scene.bot_defense.is_empty() else {"id": "bot", "echelle": 1.0}
	return BattleDefense.mode(_scene.defense_mode)


## Joue [param action] (ennemi) si elle peut se parer ; faux sinon (le jeu la joue comme avant).
func play(action: BattleAction) -> bool:
	var m := mode()
	var intent := BattleDefense.preview(_scene.battle, action)
	if m.is_empty() or not bool(intent.get("defendable", false)):
		return false
	if bool(m.get("auto", false)):
		var chance := float((BattleDefense.data().get("auto", {}) as Dictionary).get("esquive_chance", 0.0))
		await _scene.play_events(_scene.battle.perform(action,
			"esquive" if _reflexes.randf() < chance else ""))
		return true
	var view := _scene.defense_view
	view.window_scale = float(m.get("echelle", 1.0))
	var stage := _scene.stage
	var director := _scene.director
	var state := {"resultat": "", "events": [] as Array[Dictionary]}
	var allies: Array = (intent["cibles"] as Array).filter(
		func(uid: String) -> bool: return _scene.battle.find(uid).is_ally())
	var on_ahead := func(_a: String, _t: Array, seconds: float) -> void:
		var anchors: Array[Vector2] = []
		for uid: String in allies:
			anchors.append(stage.head_on_screen(uid, 0.2))
		view.open(anchors, seconds)
	director.impact_ahead.connect(on_ahead)
	director.impact_targets = allies
	director.impact_gate = func(_a: String, _t: Array) -> void:
		if _scene.autoplay:
			view.press("esquive" if _scene.bot_defense == "esquive" else "parade")
		var judged: Dictionary = await view.resolve()
		state["resultat"] = judged["resultat"]
		if judged["resultat"] == "rate" and not String(judged["toucher"]).is_empty():
			_scene.hud.float_text(String(allies[0]), I18n.t("Trop tôt") if float(judged["ecart_s"]) < 0.0
				else I18n.t("Trop tard"), "mot")
	if String(intent["categorie"]) != "frapper":
		_scene.hud.banner(String(intent["nom"]).to_upper(), "OR", 0.5)
	await director.play(intent, [] as Array[Dictionary], func() -> void:
		var events := _scene.battle.perform(action, String(state["resultat"]))
		state["events"] = events
		_scene.show_impact(events))
	director.impact_gate = Callable()
	director.impact_targets = []
	director.impact_ahead.disconnect(on_ahead)
	var events: Array[Dictionary] = state["events"]
	if not events.is_empty() and events[0]["type"] == "refus":
		push_error("Décision de l'IA refusée : %s" % events[0]["raison"])
		await _scene.play_events(_scene.battle.perform(BattleAction.make("defendre", action.actor)))
		return true
	await _scene.play_events(events.slice(_scene.first_group_end(events)))
	return true


## Retour sur la scène 3D d'une esquive (pas de côté) ou d'une parade (léger recul, éclat).
static func animate(stage: BattleStage, type: String, uid: String) -> void:
	var f := stage.figure(uid)
	if f == null:
		return
	var home := f.position
	stage.play_clip(uid, "esquive" if type == "esquive" else "parade")
	var tw := f.create_tween()
	match type:
		"esquive":
			var side := home + Vector3(-0.55, 0.0, 0.35)
			tw.tween_property(f, "position", side, 0.1 / stage.speed).set_trans(Tween.TRANS_QUAD)
			tw.tween_interval(0.12 / stage.speed)
			tw.tween_property(f, "position", home, 0.18 / stage.speed).set_trans(Tween.TRANS_SINE)
		_:
			tw.tween_property(f, "position", home + Vector3(-0.18, 0.0, 0.0), 0.05 / stage.speed)
			tw.tween_property(f, "position", home, 0.12 / stage.speed)
			stage.flare(uid)
			if type == "parade_parfaite":
				stage.slow_motion(0.35, 0.3)
