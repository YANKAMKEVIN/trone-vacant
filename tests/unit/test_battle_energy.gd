extends GutTest
## Énergie : 40 au départ, +10 par tour, +15 quand FRAPPER touche, +25 en DÉFENDANT, 100 au plus.

const F := preload("res://tests/helpers/battle_fixture.gd")


func test_start_turn_strike_and_defend() -> void:
	var b := F.duel({"armes": ["lance"]})
	var hero := b.find("heros")
	assert_eq(hero.energy, 40)
	b.next_turn()
	assert_eq(b.current, hero)
	assert_eq(hero.energy, 50, "+10 au début du tour")
	b.perform(BattleAction.make("technique", "heros", "frapper_lance", ["ennemi"]))
	assert_eq(hero.energy, 65, "+15 quand FRAPPER touche")
	F.act(b, "defendre", "heros")
	assert_eq(hero.energy, 90, "+25 en DÉFENDANT")
	F.act(b, "defendre", "heros")
	assert_eq(hero.energy, 100, "plafond")


func test_technique_costs_and_is_refused_without_energy() -> void:
	var b := F.duel({"armes": ["lance"], "techniques": ["percee"]})
	var hero := b.find("heros")
	hero.energy = 20
	var refused := F.act(b, "technique", "heros", "percee", ["ennemi"])
	assert_eq(refused[0]["type"], "refus")
	assert_eq(refused[0]["raison"], "Énergie insuffisante.")
	assert_eq(b.find("ennemi").hp, 200, "rien n'a changé")
	hero.energy = 30
	F.act(b, "technique", "heros", "percee", ["ennemi"])
	assert_eq(hero.energy, 5, "Percée coûte 25")


func test_energy_resets_each_battle() -> void:
	var b1 := F.duel()
	b1.find("heros").energy = 3
	var b2 := F.duel()
	assert_eq(b2.find("heros").energy, 40, "pas de ressource qui se vide sur toute une zone")


func test_recueillement_discounts_a_path_when_untouched() -> void:
	var b := F.duel({"traits": ["recueillement"], "techniques": ["soin"]})
	var hero := F.give_turn(b, "heros")
	b.focused = true
	assert_eq(b.rules.cost_of(hero, "soin"), 15, "25 − 10")
	b.focused = false
	assert_eq(b.rules.cost_of(hero, "soin"), 25)


func test_a_hit_breaks_recueillement() -> void:
	var b := F.duel({"traits": ["recueillement"]})
	var hero := b.find("heros")
	F.act(b, "technique", "ennemi", "frapper_garde", ["heros"])
	assert_false(hero.untouched)
	b.queue.now = hero.ready_at - 0.5
	b.find("ennemi").ready_at = 9999.0
	b.next_turn()
	assert_eq(b.current, hero)
	assert_false(b.focused, "il a été touché depuis son dernier tour")


func test_command_posture_feeds_the_team() -> void:
	var c := F.catalog({"chef": F.profile({"postures": ["commandement"]}), "ami": F.profile(),
		"ennemi": F.profile({"stats": {"vitesse": 1}})},
		[{"id": "chef", "posture": "commandement"}, {"id": "ami"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	var ami := b.find("ami")
	assert_almost_eq(b.speed_of(ami), 22.0, 1e-6, "Vitesse +10 %")
	assert_almost_eq(b.speed_of(b.find("chef")), 20.0, 1e-6, "pas sur lui-même")
	b.queue.now = ami.ready_at
	b.find("chef").ready_at = 9999.0
	b.next_turn()
	assert_eq(b.current, ami)
	assert_eq(ami.energy, 55, "+10 et +5 du Commandement")
