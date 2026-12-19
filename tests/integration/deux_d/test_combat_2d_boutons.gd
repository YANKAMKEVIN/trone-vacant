extends GutTest
## Combat 2D : les ennemis restent à gauche des boutons de défense (QA du 16/12).

func test_enemies_stay_clear_of_defense_buttons() -> void:
	# QA 2D du 16/12 : le dernier ennemi du rang de droite disparaissait derrière le bouton PARADE.
	var frame: Dictionary = MapLayout2D.load_place("foret_brumes").data.fond_combat
	for id: String in ["ch1_eclaireurs_3", "ch1_loups", "ch2_loups", "ch4_siege_2"]:
		var stage := BattleStage2D.new()
		stage.frame_for(frame)
		add_child_autofree(stage)
		stage.build(Battle.create(BattleCatalog.shared(), id, 1))
		for uid: String in stage._figures:
			var x := stage.figure(uid).position.x
			assert_lte(x, stage.view_half_width() * RankSpacing2D.UI_RIGHT_SHARE + 0.01, "%s : %s sous les boutons de défense" % [id, uid])
