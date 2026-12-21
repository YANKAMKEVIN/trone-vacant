extends GutTest
## Regards sur les vrais corps : la tête suit l'acteur, reste bornée, se relâche à terre.

var _flags: Dictionary
var _cap: int


func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	_cap = Engine.max_fps
	Engine.max_fps = 60


func after_each() -> void:
	HeroNames.flags = _flags
	Engine.max_fps = _cap


func _stage(adult: bool) -> BattleStage:
	HeroNames.flags = {"chapitre1.fini": adult, "chapitre3.fini": adult}
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(Battle.create(BattleCatalog.shared(), "essai_gardes", 17))
	return stage


func _settle(frames: int = 90) -> void:
	for i in frames:
		await wait_process_frames(1)


func test_human_fighters_get_a_combat_gaze_distinct_from_dialogue() -> void:
	var stage := _stage(false)
	assert_not_null(stage.gaze)
	for c in stage.gaze.battle.fighters:
		var pose := stage.gaze.pose_of(c.uid)
		if pose == null:
			continue
		assert_eq(String(pose.name), BattleGaze.NODE_NAME)
		assert_null(pose.get_skeleton().get_node_or_null("PostureDialogue"),
			"le correcteur des dialogues reste libre")
	assert_gt(stage.gaze._poses.size(), 0, "au moins un corps humain regarde")


func test_watching_the_enemy_in_front_needs_almost_no_turn() -> void:
	for adult in [false, true]:
		var stage := _stage(adult)
		await _settle()
		for uid: String in stage.gaze._poses:
			var pose := stage.gaze.pose_of(uid)
			assert_ne(String(stage.gaze.looks.get(uid, "")), "", "%s surveille quelqu'un" % uid)
			assert_lt(absf(pose.look.x), pose.look_limits.x - 1.0,
				"%s : la menace est devant, jamais derrière (repère −z)" % uid)


func test_bystanders_turn_their_head_towards_the_actor() -> void:
	var stage := _stage(true)
	var battle := stage.gaze.battle
	var allies := battle.side_of(Combatant.ALLY)
	var enemies := battle.side_of(Combatant.ENEMY)
	await _settle()
	var watcher := ""
	for c in enemies:
		if stage.gaze.pose_of(c.uid) != null:
			watcher = c.uid
			break
	assert_ne(watcher, "")
	var before := stage.gaze.pose_of(watcher).look
	# Un allié marche à côté du garde : la tête le suit, image après image.
	var actor := stage.figure(allies[0].uid)
	stage.gaze.focus(allies[0].uid, [watcher] as Array[String])
	var side := stage.figure(watcher).global_transform.basis.x
	actor.global_position = stage.figure(watcher).global_position + side * 2.0 \
		- stage.figure(watcher).global_transform.basis.z * 0.6
	await _settle()
	var after := stage.gaze.pose_of(watcher).look
	assert_gt(absf(after.x - before.x), 15.0, "la tête a tourné vers l'acteur")
	assert_lt(after.x, 0.0, "un corps à sa droite : regard vers sa droite (tourne < 0)")
	assert_true(absf(after.x) <= stage.gaze.pose_of(watcher).look_limits.x + 0.01, "regard borné")


func test_a_fallen_fighter_lets_go_of_his_gaze() -> void:
	var stage := _stage(true)
	var battle := stage.gaze.battle
	var enemy: Combatant = null
	for c in battle.side_of(Combatant.ENEMY):
		if stage.gaze.pose_of(c.uid) != null:
			enemy = c
			break
	await _settle(30)
	enemy.hp = 0
	await _settle(120)
	var pose := stage.gaze.pose_of(enemy.uid)
	assert_eq(pose.look_target, Vector3.INF)
	assert_lt(pose.look.length(), 1.0, "la tête revient droite")
	for uid: String in stage.gaze.looks:
		if String(stage.gaze.looks[uid]) == enemy.uid and stage.gaze.pose_of(uid) != null:
			assert_eq(stage.gaze.pose_of(uid).look_target, Vector3.INF, "personne ne fixe un corps à terre")
