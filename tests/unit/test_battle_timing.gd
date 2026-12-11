extends GutTest
const F := preload("res://tests/helpers/battle_fixture.gd")


func test_timing_windows_and_accessibility() -> void:
	var latency := float(BattleTiming.data().latence_s)
	assert_eq(BattleTiming.judge(true, latency), "parfait")
	assert_eq(BattleTiming.judge(true, latency + 0.12), "bien")
	assert_eq(BattleTiming.judge(true, latency + 0.3), "rate")
	assert_eq(BattleTiming.judge(true, latency + 0.3, 2.5), "bien")
	assert_eq(BattleTiming.judge(false, latency), "rate")


func _hit(grade: String) -> Array[Dictionary]:
	var b := F.duel()
	F.give_turn(b, "heros")
	var action := BattleAction.make("technique", "heros", "frapper_garde", ["ennemi"])
	action.timing = grade
	return b.perform(action)


func test_perfect_timing_increases_damage_and_miss_keeps_baseline() -> void:
	var base := int(F.of_type(_hit(""), "degats")[0].montant)
	var perfect := int(F.of_type(_hit("parfait"), "degats")[0].montant)
	var missed := int(F.of_type(_hit("rate"), "degats")[0].montant)
	assert_gt(perfect, base)
	assert_eq(missed, base)


func test_journal_keeps_each_timing_and_replays_identically() -> void:
	var b := F.duel()
	F.give_turn(b, "heros")
	var a := BattleAction.make("technique", "heros", "frapper_garde", ["ennemi"])
	a.timing = "parfait,bien,rate"
	var events := b.perform(a)
	assert_eq(b.log[0].timing, a.timing)
	var second := F.duel()
	F.give_turn(second, "heros")
	assert_eq(second.perform(BattleAction.from_dict(b.log[0])), events)


func test_enemy_cannot_gain_offensive_timing_bonus() -> void:
	var b := F.duel()
	var a := BattleAction.make("technique", "ennemi", "frapper_garde", ["heros"])
	a.timing = "parfait"
	assert_eq(BattleTiming.action_multiplier(b, a), 1.0)


func test_support_has_no_timing_and_multi_hit_count_is_bounded() -> void:
	var b := F.duel()
	assert_false(BattleTiming.eligible(b, BattleAction.make("defendre", "heros")))
	assert_eq(BattleTiming.hits({"coups": 2}), 2)
	assert_eq(BattleTiming.hits({"coups": 90}), int(BattleTiming.data().coups_max))
	assert_eq(BattleTiming.hits({"categorie": "liee", "coups": 3}), 1)
