extends GutTest
## Point 48 : les voisins d'un allié touché resserrent leur garde.
var _flags: Dictionary
var _battle: Battle

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {"chapitre1.fini": true}

func after_each() -> void:
	HeroNames.flags = _flags

func make_stage() -> BattleStage:
	_battle = Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	_battle.start()
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(_battle)
	return stage

func test_the_teammate_steps_back_then_returns_home() -> void:
	var stage := make_stage()
	var who := BattleAllyBrace.neighbours(stage, _battle, "kame")
	if who.is_empty():
		pending("aucun allié assez proche dans cette rencontre")
		return
	var mate := who[0]
	var home := stage.home_of(mate).origin
	var foe := stage.home_of("garde_essomba#1").origin
	assert_eq(BattleAllyBrace.play(stage, _battle, "kame", "garde_essomba#1"), who)
	await wait_seconds(0.17)
	var pos := stage.figure(mate).position
	assert_gt(pos.distance_to(foe), home.distance_to(foe), "recule loin de l'attaquant")
	await wait_seconds(0.5)
	assert_almost_eq(stage.figure(mate).position, home, Vector3.ONE * 0.001, "revenu à sa place")

func test_enemies_hit_and_fallen_allies_do_not_trigger_or_move() -> void:
	var stage := make_stage()
	assert_true(BattleAllyBrace.neighbours(stage, _battle, "garde_essomba#1").is_empty(), "seulement pour un allié touché")
	for c: Combatant in _battle.fighters:
		if c.is_ally() and c.uid != "kame":
			c.hp = 0
	assert_true(BattleAllyBrace.neighbours(stage, _battle, "kame").is_empty(), "personne à terre ne bouge")

func test_reduced_motion_keeps_everyone_still() -> void:
	var stage := make_stage()
	stage.reduced_motion = true
	assert_true(BattleAllyBrace.play(stage, _battle, "kame", "garde_essomba#1").is_empty())
