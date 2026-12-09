extends GutTest
## File des tours : délai = 1000 ÷ Vitesse × poids, camps mêlés, avantage et embuscade.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _battle(hero_speed: int, foe_speed: int, opening: String = "normal") -> Battle:
	var c := F.catalog({"heros": F.profile({"stats": {"vitesse": hero_speed}}),
		"ami": F.profile({"stats": {"vitesse": hero_speed}}),
		"ennemi": F.profile({"stats": {"vitesse": foe_speed}})},
		[{"id": "heros"}, {"id": "ami"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1, opening)
	b.start()
	return b


func test_delay_follows_speed_and_weight() -> void:
	var b := _battle(40, 20)
	var hero := b.find("heros")
	assert_almost_eq(b.queue.delay(hero), 25.0, 1e-6, "1000 ÷ 40")
	assert_almost_eq(b.queue.delay(hero, "rapide"), 18.75, 1e-6, "× 0,75")
	assert_almost_eq(b.queue.delay(hero, "lourde"), 31.25, 1e-6, "× 1,25")


func test_faster_fighters_act_more_often_and_sides_mix() -> void:
	var b := _battle(40, 20)
	var order := b.turn_order(10)
	assert_eq(order.count("ennemi"), 2, "deux fois plus lent que chacun des deux héros")
	assert_ne(order.slice(0, 2), ["ennemi", "ennemi"], "pas de tour de camp")
	assert_true(order.has("heros") and order.has("ami"))


func test_preview_does_not_change_the_queue() -> void:
	var b := _battle(30, 25)
	var before := b.turn_order()
	b.turn_order(20)
	assert_eq(b.turn_order(), before)


func test_tie_goes_to_the_ally_then_slot_order() -> void:
	var b := _battle(20, 20)
	assert_eq(b.turn_order(3), ["heros", "ami", "ennemi"])


func test_weight_decides_how_far_back_an_actor_goes() -> void:
	var b := _battle(20, 20)
	var hero := b.find("heros")
	F.act(b, "defendre", "heros")
	var after_normal := hero.ready_at
	b.items["tonique"] = 1
	F.act(b, "objet", "heros", "tonique", ["heros"])
	assert_almost_eq(hero.ready_at, b.queue.now + 37.5, 1e-6, "objet = action rapide (50 × 0,75)")
	assert_almost_eq(after_normal, b.queue.now + 50.0, 1e-6, "DÉFENDRE = action normale")


func test_advantage_puts_allies_first_and_ambush_the_reverse() -> void:
	var adv := _battle(10, 40, "avantage")
	assert_eq(adv.turn_order(2), ["heros", "ami"], "avantage : l'équipe d'abord")
	var amb := _battle(40, 10, "embuscade")
	assert_eq(amb.turn_order(1), ["ennemi"], "embuscade : l'ennemi d'abord")


func test_slow_pushes_back_at_once() -> void:
	var b := _battle(20, 21)
	b.catalog.imprints["eau"]["chance"] = 1.0
	var foe := b.find("ennemi")
	b.find("heros").imprint = "eau"
	b.find("heros").weapon = "lance"
	var before := foe.ready_at - b.queue.now
	var events := F.act(b, "technique", "heros", "frapper_lance", ["ennemi"])
	assert_eq(F.of_type(events, "effet")[0]["effet"], "ralenti")
	assert_almost_eq(foe.ready_at - b.queue.now, before / 0.7, 1e-4, "−30 % de Vitesse, aussitôt")


func test_rescale_keeps_progress_proportional() -> void:
	var b := _battle(20, 20)
	var foe := b.find("ennemi")
	b.queue.now = 10.0
	foe.ready_at = 40.0
	b.queue.rescale(foe, 20.0, 10.0)
	assert_almost_eq(foe.ready_at, 70.0, 1e-6, "30 restants à vitesse moitié = 60")
