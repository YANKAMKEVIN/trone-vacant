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
	_scene.hud.reaction(true)
	var view := _scene.defense_view
	view.window_scale = float(m.get("echelle", 1.0)) * BattleDifficulty.window_scale(_scene.battle.difficulty)
	var stage := _scene.stage
	var director := _scene.director
	var previous_provider:=view.anchor_provider
	var state := {"resultats": [] as Array[String], "events": [] as Array[Dictionary]}
	var allies: Array = (intent["cibles"] as Array).filter(
		func(uid: String) -> bool: return _scene.battle.find(uid).is_ally())
	if AdultSpearDuel3D.matches(stage,_scene.battle):
		view.anchor_provider=func() -> Array[Vector2]:
			var positions: Array[Vector2]=[]
			for uid: String in allies:
				if is_instance_valid(stage) and stage.figure(uid)!=null:
					positions.append(AdultSpearDuel3D.defense_anchor(stage,uid))
			return positions
	var part := PartitionPlay.new(director, action.id)
	var on_ahead := func(_a: String, _t: Array, seconds: float) -> void:
		var anchors: Array[Vector2] = []
		for uid: String in allies:
			anchors.append(stage.head_on_screen(uid, 0.2))
		var k := (state["resultats"] as Array).size()
		view.open(anchors, seconds, part.feints_before(k) / director.speed, part.kind_of(k) == "sol")
		view.set_sequence(k + 1, part.groups.size())
		view.tell = BattleMomentum.cue(action.id, part.kind_of(k), part.feints_before(k) > 0)
	director.impact_ahead.connect(on_ahead)
	director.impact_retimed.connect(view.retime)
	director.impact_targets = allies
	director.partition = part
	director.impact_gate = func(_a: String, _t: Array) -> void:
		var k := (state["resultats"] as Array).size()
		var ground := part.kind_of(k) == "sol"
		if _scene.autoplay:
			view.press("saut" if ground else ("esquive" if _scene.bot_defense == "esquive" else "parade"))
		var judged: Dictionary = await view.resolve()
		var result := String(judged["resultat"])
		result = result if BattleDefense.fits(result, part.kind_of(k)) else "rate"
		(state["resultats"] as Array).append(result)
		_feedback(allies, result, judged, ground, _a)
	if String(intent["categorie"]) != "frapper":
		_scene.hud.banner(String(intent["nom"]).to_upper(), "OR", 0.5)
	await director.play(intent, [] as Array[Dictionary], func() -> void:
		var events := _scene.battle.perform(action, ",".join(state["resultats"] as Array))
		# Esquives, parades et sauts se sont déjà montrés, temps par temps.
		events = events.filter(func(e: Dictionary) -> bool: return not String(e["type"]) in BattleDefense.RESULTS)
		state["events"] = events
		_scene.show_impact(events, false))
	_scene.hud.reaction(false)
	view.anchor_provider=previous_provider
	director.impact_gate = Callable()
	director.impact_targets = []
	director.partition = null
	director.impact_ahead.disconnect(on_ahead)
	director.impact_retimed.disconnect(view.retime)
	var events: Array[Dictionary] = state["events"]
	if not events.is_empty() and events[0]["type"] == "refus":
		push_error("Décision de l'IA refusée : %s" % events[0]["raison"])
		await _scene.play_events(_scene.battle.perform(BattleAction.make("defendre", action.actor)))
		return true
	await _scene.play_events(events.slice(_scene.first_group_end(events)))
	return true


## Ce que le joueur voit à chaque temps jugé : le mot (PARÉ, PARFAIT…), le geste et un bref
## ralenti après une défense réussie ; sinon le coup qui porte, et « Trop tôt » ou « Trop tard ».
func _feedback(allies: Array, result: String, judged: Dictionary, _ground: bool,
		source: String = "") -> void:
	var stage := _scene.stage
	for uid: String in allies:
		if result in BattleDefense.RESULTS:
			show_defense(_scene, result, uid)
		else:
			stage.play_hit(uid, false, source)
	if result in BattleDefense.RESULTS and result != "parade_parfaite":
		var slow: Dictionary = BattleDefense.partitions().get("ralenti", {})
		stage.slow_motion(float(slow.get("echelle", 0.5)), float(slow.get("duree_s", 0.0)))
	if result == "rate" and not allies.is_empty() \
			and (not String(judged["toucher"]).is_empty() or _scene.practice_mode):
		_scene.hud.float_text(String(allies[0]), ReactionFeedback.word(judged), "mot")


## Mot et geste d'une défense réussie [param type] sur [param uid] (aussi pour les événements).
static func show_defense(scene: BattleScene, type: String, uid: String,
		play_audio: bool = true) -> void:
	if play_audio:
		Audio.on_battle_event({"type": type}, true)
	animate(scene.stage, type, uid)
	DefenseSignature.play(scene.stage, type, uid)
	scene.hud.float_text(uid, {"esquive": I18n.t("ESQUIVÉ"), "parade": I18n.t("PARÉ"),
		"parade_parfaite": I18n.t("PARFAIT !"), "saut": I18n.t("SAUTÉ")}[type],
		"critique" if type == "parade_parfaite" else "faiblesse")
	UiStyle.vibrate("parade" if type == "saut" else type)


## Retour sur la scène 3D d'une esquive (pas de côté) ou d'une parade (léger recul, éclat).
static func animate(stage: BattleStage, type: String, uid: String) -> void:
	if SpearDuel2D.defend(stage, type, uid) or AdultSpearDefense3D.defend(stage, type, uid):
		return
	var f := stage.figure(uid)
	if f == null:
		return
	var home := f.position
	if type != "saut":
		stage.play_clip(uid, "esquive" if type == "esquive" else "parade")
	var tw := f.create_tween()
	match type:
		"saut":
			var up := home + Vector3.UP * 0.55
			tw.tween_property(f, "position", up, 0.14 / stage.speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(f, "position", home, 0.2 / stage.speed).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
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
