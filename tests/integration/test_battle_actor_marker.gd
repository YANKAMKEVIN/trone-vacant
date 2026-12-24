extends GutTest
## Point 71 : anneau doré sous le héros dont on choisit l'action.
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return stage

func test_marker_sits_under_the_acting_hero_then_hides() -> void:
	var stage := make_stage()
	var node := BattleActorMarker.show(stage, "kame")
	assert_not_null(node)
	assert_true(node.visible)
	var feet := stage.figure("kame").global_position
	assert_almost_eq(Vector2(node.global_position.x, node.global_position.z),
		Vector2(feet.x, feet.z), Vector2(0.01, 0.01))
	BattleActorMarker.hide(stage)
	assert_false(node.visible)

func test_one_marker_moves_instead_of_piling_up() -> void:
	var stage := make_stage()
	var a := BattleActorMarker.show(stage, "kame")
	var b := BattleActorMarker.show(stage, "garde_essomba#1")
	assert_same(a, b)
	assert_eq(stage.find_children(BattleActorMarker.NODE_NAME, "", false, false).size(), 1)

func test_marker_breathes_unless_reduced_motion() -> void:
	var stage := make_stage()
	var node := BattleActorMarker.show(stage, "kame")
	await wait_seconds(0.5)
	assert_ne(node.scale, Vector3.ONE, "respire")
	stage.reduced_motion = true
	node = BattleActorMarker.show(stage, "kame")
	await wait_seconds(0.3)
	assert_eq(node.scale, Vector3.ONE, "immobile en mouvement réduit")

func test_unknown_uid_hides_and_2d_is_skipped() -> void:
	var stage := make_stage()
	BattleActorMarker.show(stage, "kame")
	assert_null(BattleActorMarker.show(stage, "personne"))
	assert_false((stage.get_node(BattleActorMarker.NODE_NAME) as Node3D).visible)
	var flat := BattleStage2D.new()
	assert_false(BattleActorMarker.enabled(flat))
	flat.free()
