extends GutTest
## Moments écrits d'avance et combat imperdable (prologue : l'étincelle d'Alma au tour 2,
## combat de Kamé et Fatou qu'on ne peut pas perdre).


func _battle(id: String = "essai_imperdable", seed_: int = 5) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, seed_)
	b.start()
	return b


func _of_type(events: Array[Dictionary], type: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for e in events:
		if e["type"] == type:
			out.append(e)
	return out


func test_moment_plays_once_at_its_turn_and_stuns_the_next_enemy() -> void:
	var b := _battle()
	var first := b.next_turn()
	assert_eq(_of_type(first, "scripte").size(), 0, "rien au tour 1")
	b.perform(BattleAction.make("defendre", b.current.uid))
	var second := b.next_turn()
	var moment := _of_type(second, "scripte")
	assert_eq(moment.size(), 1)
	assert_eq(moment[0]["id"], "etincelle_alma")
	var target := b.find(String(moment[0]["uid"]))
	assert_false(target.is_ally())
	assert_true(target.has_effect("paralysie"), "l'étincelle étourdit, sans hasard ni immunité")
	assert_eq(b.moments.played, ["etincelle_alma"])
	b.moments.on_turn(2, [] as Array[Dictionary])
	assert_eq(b.moments.played.size(), 1, "un moment ne se rejoue pas")


func test_unlosable_fight_never_ends_in_defeat() -> void:
	var b := _battle()
	b.next_turn()
	for c in b.side_of(Combatant.ALLY):
		c.hp = 0
	var events: Array[Dictionary] = []
	b._check_end(events)
	assert_eq(b.outcome, "", "le combat continue")
	assert_eq(_of_type(events, "scripte").size(), 1, "l'étincelle arrive plus tôt")
	var kame := b.find("kame")
	assert_eq(kame.hp, roundi(kame.max_hp * 0.3), "relevé à 30 % [D]")
	assert_eq(_of_type(events, "releve").size(), 1)


func test_ordinary_fight_still_loses() -> void:
	var b := _battle("essai_gardes")
	b.next_turn()
	for c in b.side_of(Combatant.ALLY, true):
		c.hp = 0
	b._check_end([] as Array[Dictionary])
	assert_eq(b.outcome, "defaite")


func test_unlosable_fight_is_always_won_by_the_average_team() -> void:
	var result := BattleSim.win_rate(BattleCatalog.shared(), "essai_imperdable", 50)
	assert_eq(float(result["victoires"]), 1.0)


## Prologue (décision de Kevin du 16 décembre) : Kamé et Fatou vont perdre, puis l'éclair
## involontaire d'Alma met les soldats K.O. et le combat est gagné.
func test_prologue_spark_knocks_out_the_soldiers_when_the_team_falls() -> void:
	var b := _battle("prologue_jardins")
	b.next_turn()
	for c in b.side_of(Combatant.ALLY):
		c.hp = 0
	var events: Array[Dictionary] = []
	b._check_end(events)
	assert_eq(b.outcome, "victoire", "l'éclair termine le combat gagné")
	assert_eq(_of_type(events, "scripte").size(), 1)
	assert_eq(_of_type(events, "tombe").size(), 2, "les deux soldats tombent")
	assert_true(b.side_of(Combatant.ENEMY).all(func(c: Combatant) -> bool: return not c.is_up()))


## Kevin : Kamé et Fatou vont perdre juste avant l'éclair ; les soldats ne tombent pas avant.
func test_prologue_spark_waits_for_a_nearly_beaten_team() -> void:
	var b := _battle("prologue_jardins")
	b.next_turn()
	var events: Array[Dictionary] = []
	b._check_end(events)
	assert_eq(_of_type(events, "scripte").size(), 0, "équipe en forme : pas d'éclair")
	for c in b.side_of(Combatant.ALLY):
		c.hp = maxi(1, roundi(c.max_hp * 0.2))
	b._check_end(events)
	assert_eq(_of_type(events, "scripte").size(), 1, "équipe presque vaincue : l'éclair jaillit")
	assert_eq(b.outcome, "victoire")


func test_prologue_soldiers_cannot_fall_before_the_spark() -> void:
	var b := _battle("prologue_jardins")
	for c in b.side_of(Combatant.ENEMY):
		assert_gt(c.min_hp, 0, "%s ne tombe pas avant l'éclair" % c.uid)
