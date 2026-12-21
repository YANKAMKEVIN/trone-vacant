extends GutTest
## Qui regarde qui : l'acteur, la menace la plus proche, jamais un corps à terre.

func _team() -> Array[Dictionary]:
	return [{"uid": "kame", "ally": true, "up": true}, {"uid": "sika", "ally": true, "up": true},
		{"uid": "g1", "ally": false, "up": true}, {"uid": "g2", "ally": false, "up": true},
		{"uid": "g3", "ally": false, "up": false}]


func test_everyone_follows_the_actor_who_keeps_his_clip() -> void:
	var looks := BattleGazeRules.during_action(_team(), "g1", ["kame"] as Array[String])
	assert_eq(looks["kame"], "g1")
	assert_eq(looks["sika"], "g1")
	assert_eq(looks["g2"], "g1", "les alliés de l'acteur le suivent aussi")
	assert_eq(looks["g1"], "", "l'acteur garde le regard de son geste")
	assert_false(looks.has("g3"), "un corps à terre ne reçoit aucun regard")


func test_actor_may_look_at_his_first_standing_target() -> void:
	var looks := BattleGazeRules.during_action(_team(), "kame", ["g3", "g2"] as Array[String], true)
	assert_eq(looks["kame"], "g2", "la cible à terre est sautée")


func test_idle_watches_the_nearest_standing_threat() -> void:
	var spots := {"kame": Vector3(-2, 0, 0), "sika": Vector3(-2, 0, 3), "g1": Vector3(2, 0, -1),
		"g2": Vector3(2, 0, 3), "g3": Vector3(0, 0, 0)}
	var looks := BattleGazeRules.idle(_team(), spots)
	assert_eq(looks["kame"], "g1")
	assert_eq(looks["sika"], "g2")
	assert_eq(looks["g1"], "kame")
	assert_eq(looks["g2"], "sika")
	assert_false(looks.values().has("g3"), "la plus proche, mais à terre")


func test_fallen_actor_falls_back_to_idle_and_lone_side_looks_nowhere() -> void:
	var team := _team()
	team[2]["up"] = false
	var looks := BattleGazeRules.during_action(team, "g1", [] as Array[String])
	assert_eq(looks["kame"], "g2")
	var alone: Array[Dictionary] = [{"uid": "kame", "ally": true, "up": true}]
	assert_eq(BattleGazeRules.idle(alone, {})["kame"], "")
