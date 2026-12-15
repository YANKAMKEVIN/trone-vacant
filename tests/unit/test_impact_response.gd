extends GutTest
## Direction et enveloppe des impacts : aucune scène nécessaire.

const F := preload("res://tests/helpers/battle_fixture.gd")


func test_push_points_away_from_source_on_a_rotated_arena() -> void:
	var at := Vector3(3, 0, -2)
	for source in [Vector3.LEFT, Vector3.RIGHT, Vector3.FORWARD, Vector3.BACK]:
		assert_eq(ImpactResponse.away(at, at + source, Basis()), -source)
	var basis := Basis(Vector3.UP, 0.7)
	assert_lt(ImpactResponse.away(at, Vector3.INF, basis).distance_to(basis.z), 0.0001)
	assert_true(ImpactResponse.away(at, at, basis).is_finite())


func test_response_absorbs_then_settles_without_an_end_jump() -> void:
	for strong in [false, true]:
		var spec := ImpactResponse.spec(strong)
		assert_eq(ImpactResponse.envelope(0, spec), 0.0)
		assert_almost_eq(ImpactResponse.envelope(float(spec.absorption_s), spec), 1.0, 0.0001)
		assert_almost_eq(ImpactResponse.envelope(ImpactResponse.duration(spec), spec), 0.0, 0.0001)
		var minimum := 0.0
		for sample in 101:
			var value := ImpactResponse.envelope(ImpactResponse.duration(spec) * sample / 100, spec)
			assert_between(value, -0.15, 1.0)
			minimum = minf(minimum, value)
		assert_lt(minimum, -0.01, "léger retour amorti, pas un arrêt sec")
	assert_gt(float(ImpactResponse.spec(true).flexion_deg), float(ImpactResponse.spec(false).flexion_deg))


func test_damage_events_keep_the_real_source_but_burns_have_none() -> void:
	var battle := F.duel()
	var events: Array[Dictionary] = []
	battle.resolver.hurt(battle.find("ennemi"), 2, battle.find("heros"), events)
	assert_eq(events[0].source, "heros")
	events.clear()
	battle.resolver.hurt(battle.find("heros"), 2, battle.find("ennemi"), events, {"cause": "riposte"})
	assert_eq(events[0].source, "ennemi", "le contre ne reprend pas l'origine du premier coup")
	events.clear()
	battle.resolver.hurt(battle.find("heros"), 2, null, events, {"cause": "brulure"})
	assert_false(events[0].has("source"))
