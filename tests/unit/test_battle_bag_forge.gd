extends GutTest
## Le combat et la partie : les objets viennent du sac (en plus de ceux que la rencontre prête),
## ce qui a été pris au sac en est retiré ; la torche de résine se lance sur un ennemi ; une arme
## forgée frappe plus fort ([member Battle.forge]).

const F := preload("res://tests/helpers/battle_fixture.gd")


func _party(bag: Dictionary) -> PartyState:
	return PartyState.from_dict({"actifs": ["kame"], "membres": {}, "sac": bag})


func test_battle_items_are_the_loan_plus_the_bag() -> void:
	var catalog := BattleCatalog.shared()
	var party := _party({"baume": 2, "torche_resine": 1, "resine_pin": 3})
	var items := BattleBag.merge({"baume": 1, "tonique": 1}, party, catalog)
	assert_eq(items, {"baume": 3, "tonique": 1, "torche_resine": 1},
		"la résine ne se sert pas en combat")


func test_loaned_items_go_first_and_the_rest_leaves_the_bag() -> void:
	var catalog := BattleCatalog.shared()
	var party := _party({"baume": 2, "torche_resine": 1})
	var loan := {"baume": 1}
	# Deux baumes et la torche utilisés : un baume prêté, un du sac, la torche du sac.
	var taken := BattleBag.settle(party, loan, {"baume": 1, "torche_resine": 0}, catalog)
	assert_eq(taken, {"baume": 1, "torche_resine": 1})
	assert_eq(party.count("baume"), 1)
	assert_eq(party.count("torche_resine"), 0)


func test_only_the_loan_used_keeps_the_bag_whole() -> void:
	var catalog := BattleCatalog.shared()
	var party := _party({"baume": 2})
	assert_eq(BattleBag.settle(party, {"baume": 1}, {"baume": 2}, catalog), {})
	assert_eq(party.count("baume"), 2)
	assert_eq(BattleBag.settle(null, {}, {}, catalog), {})


func test_a_resin_torch_is_thrown_at_an_enemy_with_fire() -> void:
	var c := F.catalog({"heros": F.profile(), "ennemi": F.profile()}, [{"id": "heros"}],
		[{"id": "ennemi"}], false, {"torche_resine": 1})
	var b := Battle.create(c, "test", 1)
	b.start()
	F.give_turn(b, "heros")
	var refused := b.perform(BattleAction.make("objet", "heros", "torche_resine", ["heros"]))
	assert_eq(refused[0]["raison"], "Choisis un ennemi.", "pas sur un allié")
	var events := F.act(b, "objet", "heros", "torche_resine", ["ennemi"])
	var hits := F.of_type(events, "degats")
	assert_eq(hits.size(), 1)
	assert_eq(hits[0]["uid"], "ennemi")
	assert_eq(F.of_type(events, "action")[0]["technique"], "lancer_torche")
	assert_eq(int(b.items["torche_resine"]), 0)


func test_the_menu_offers_enemies_for_a_torch() -> void:
	var c := F.catalog({"heros": F.profile(), "ennemi": F.profile()}, [{"id": "heros"}],
		[{"id": "ennemi"}], false, {"torche_resine": 1})
	var b := Battle.create(c, "test", 1)
	b.start()
	var menu := BattleMenu.new(b)
	var hero := b.find("heros")
	assert_eq(menu.target_mode(hero, "objet", "torche_resine"), "ennemi")
	assert_eq(menu.target_choices(hero, "objet", "torche_resine"), ["ennemi"] as Array[String])


func test_a_forged_weapon_strikes_harder() -> void:
	var hero := F.profile({"armes": ["lance"]})
	var c := F.catalog({"heros": hero, "ennemi": F.profile()}, [{"id": "heros"}], [{"id": "ennemi"}])
	var plain := Battle.create(c, "test", 3)
	plain.start()
	var forged := Battle.create(c, "test", 3)
	forged.forge = {"heros": {"lance": CraftCatalog.shared().power_mult(2)}}
	forged.start()
	var base := int(plain.resolver.technique_for(plain.find("heros"), "frapper_lance").puissance)
	var up := int(forged.resolver.technique_for(forged.find("heros"), "frapper_lance").puissance)
	assert_eq(up, roundi(base * CraftCatalog.shared().power_mult(2)))
	var d1 := int(F.of_type(F.act(plain, "technique", "heros", "frapper_lance", ["ennemi"]), "degats")[0]["montant"])
	var d2 := int(F.of_type(F.act(forged, "technique", "heros", "frapper_lance", ["ennemi"]), "degats")[0]["montant"])
	assert_gt(d2, d1, "même graine, plus de dégâts")
	assert_eq(int(forged.resolver.technique_for(forged.find("ennemi"), "frapper_lance").puissance), base,
		"les ennemis ne profitent pas de la forge")


func test_battle_scene_reads_forge_ranks_from_the_party() -> void:
	var party := _party({})
	party.set_rank("kame", "lance", 1)
	assert_eq(BattleScene.forge_mults(party), {"kame": {"lance": CraftCatalog.shared().power_mult(1)}})
