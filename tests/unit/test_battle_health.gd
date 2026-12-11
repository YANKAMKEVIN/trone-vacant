extends GutTest


func test_saved_hp_are_used_at_entry_and_clamped_to_current_maximum() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 1)
	var scene := BattleScene.create("essai_gardes", 3, "normal", true, 60.0, party)
	assert_eq(scene.battle.find("kame").hp, 1)
	scene.stage.free()
	scene.free()
	party.set_member_value("kame", "pv", 99999)
	scene = BattleScene.create("essai_gardes", 3, "normal", true, 60.0, party)
	assert_eq(scene.battle.find("kame").hp, scene.battle.find("kame").max_hp)
	scene.stage.free()
	scene.free()


func test_victory_and_flight_store_hp_but_real_defeat_keeps_checkpoint() -> void:
	var party := PartyState.defaults()
	for outcome in ["victoire", "fuite"]:
		BattleHealth.settle(party, {"resultat": outcome, "equipe": [{"id": "kame", "pv": 14}]})
		assert_eq(party.member_value("kame", "pv"), 14)
		party.set_member_value("kame", "pv", 77)
	BattleHealth.settle(party, {"resultat": "defaite", "equipe": [{"id": "kame", "pv": 0}]})
	assert_eq(party.member_value("kame", "pv"), 77)


func test_non_members_do_not_pollute_party_and_reserve_keeps_its_hp() -> void:
	var party := PartyState.defaults()
	party.add_member("tidiane")
	party.set_member_value("tidiane", "pv", 31)
	BattleHealth.settle(party, {"resultat": "victoire", "equipe": [{"id": "intrus", "pv": 9}]})
	assert_false(party.members.has("intrus"))
	assert_eq(party.member_value("tidiane", "pv"), 31)


func test_training_loss_preserves_the_health_before_the_exercise() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 77)
	BattleHealth.settle(party, {"resultat": "defaite", "entrainement": true,
		"equipe": [{"id": "kame", "pv": 0}]})
	assert_eq(party.member_value("kame", "pv"), 77)


func test_training_starts_fresh_without_changing_saved_health() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 1)
	var scene := BattleScene.create("ch1_tidiane_1", 3, "normal", true, 60.0, party)
	assert_eq(scene.battle.find("kame").hp, scene.battle.find("kame").max_hp)
	assert_eq(party.member_value("kame", "pv"), 1)
	scene.stage.free()
	scene.free()
