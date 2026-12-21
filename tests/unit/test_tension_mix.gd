extends GutTest
## Tension de la discrétion ([TensionMix], `data/audio/tension.json`) : le niveau monte quand les
## gardes approchent ou cherchent Kamé, redescend quand ils s'éloignent, jamais d'un coup ; le
## volume suit le niveau ; les pas des gardes en ronde. Aucun son réel : logique pure.

var mix: TensionMix


func before_each() -> void:
	mix = TensionMix.create()


func _guard(at: Vector2, extra: Dictionary = {}) -> Dictionary:
	var g := {"at": at, "range": 6.0, "sees": false, "hunting": false, "moving": false}
	g.merge(extra, true)
	return g


func test_data_are_sane() -> void:
	var d := TensionMix.data()
	assert_gt(float(d.debut_x_vue), float(d.plein_x_vue), "la tension commence plus loin qu'elle ne culmine")
	assert_gt(float(d.descente_s), float(d.montee_s), "elle monte vite, retombe lentement")
	assert_between(float(d.plancher_recherche), 0.0, 1.0)
	assert_between(float(d.cache_facteur), 0.0, 1.0)
	assert_lt(float(d.pas_gain_db), 0.0)
	assert_false(Audio.catalog.sound("tension_discretion").is_empty(), "la boucle est au catalogue")
	assert_true(bool(Audio.catalog.sound("tension_discretion").get("boucle", false)))


func test_no_guard_no_tension() -> void:
	assert_eq(mix.target([], Vector2.ZERO), 0.0)
	assert_eq(mix.target([_guard(Vector2(100, 0))], Vector2.ZERO), 0.0, "un garde très loin")


func test_tension_grows_as_a_guard_approaches() -> void:
	var far := mix.target([_guard(Vector2(12, 0))], Vector2.ZERO)
	var middle := mix.target([_guard(Vector2(8, 0))], Vector2.ZERO)
	var close := mix.target([_guard(Vector2(3, 0))], Vector2.ZERO)
	assert_gt(middle, far)
	assert_gt(close, middle)
	assert_eq(close, 1.0, "tout près : plein")
	assert_eq(mix.target([_guard(Vector2(13.3, 0))], Vector2.ZERO), 0.0, "au-delà de 2,2 fois la portée de vue : rien")


func test_the_most_pressing_guard_counts() -> void:
	var both := mix.target([_guard(Vector2(30, 0)), _guard(Vector2(4, 0))], Vector2.ZERO)
	assert_eq(both, mix.target([_guard(Vector2(4, 0))], Vector2.ZERO))


func test_being_in_the_gaze_is_full_tension() -> void:
	assert_eq(mix.target([_guard(Vector2(12, 0), {"sees": true})], Vector2.ZERO), 1.0)


func test_a_hunting_group_keeps_a_floor_even_far_away() -> void:
	var floor_ := float(TensionMix.data().plancher_recherche)
	assert_eq(mix.target([_guard(Vector2(50, 0), {"hunting": true})], Vector2.ZERO), floor_)


func test_hidden_hero_hears_less_tension() -> void:
	var open := mix.target([_guard(Vector2(4, 0))], Vector2.ZERO, false)
	var hidden := mix.target([_guard(Vector2(4, 0))], Vector2.ZERO, true)
	assert_lt(hidden, open)
	assert_almost_eq(hidden, open * float(TensionMix.data().cache_facteur), 0.001)


func test_level_rises_fast_and_falls_slowly_and_never_jumps() -> void:
	var rise := float(TensionMix.data().montee_s)
	var fall := float(TensionMix.data().descente_s)
	assert_almost_eq(mix.step(rise / 2.0, 1.0), 0.5, 0.001, "la moitié de la montée en la moitié du temps")
	assert_almost_eq(mix.step(rise, 1.0), 1.0, 0.001, "plafonné à la cible")
	assert_almost_eq(mix.step(fall / 2.0, 0.0), 0.5, 0.001, "la descente est plus lente")
	assert_gt(mix.level, 0.0, "pas retombée d'un coup")
	mix.step(fall, 0.0)
	assert_eq(mix.level, 0.0)


func test_the_loop_plays_only_above_the_silence_threshold_and_follows_the_level() -> void:
	assert_false(mix.audible())
	assert_eq(mix.volume_db(0.0), -60.0, "niveau nul : silence")
	mix.level = 0.01
	assert_false(mix.audible(), "sous le seuil de silence")
	mix.level = 0.5
	assert_true(mix.audible())
	assert_lt(mix.volume_db(0.5), mix.volume_db(1.0))
	assert_almost_eq(mix.volume_db(1.0), 0.0, 0.001, "plein : le volume du catalogue")
	assert_lt(mix.volume_db(0.2), mix.volume_db(0.5))


func test_a_walking_guard_close_by_is_heard_louder_than_one_far_away() -> void:
	var near := mix.footstep_closeness(_guard(Vector2(1, 0), {"moving": true}), Vector2.ZERO)
	var far := mix.footstep_closeness(_guard(Vector2(6, 0), {"moving": true}), Vector2.ZERO)
	assert_gt(near, far)
	assert_gt(far, 0.0)
	assert_eq(mix.footstep_closeness(_guard(Vector2(8, 0), {"moving": true}), Vector2.ZERO), 0.0, "hors de portée d'oreille")
	assert_eq(mix.footstep_closeness(_guard(Vector2(1, 0)), Vector2.ZERO), 0.0, "un garde immobile ne marche pas")
	assert_gt(mix.footstep_gain_db(near), mix.footstep_gain_db(far))
	assert_almost_eq(mix.footstep_gain_db(0.0), float(TensionMix.data().pas_gain_db), 0.001)
	assert_almost_eq(mix.footstep_gain_db(1.0), 0.0, 0.001)
