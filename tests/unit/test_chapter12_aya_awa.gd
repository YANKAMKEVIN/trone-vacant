extends GutTest
## Le chapitre 12, lot 2 : Alma revoit Mère Aya au tombeau des Veilleuses (liée 7, Source des
## Veilleuses) et Awa rejoint l'équipe au faubourg des teinturiers.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _source() -> Battle:
	var c := F.catalog({"kame": F.profile({"armes": ["lance"], "impregnations": ["eau"]}),
		"sika": F.profile({"techniques": ["soin"]}), "nafi": F.profile(), "tidiane": F.profile(),
		"ennemi": F.profile()},
		[{"id": "kame"}, {"id": "sika"}, {"id": "nafi"}, {"id": "tidiane"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	b.find("kame").imprint = "eau"
	return b


func test_the_source_heals_purifies_and_wakes_one() -> void:
	var b := _source()
	var kame := b.find("kame")
	var sika := b.find("sika")
	kame.hp = 60
	var events: Array[Dictionary] = []
	assert_true(b.status.apply(b.find("ennemi"), sika, "brulure", 1.0, events))
	b.find("nafi").hp = 0
	b.find("tidiane").hp = 0
	events = F.act(b, "technique", "kame", "source_des_veilleuses", [])
	assert_eq(F.of_type(events, "liee").size(), 1, "Kamé et Alma ensemble")
	assert_gt(kame.hp, 60, "elle soigne")
	assert_false(sika.has_effect("brulure"), "elle Purifie")
	var up := int(b.find("nafi").is_up()) + int(b.find("tidiane").is_up())
	assert_eq(up, 1, "un seul tombé se relève")


func test_the_source_waits_for_the_tomb() -> void:
	var before := Unlocks.locked({"prologue.fini": true})
	assert_has(before, "liee.source_des_veilleuses")
	var after := Unlocks.locked({"prologue.fini": true, "deblocage.liee.source_des_veilleuses": true})
	assert_does_not_have(after, "liee.source_des_veilleuses")
	var tech: Dictionary = BattleCatalog.shared().techniques.source_des_veilleuses
	assert_eq(BattleRules.voie_key(tech), "liee.source_des_veilleuses")
	var tomb := DataFile.load_dict("res://data/recit/scenes/ch12_aya_03_tombeau.json")
	assert_true(JSON.stringify(tomb).contains("deblocage.liee.source_des_veilleuses"),
		"le tombeau ouvre la liée")


func test_awa_joins_at_the_leaders_level() -> void:
	var party := PartyState.defaults()
	var progress := PartyProgress.new()
	party.set_member_value("kame", "xp", progress.rules.xp_for(30))
	assert_true(PartyEvents.apply(party, "rejoint", {"combattant": "awa", "niveau_relatif": 0}, progress))
	assert_true(party.has_member("awa"))
	assert_eq(progress.level(party, "awa"), 30)
	var awa: Dictionary = BattleCatalog.shared().fighters.awa
	assert_has(awa.armes, "dagues")
	for id in awa.techniques:
		assert_true(BattleCatalog.shared().techniques.has(id), "technique %s connue" % id)


func test_the_quests_settle_one_by_one() -> void:
	var flags := {"ch12.etape": "rallier", "voyage.carte": true}
	var ids: Array = Journey.destinations(flags).map(func(d: Dictionary) -> String: return d.id)
	for id in ["camp_aube", "source", "faubourgs"]:
		assert_has(ids, id)
	assert_eq(Journey.quest_state(flags, "aya"), Journey.QuestState.OPEN)
	flags["ch12.aya"] = "faite"
	flags["ch12.awa"] = "faite"
	assert_eq(Journey.quest_state(flags, "aya"), Journey.QuestState.DONE)
	assert_eq(Journey.quest_state(flags, "awa"), Journey.QuestState.DONE)
	assert_false(Journey.all_settled(flags), "Mariam attend encore")


## Bogue : partie lancée au chapitre 12, l'arrivée du prologue aux portes se rejouait.
func test_prologue_triggers_stay_in_the_prologue() -> void:
	for place in ["portes_veilleuses", "jardins_fleuve"]:
		var path := "res://data/recit/declencheurs/%s.json" % place
		for t: Dictionary in DataFile.load_dict(path).get("declencheurs", []):
			if String(t.get("recit", "")).begins_with("prologue_"):
				assert_true(String(t.get("si", "")).contains("!prologue.fini"),
					"%s : %s se garde du prologue fini" % [place, t.get("id")])
