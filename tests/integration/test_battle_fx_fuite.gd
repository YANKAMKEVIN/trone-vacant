extends GutTest
## Budget du combat 3D (perf mobile). Chaque effet de combat se nettoie seul : après une salve de
## tous les effets connus (deux fois chacun), la scène revient à son
## nombre de nœuds de départ (aucun effet oublié qui s'accumulerait au fil d'un long combat et
## ferait chuter la fluidité sur le S21).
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

func _count(node: Node) -> int:
	return node.find_children("*", "", true, false).size()

func test_every_battle_effect_cleans_itself_up() -> void:
	var stage := make_stage()
	await wait_seconds(0.6)  # préchauffage terminé
	var baseline := _count(stage)
	var foe := stage.figure("garde_essomba#1").global_position
	var hero := stage.figure("kame").global_position
	for _round in 2:
		for kind: String in BattleStaging.EFFECTS:
			if kind in ["chaine", "arc_electrique"]:
				continue
			stage.fx.spawn(kind, foe, Color(0.9, 0.8, 0.6), 1.6, hero)
	assert_gt(_count(stage), baseline, "la salve a bien posé des effets")
	await wait_seconds(6.0)
	var left := _count(stage) - baseline
	assert_lte(left, 0, "nœuds d'effets restés dans la scène : %d" % left)
