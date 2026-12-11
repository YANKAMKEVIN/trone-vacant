extends GutTest


func test_bot_uses_existing_items_to_heal_and_cannot_repeat_for_free() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 1)
	var before := party.count("baume")
	assert_true(BotCare.heal(party, {"deblocage.objets": true}))
	assert_gt(TeamModel.pv(party, "kame"), 1)
	assert_lt(party.count("baume"), before)
	assert_false(BotCare.heal(party, {"deblocage.objets": true}))


func test_bot_cannot_use_locked_items() -> void:
	var party := PartyState.defaults()
	party.set_member_value("kame", "pv", 1)
	assert_false(BotCare.heal(party, {"prologue.fini": true}))
	assert_eq(party.member_value("kame", "pv"), 1)


func test_bot_keeps_items_when_lightly_hurt() -> void:
	# Bogue du banc du foyer : Kamé un peu blessé, le bot mangeait les baumes fabriqués.
	var party := PartyState.defaults()
	var max_pv := TeamModel.max_pv("kame", party)
	party.set_member_value("kame", "pv", int(ceil(max_pv * BotCare.SEUIL)))
	var before := party.count("baume")
	assert_false(BotCare.heal(party, {"deblocage.objets": true}))
	assert_eq(party.count("baume"), before)
