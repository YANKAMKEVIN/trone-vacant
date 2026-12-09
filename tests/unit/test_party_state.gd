extends GutTest
## Équipe, sac et Cauris (sauvegarde v2) : règles du dossier des systèmes et valeurs fausses.


func test_defaults_come_from_data() -> void:
	var party := PartyState.defaults()
	assert_eq(party.active, ["kame"] as Array[String])
	assert_eq(party.count("baume"), 3)
	assert_eq(party.cauris, 0)
	assert_eq(party.member_value("kame", "arme"), "lance")


func test_round_trip_keeps_everything() -> void:
	var party := PartyState.defaults()
	party.add_member("alma")
	party.set_member_value("alma", "pv", 40)
	party.add_item("tonique", 2)
	party.add_cauris(55)
	var copy := PartyState.from_dict(JSON.parse_string(JSON.stringify(party.to_dict())))
	assert_eq(copy.to_dict(), PartyState.from_dict(party.to_dict()).to_dict())
	assert_eq(copy.active, ["kame", "alma"] as Array[String])
	assert_eq(copy.member_value("alma", "pv"), 40)
	assert_eq(copy.count("tonique"), 2)
	assert_eq(copy.cauris, 55)


func test_leader_is_always_active() -> void:
	var party := PartyState.from_dict({"actifs": ["alma", "a", "b", "c"], "reserve": ["kame"]})
	assert_eq(party.active[0], "kame")
	assert_eq(party.active.size(), 4)
	assert_false(party.reserve.has("kame"))
	assert_true(party.reserve.has("c"), "le dernier actif passe en réserve")


func test_at_most_four_active_and_no_duplicates() -> void:
	var party := PartyState.from_dict({"actifs": ["kame", "a", "a", "b", "c", "d"], "reserve": ["b", "e"]})
	assert_eq(party.active, ["kame", "a", "b", "c"] as Array[String])
	assert_eq(party.reserve, ["d", "e"] as Array[String])


func test_wrong_values_fall_back() -> void:
	var party := PartyState.from_dict({
		"actifs": "kame", "reserve": [3, "", null], "membres": {"kame": {"pv": -5, "arme": 2}, "x": {}},
		"sac": {"baume": 40, "remede": -1, "tonique": "2", "grand_baume": 1.5}, "cauris": -9,
	})
	assert_eq(party.active, ["kame"] as Array[String])
	assert_eq(party.reserve.size(), 0)
	assert_eq(party.members.get("kame"), {}, "pv négatif et arme fausse oubliés")
	assert_false(party.members.has("x"), "réglages d'un absent oubliés")
	assert_eq(party.bag, {"baume": 10}, "plafond de 10, quantités fausses oubliées")
	assert_eq(party.cauris, 0)


func test_not_a_dictionary_gives_defaults() -> void:
	assert_eq(PartyState.from_dict(null).to_dict(), PartyState.defaults().to_dict())
	assert_eq(PartyState.from_dict([1, 2]).to_dict(), PartyState.defaults().to_dict())


func test_swap_and_order() -> void:
	var party := PartyState.from_dict({"actifs": ["kame", "alma"], "reserve": ["sika"]})
	assert_true(party.swap("kame", "alma"))
	assert_eq(party.active, ["alma", "kame"] as Array[String])
	assert_true(party.swap("alma", "sika"), "actif ↔ remplaçant")
	assert_eq(party.active, ["sika", "kame"] as Array[String])
	assert_eq(party.reserve, ["alma"] as Array[String])
	assert_false(party.swap("kame", "alma"), "le chef ne part jamais en réserve")
	assert_false(party.swap("kame", "inconnu"))


func test_promote_and_demote() -> void:
	var party := PartyState.from_dict({"actifs": ["kame"], "reserve": ["alma"]})
	assert_false(party.demote("kame"), "jamais le chef")
	assert_true(party.promote("alma"))
	assert_eq(party.active, ["kame", "alma"] as Array[String])
	assert_true(party.demote("alma"))
	assert_eq(party.reserve, ["alma"] as Array[String])
	for id in ["a", "b", "c"]:
		party.add_member(id)
	assert_eq(party.active.size(), 4)
	assert_false(party.promote("alma"), "plus de place")
	assert_true(party.add_member("d"))
	assert_true(party.reserve.has("d"))
	assert_false(party.add_member("d"), "déjà là")
	assert_eq(party.member_count(), 6)


func test_bag_cap_and_remove() -> void:
	var party := PartyState.from_dict({"sac": {"baume": 9}})
	assert_eq(party.add_item("baume", 5), 1, "plafond de 10 par objet")
	assert_eq(party.add_item("baume"), 0)
	assert_false(party.remove_item("baume", 11))
	assert_true(party.remove_item("baume", 10))
	assert_false(party.bag.has("baume"), "une quantité nulle disparaît du sac")
	assert_eq(party.add_item("", 1), 0)
	party.add_item("tonique", 2)
	party.add_item("remede", 1)
	assert_eq(party.item_total(), 3)


func test_cauris() -> void:
	var party := PartyState.defaults()
	party.add_cauris(30)
	party.add_cauris(-10)
	assert_eq(party.cauris, 30, "un gain négatif est ignoré")
	assert_false(party.spend_cauris(31))
	assert_true(party.spend_cauris(30))
	assert_eq(party.cauris, 0)
	party.add_cauris(PartyState.CAURIS_MAX * 2)
	assert_eq(party.cauris, PartyState.CAURIS_MAX)


func test_member_values_and_heal() -> void:
	var party := PartyState.defaults()
	assert_true(party.set_member_value("kame", "posture", "garde"))
	assert_true(party.set_member_value("kame", "pv", 12))
	assert_false(party.set_member_value("kame", "inconnu", 1))
	assert_false(party.set_member_value("absent", "pv", 1))
	party.heal_full("kame")
	assert_null(party.member_value("kame", "pv"))
	assert_eq(party.member_value("kame", "posture"), "garde")
