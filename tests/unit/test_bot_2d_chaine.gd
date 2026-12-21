extends GutTest
## La chaîne du bot 2D (`chaine` d'un parcours) : le premier parcours est rendu, la suite est gardée,
## et chaque parcours nommé existe.


func test_simple_route_has_no_rest() -> void:
	var route := Bot2D.load_route("chapitre1")
	assert_eq(route.get("depart"), "chapitre1")
	assert_false(route.has("reste"))


func test_chain_returns_first_route_with_rest() -> void:
	var route := Bot2D.load_route("histoire_debut")
	assert_eq(route.get("depart"), "prologue")
	assert_eq(route.get("but"), "recit.prologue_09")
	assert_eq(route.get("reste"), ["chapitre1", "chapitre2"])


func test_every_chain_step_exists_with_a_goal() -> void:
	for id in ["histoire", "histoire_debut", "histoire_ch3_5", "histoire_ch6_9", "histoire_ch10_14"]:
		var chain: Array = DataFile.load_dict(Bot2D.ROOT + id + ".json").get("chaine", [])
		assert_gt(chain.size(), 1, id)
		for step in chain:
			var data := Bot2D.load_route(str(step))
			assert_false(str(data.get("but", "")).is_empty(), "%s : %s sans but" % [id, step])
			assert_false(data.has("chaine"), "%s : %s est lui-même une chaîne" % [id, step])
