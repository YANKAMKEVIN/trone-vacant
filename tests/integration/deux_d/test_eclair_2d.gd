extends GutTest
## L'éclair involontaire d'Alma au combat des jardins ([StrayBolt2D]) : elle paraît derrière les
## alliés, la foudre part d'elle jusqu'au soldat visé par le moment, et la paralysie se voit.


func _scene() -> BattleScene:
	var scene := BattleScene.create("prologue_jardins", 1, "normal", false, 8.0)
	var stage := BattleStage2D.new()
	stage.speed = scene.stage.speed
	scene.stage.free()
	scene.stage = stage
	scene.own_world = true
	add_child_autofree(scene)
	await wait_physics_frames(3)
	return scene


func test_prologue_moment_is_a_bolt_from_alma() -> void:
	assert_eq(str(StrayBolt2D.spec("etincelle_alma").get("source", "")), "alma")
	assert_eq(StrayBolt2D.spec("moment_inconnu"), {})


func test_bolt_leaves_alma_and_strikes_the_soldier() -> void:
	var scene := await _scene()
	var stage := scene.stage as BattleStage2D
	var soldier: Combatant = scene.battle.side_of(Combatant.ENEMY)[0]
	scene.battle.status.apply(null, soldier, "paralysie", 1.0, [] as Array[Dictionary])
	var foes := scene.battle.side_of(Combatant.ENEMY, true)
	var seconds := StrayBolt2D.play(stage, "etincelle_alma", soldier, foes)
	assert_gt(seconds, 0.0)
	var bolt := stage.get_node("Eclair") as StrayBolt2D
	assert_eq(str(bolt.source.get_node("Peint").get_meta("figure", "")),
		CharacterAge.figure_of("alma"), "Alma est peinte, pas une silhouette")
	for ally: Combatant in scene.battle.side_of(Combatant.ALLY):
		assert_ne(bolt.source.position, stage.figure(ally.uid).position)
	assert_lt(absf(bolt.source.position.x), stage.view_half_width(), "Alma reste à l'écran")
	assert_eq(bolt.targets.size(), foes.size(), "les deux soldats sont frappés")
	for foe in foes:
		assert_lt(bolt.hands().x, bolt.struck_point(foe).x, "la foudre part d'elle vers les soldats")
	await wait_until(func() -> bool: return bolt.get_node_or_null("Arcs") != null, 3.0)
	assert_not_null(bolt.get_node_or_null("Arcs"), "l'éclair est dessiné")
	for foe in foes:
		assert_not_null(stage.figure(foe.uid).get_node_or_null("Paralysie"), "arcs sur chaque soldat")


func test_paralysis_arcs_leave_with_the_effect() -> void:
	var scene := await _scene()
	var stage := scene.stage as BattleStage2D
	var soldier: Combatant = scene.battle.side_of(Combatant.ENEMY)[0]
	scene.battle.status.apply(null, soldier, "paralysie", 1.0, [] as Array[Dictionary])
	var arcs := ParalysisArcs2D.attach(stage, soldier)
	await wait_physics_frames(3)
	assert_true(is_instance_valid(arcs))
	soldier.effects.erase("paralysie")
	var kept: WeakRef = weakref(arcs)
	await wait_until(func() -> bool: return kept.get_ref() == null, 3.0)
	assert_null(kept.get_ref(), "les arcs partent avec la paralysie")


func test_scripted_turn_casts_the_bolt_in_the_fight() -> void:
	var scene := await _scene()
	var events: Array[Dictionary] = []
	# Le moment se joue quand l'équipe va perdre (quelles que soient ses autres conditions).
	scene.battle.moments.before_defeat(events)
	assert_eq(str(events[0].get("type", "")), "scripte")
	await scene.play_events(events)
	assert_not_null(scene.stage.get_node_or_null("Eclair"))
	await wait_seconds(1.0)
	for foe: Combatant in scene.battle.side_of(Combatant.ENEMY, true):
		if not foe.is_up():
			var body := scene.stage.figure(foe.uid).get_node("Peint") as Sprite3D
			assert_eq(body.modulate.a, 0.0, "%s est tombé à l'écran" % foe.uid)


## Un soldat déjà tombé ne doit pas reparaître sous l'éclair.
func test_fallen_soldier_is_not_brought_back() -> void:
	var scene := await _scene()
	var stage := scene.stage as BattleStage2D
	var foes := scene.battle.side_of(Combatant.ENEMY, true)
	var gone := stage.figure(foes[1].uid).get_node("Peint") as Sprite3D
	gone.modulate.a = 0.0
	StrayBolt2D.play(stage, "etincelle_alma", foes[0], foes)
	var bolt := stage.get_node("Eclair") as StrayBolt2D
	assert_eq(bolt.targets.size(), 1, "seul le soldat debout est frappé")
	await wait_seconds(1.0)
	assert_eq(gone.modulate.a, 0.0, "le vaincu reste effacé")


## Les autres moments écrits (siège, chapitres) n'ont pas d'éclair : rien, et sans erreur.
func test_other_moments_draw_nothing() -> void:
	var scene := await _scene()
	var foes := scene.battle.side_of(Combatant.ENEMY, true)
	assert_eq(StrayBolt2D.play(scene.stage, "autre_moment", foes[0], foes), 0.0)
	assert_eq(StrayBolt2D.play(scene.stage, "autre_moment", null, foes), 0.0)
	assert_null(scene.stage.get_node_or_null("Eclair"))
