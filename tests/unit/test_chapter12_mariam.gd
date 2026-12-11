extends GutTest
## Le chapitre 12, lot 3 : Mariam (dossier 11, section 4). La quête presse (délai en voyages,
## décision [D] en attendant Kevin), les liées 3 et 5 (Brume du fleuve, Lame fantôme), Bakary au
## camp, la fin du chapitre quand les trois quêtes sont réglées.

const F := preload("res://tests/helpers/battle_fixture.gd")
const AFTER_AWA := {"ch12.etape": "rallier", "voyage.carte": true, "ch12.aya": "faite",
	"ch12.awa": "faite"}


func _flags(extra: Dictionary = {}) -> Dictionary:
	var flags := AFTER_AWA.duplicate()
	flags.merge(extra, true)
	return flags


func test_no_deadline_before_awa() -> void:
	var flags := {"ch12.etape": "rallier"}
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), -1)
	assert_eq(QuestDeadlines.on_travel(flags, "source"), {})


func test_each_other_trip_costs_a_day() -> void:
	var flags := _flags()
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), 3)
	flags.merge(QuestDeadlines.on_travel(flags, "camp_aube"), true)
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), 2)
	assert_eq(QuestDeadlines.on_travel(flags, "capitale"), {}, "aller à la capitale ne coûte rien")
	flags.merge(QuestDeadlines.on_travel(flags, "source"), true)
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), 1)
	flags.merge(QuestDeadlines.on_travel(flags, "camp_aube"), true)
	assert_eq(str(flags["ch12.mariam"]), "ratee")
	assert_eq(Journey.quest_state(flags, "mariam"), Journey.QuestState.MISSED)
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), -1, "le délai ne court plus")


func test_the_deadline_stops_once_inside() -> void:
	var flags := _flags({"ch12.mariam": "toits"})
	assert_eq(QuestDeadlines.days_left(flags, "mariam"), -1)
	assert_eq(QuestDeadlines.on_travel(flags, "camp_aube"), {})


func test_deadline_data_is_sound() -> void:
	assert_eq(QuestDeadlines.problems(), [] as Array[String])


func test_the_capital_opens_with_awa() -> void:
	var closed := Journey.destinations({"ch12.etape": "rallier", "voyage.carte": true})
	var open := Journey.destinations(_flags())
	var find := func(list: Array[Dictionary]) -> Dictionary:
		for d in list:
			if d.id == "capitale":
				return d
		return {}
	assert_false(bool(find.call(closed).ouverte), "seule Awa connaît le chemin")
	assert_true(bool(find.call(open).ouverte))


func test_the_map_shows_the_days_left() -> void:
	var state := GameState.new()
	state.flags = _flags({"ch12.mariam_jours": 2})
	var screen := JourneyScreen.create(state, true)
	add_child_autofree(screen)
	await wait_physics_frames(2)
	var row := screen.quest_rows.get("mariam") as Label
	assert_not_null(row)
	assert_string_contains(row.text, Journey.text("delai_1"))


func _twins(foe: Dictionary = {}) -> Battle:
	var c := F.catalog({"kame": F.profile({"armes": ["sabre"], "impregnations": ["eau", "vent"]}),
		"sika": F.profile({"techniques": ["voile"]}), "ennemi": F.profile(foe)},
		[{"id": "kame"}, {"id": "sika"}], [{"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	return b


func test_river_mist_veils_the_team_and_slows_the_foes() -> void:
	var b := _twins()
	b.find("kame").imprint = "eau"
	var events := F.act(b, "technique", "kame", "brume_du_fleuve", [])
	assert_eq(F.of_type(events, "liee").size(), 1)
	assert_true(b.find("kame").has_effect("voile"))
	assert_true(b.find("sika").has_effect("voile"))
	assert_true(b.find("ennemi#1").has_effect("ralenti"))
	assert_true(b.find("ennemi#2").has_effect("ralenti"))


func test_phantom_blade_strikes_four_times_without_riposte() -> void:
	var b := _twins({"stats": {"pv": 5000}})
	b.find("kame").imprint = "vent"
	var foe := b.find("ennemi#1")
	var events: Array[Dictionary] = []
	b.status.apply(foe, foe, "riposte", 1.0, events)
	events = F.act(b, "technique", "kame", "lame_fantome", ["ennemi#1"])
	assert_eq(F.of_type(events, "liee").size(), 1)
	assert_eq(F.of_type(events, "degats").filter(func(e: Dictionary) -> bool:
		return e.uid == "ennemi#1").size(), 4, "quatre coups")
	assert_eq(F.of_type(events, "riposte").size(), 0, "aucun coup ne peut être contré")


func test_the_mariam_quest_opens_both_linked_attacks() -> void:
	var before := Unlocks.locked({"prologue.fini": true})
	for key in ["liee.brume_du_fleuve", "liee.lame_fantome"]:
		assert_has(before, key)
	var after := Unlocks.locked({"prologue.fini": true, "deblocage.liee.brume_du_fleuve": true,
		"deblocage.liee.lame_fantome": true})
	for key in ["liee.brume_du_fleuve", "liee.lame_fantome"]:
		assert_does_not_have(after, key)


func _fin_condition() -> String:
	for t: Dictionary in DataFile.load_dict("res://data/recit/declencheurs/camp_aube.json").declencheurs:
		if t.id == "fin":
			return str(t.si)
	return ""


func test_the_chapter_ends_when_the_three_quests_are_settled() -> void:
	var si := _fin_condition()
	assert_false(StoryScene.holds(si, _flags()), "Mariam attend")
	var freed := _flags({"ch12.mariam": "faite", "recit.ch12_bakary_camp": true})
	assert_true(StoryScene.holds(si, freed))
	assert_true(Journey.all_settled(freed))
	var missed := _flags({"ch12.mariam": "ratee", "recit.ch12_mariam_ratee": true})
	assert_true(StoryScene.holds(si, missed), "Mariam ratée ferme aussi le chapitre")
	missed["chapitre12.fini"] = true
	assert_false(StoryScene.holds(si, missed), "une seule fois")


func test_bakary_keeps_his_promise_only_if_mariam_is_free() -> void:
	var scene := DataFile.load_dict("res://data/recit/scenes/ch12_bakary_camp.json")
	assert_true(JSON.stringify(scene).contains("bakary.change_de_camp"))
	for t: Dictionary in DataFile.load_dict("res://data/recit/declencheurs/camp_aube.json").declencheurs:
		if t.id == "bakary":
			assert_eq(str(t.si), "ch12.mariam=faite")
