extends GutTest
## Point 24 : chaque défense réussie laisse sa propre trace à l'écran.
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

func test_each_defense_has_its_own_signature() -> void:
	var seen := {}
	for type in ["parade", "parade_parfaite", "esquive", "saut"]:
		var fx := DefenseSignature.effects_of(type)
		assert_false(fx.is_empty(), type + " a une trace")
		seen[type] = JSON.stringify(fx)
	assert_ne(seen.parade, seen.esquive, "parade et esquive diffèrent")
	assert_ne(seen.parade, seen.parade_parfaite, "la parfaite se distingue")

func test_effects_are_known_battle_effects() -> void:
	for type: String in DefenseSignature.settings().get("par_defense", {}):
		for e: Dictionary in DefenseSignature.effects_of(type):
			assert_has(BattleStaging.EFFECTS, String(e.effet), type)

func test_play_spawns_effects_on_the_defender() -> void:
	var stage := make_stage()
	var before := stage.fx.get_child_count()
	assert_eq(DefenseSignature.play(stage, "parade_parfaite", "kame"), 2)
	assert_gt(stage.fx.get_child_count(), before)
	assert_eq(DefenseSignature.play(stage, "parade", "personne"), 0)
	await wait_seconds(0.8)

func test_unknown_type_and_2d_do_nothing() -> void:
	var stage := make_stage()
	assert_eq(DefenseSignature.play(stage, "rate", "kame"), 0)
	var flat := BattleStage2D.new()
	assert_eq(DefenseSignature.play(flat, "parade", "kame"), 0)
	flat.free()
