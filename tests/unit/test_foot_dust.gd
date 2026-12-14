extends GutTest
## Poussière sous les pas ([FootDust], `data/player/poussiere.json`) : un nuage tous les
## pas_marche mètres, rien à l'arrêt, en l'air ou au niveau bas ; la réserve est réutilisée.


func _dust() -> FootDust:
	var dust := FootDust.new()
	add_child_autofree(dust)
	return dust


func _walk(dust: FootDust, meters: float, running: bool = false, grounded: bool = true) -> void:
	var speed := 2.0
	var steps := int(meters / speed / 0.02)
	for i in steps:
		dust.feed(Vector3.ZERO, speed, running, grounded, 0.02)


func test_a_puff_every_stride_when_walking() -> void:
	var dust := _dust()
	_walk(dust, 1.2)
	assert_eq(dust.in_flight(), 1, "un nuage après un pas")


func test_nothing_when_still_airborne_or_disabled() -> void:
	var dust := _dust()
	for i in 200:
		dust.feed(Vector3.ZERO, 0.0, false, true, 0.02)
	assert_eq(dust.in_flight(), 0, "immobile")
	_walk(dust, 4.0, false, false)
	assert_eq(dust.in_flight(), 0, "en l'air")
	dust.enabled = false
	_walk(dust, 4.0)
	assert_eq(dust.in_flight(), 0, "niveau bas")


func test_running_strides_are_longer() -> void:
	var walk := _dust()
	var run := _dust()
	_walk(walk, 5.0)
	_walk(run, 5.0, true)
	assert_gt(walk._next, run._next, "on court, moins de nuages par mètre")


func test_pool_is_reused() -> void:
	var dust := _dust()
	for i in 20:
		dust.puff_at(Vector3(i, 0, 0))
	assert_lte(dust.get_child_count(), int(FootDust.data().reserve))


func test_splashes_use_their_own_chart_and_grow_with_strength() -> void:
	var splash := FootDust.new(true)
	add_child_autofree(splash)
	assert_eq(splash.name, "Eclaboussures")
	assert_gt(splash.get_child(0).amount, FootDust.data().particules, "gerbe plus fournie")
	var big := splash.puff_at(Vector3.ZERO, 2.0)
	assert_eq(big.scale, Vector3.ONE * 2.0)
	var small := splash.puff_at(Vector3.ZERO)
	assert_eq(small.scale, Vector3.ONE)
