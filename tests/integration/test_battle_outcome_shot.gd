extends GutTest
## Point 82 : plan de fin selon l'issue, sur les bons corps.


func _stage() -> Array:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return [stage, battle]


func test_victory_frames_the_standing_winners_and_defeat_the_fallen_team() -> void:
	var made := _stage()
	var stage: BattleStage = made[0]
	var battle: Battle = made[1]
	var allies := battle.side_of(Combatant.ALLY)
	var win := BattleOutcomeShot.plan(stage, battle, "victoire")
	assert_eq(String(win.plan), "victoire")
	if allies.size() > 1:
		allies[1].hp = 0
		var alone := BattleOutcomeShot.plan(stage, battle, "victoire")
		assert_almost_eq((alone.foyer as Vector3).distance_to(stage.home_of(allies[0].uid).origin), 0.0, 0.01,
			"un allié à terre ne compte pas parmi les vainqueurs")
	var loss := BattleOutcomeShot.plan(stage, battle, "defaite")
	assert_eq(String(loss.plan), "chute")
	assert_true(BattleOutcomeShot.plan(stage, battle, "fuite").is_empty())
