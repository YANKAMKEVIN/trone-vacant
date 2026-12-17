extends GutTest
## Plan 16/20, vague 2 : la charge du Porte-conduit et sa cible se voient ; le héros ne sort plus
## de la chambre peinte.


func test_hero_cannot_stand_outside_the_painted_room() -> void:
	var layout := MapLayout2D.load_place("appartements_aube")
	for x in [40.0, 140.0, 1520.0, 1620.0]:
		assert_true(layout.walls.any(func(w: PackedVector2Array) -> bool:
			return Geometry2D.is_point_in_polygon(Vector2(x, 810.0), w)), "bord fermé à x=%d" % x)


func test_halo_marks_the_charge_then_goes_out() -> void:
	var figure := Node3D.new()
	add_child_autofree(figure)
	ConduitVisual2D._halo(figure, "Visee", true, Color.RED, null)
	var halo := figure.get_node("Visee") as Sprite3D
	assert_true(halo.visible)
	ConduitVisual2D._halo(figure, "Visee", false, Color.RED, null)
	assert_false(halo.visible)


func test_each_lance_technique_has_its_own_weight() -> void:
	var weights: Dictionary = ReactionFeedback.data().rythme.poids
	for id: String in ["percee", "balayage"]:
		assert_false(BattleCatalog.shared().technique(id).is_empty(), id)
		assert_gt(float(weights[id].secousse), float(weights.defaut.secousse), id)


func test_twin_soldiers_stand_on_two_lines() -> void:
	assert_eq(RankSpacing2D.twins(["garde", "garde", "capitaine"]), [0.0, -RankSpacing2D.TWIN_DEPTH, 0.0])
	assert_eq(RankSpacing2D.twins(["garde", "capitaine"]), [], "des figures différentes restent alignées")


func test_a_guard_rests_with_the_spear_raised_and_comes_back_to_it() -> void:
	var body := add_child_autofree(Sprite3D.new()) as Sprite3D
	var sheet: Dictionary = Figure2D.entry("garde_essomba").combat["*"]
	var raised := int(sheet.gestes[sheet.repos])
	CombatPoses2D.wear(body, sheet, "gauche")
	assert_eq(body.frame % (body.hframes * CombatPoses2D.lines(sheet)), raised, "au repos, la lance levée")
	assert_eq(str(body.get_meta("pose_peinte")), "garde", "la mise en scène lit toujours la garde")
	CombatPoses2D.show(body, "elan")
	assert_eq(body.frame % (body.hframes * CombatPoses2D.lines(sheet)), int(sheet.gestes.elan))
	CombatPoses2D.show(body, "garde")
	assert_eq(body.frame % (body.hframes * CombatPoses2D.lines(sheet)), raised)
