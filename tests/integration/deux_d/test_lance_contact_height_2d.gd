extends GutTest
## Une portée horizontale valide ne suffit pas : la hampe doit traverser le buste.


func test_guard_and_conduit_contacts_stay_below_the_head_and_above_the_hips() -> void:
	for pilot in [false, true]:
		var b := Battle.create(PracticeCatalog.make("conduit") if pilot else BattleCatalog.shared(),
			"pratique" if pilot else "essai_gardes", 33)
		var stage := BattleStage2D.new()
		add_child_autofree(stage)
		stage.frame_for(MapLayout2D.load_place("cour_armes").data.fond_combat)
		stage.build(b)
		var uid := "pilote_porte_conduit" if pilot else "garde_essomba#1"
		var poses := ["pointe_seche", "pression_frappe"] if pilot else ["estoc_compact", "taille_compacte"]
		for pose: String in poses:
			CombatPoses2D.show(SpearDuel2D.sprite(stage, uid), pose)
			var a := SpearDuel2D.point(stage, uid, "main", pose)
			var tip := SpearDuel2D.point(stage, uid, "pointe", pose)
			var x := SpearDuel2D.point(stage, "kame", "cible").x
			var ratio := (x-a.x)/(tip.x-a.x)
			var contact := a.lerp(tip, ratio)
			var low := SpearDuel2D.point(stage, "kame", "cible_basse").y
			var high := SpearDuel2D.point(stage, "kame", "cible_haute").y
			assert_between(ratio, 0.0, 1.0, pose+" : portée")
			assert_between(contact.y, low, high, pose+" : hauteur du contact")
