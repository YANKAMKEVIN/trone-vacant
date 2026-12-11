extends GutTest
## Le chapitre 11, lot 2 (dossier 11, sections 2, 3 et 9) : quand la clé s'emboîte, Sika devient
## Alma sur toutes les fiches (combat, équipe, répliques, menu) ; les retrouvailles fondent les
## deux équipes en une seule, menée par Kamé ; la Lance d'orage et la Braise de vie ne s'ouvrent
## que par l'histoire, et la Lance d'orage attend la voie Foudre de Sika.

const F := preload("res://tests/helpers/battle_fixture.gd")
const XP := 41070

var saved_flags: Dictionary


func before_each() -> void:
	saved_flags = HeroNames.flags
	HeroNames.flags = {}


func after_each() -> void:
	HeroNames.flags = saved_flags


func test_sika_becomes_alma_when_the_key_clicks() -> void:
	assert_eq(HeroNames.name_of("sika", "Sika"), "Sika")
	assert_eq(TeamModel.name_of("sika"), "Sika")
	assert_eq(StoryCatalog.shared().display_name("sika"), "Sika")
	HeroNames.flags = {"alma.nommee": true}
	assert_eq(HeroNames.name_of("sika", "Sika"), "Alma")
	assert_eq(TeamModel.name_of("sika"), "Alma")
	assert_eq(StoryCatalog.shared().display_name("sika"), "Alma")
	var profile: Dictionary = BattleCatalog.shared().fighters.sika
	assert_eq(Combatant.from_profile("sika", profile, Combatant.ALLY, 0).display_name, "Alma")
	assert_eq(HeroNames.name_of("kame", "Kamé"), "Kamé", "Kamé garde son nom")
	assert_eq(TeamModel.name_of("ndeye"), "Ndèye")


func test_her_plate_changes_with_her_name() -> void:
	assert_eq(String(HeroNames.menu("sika", {}).nom), "Sika")
	var plate := HeroNames.menu("sika", {"alma.nommee": true})
	assert_eq(String(plate.nom), "Alma")
	assert_false(String(plate.objet_histoire).contains("tunique"), "la clé est réunie")
	assert_eq(String(plate.portrait), "res://assets/ui/portraits/alma.webp", "même visage")


func _state() -> GameState:
	var state := Boot.debug_state("chapitre11")
	return state


func test_the_reunion_merges_both_teams_under_kame() -> void:
	var state := _state()
	state.flags["equipe.commune"] = true
	var bag_before := int(state.party.bag.get("baume", 0)) + int((state.parties.sika.sac as Dictionary).get("baume", 0))
	assert_true(HeroSwitch.sync(state))
	var party := state.party
	assert_eq(party.chief, "kame")
	assert_eq(party.active, ["kame", "sika", "tidiane_guerrier", "nafi"] as Array[String])
	for id in ["abena", "ekwalla", "ndeye", "coumba", "yande"]:
		assert_has(party.reserve, id)
	assert_eq(int(party.members.sika.xp), XP, "Alma garde son expérience")
	assert_eq(String(party.members.sika.arme), "baton")
	assert_eq(int(party.bag.baume), mini(bag_before, PartyState.bag_max()), "les sacs s'additionnent")
	assert_eq(party.cauris, 1100)
	assert_true(state.parties.is_empty(), "plus d'équipe rangée")
	assert_false(HeroSwitch.sync(state), "une seule fois")


func test_the_reunion_merges_even_from_sikas_side() -> void:
	var state := _state()
	state.flags["heros"] = "sika"
	HeroSwitch.sync(state)
	assert_eq(state.party.chief, "sika")
	state.flags["equipe.commune"] = true
	assert_true(HeroSwitch.sync(state))
	assert_eq(state.party.chief, "kame", "Kamé mène l'équipe commune")
	assert_eq(state.party.active[0], "kame")
	assert_has(state.party.active, "sika")
	assert_true(state.parties.is_empty())


func test_the_merged_team_survives_a_save() -> void:
	var state := _state()
	state.flags["equipe.commune"] = true
	HeroSwitch.sync(state)
	var again := GameState.from_dict(state.to_dict())
	assert_eq(again.party.active, state.party.active)
	assert_eq(again.party.reserve, state.party.reserve)
	assert_eq(again.party.members.keys().size(), state.party.members.keys().size())
	assert_false(HeroSwitch.sync(again))


func test_linked_attacks_open_through_the_story() -> void:
	var before := Unlocks.locked({"prologue.fini": true})
	assert_has(before, "liee.lance_d_orage")
	assert_has(before, "liee.braise_de_vie")
	assert_has(before, "voie.foudre")
	var after := Unlocks.locked({"prologue.fini": true, "deblocage.liee.lance_d_orage": true,
		"deblocage.liee.braise_de_vie": true, "deblocage.voie.foudre": true})
	for key in ["liee.lance_d_orage", "liee.braise_de_vie", "voie.foudre"]:
		assert_does_not_have(after, key)
	var techniques := BattleCatalog.shared().techniques
	assert_eq(BattleRules.voie_key(techniques.lance_d_orage), "liee.lance_d_orage")
	assert_eq(BattleRules.voie_key(techniques.braise_de_vie), "liee.braise_de_vie")
	assert_has(techniques.braise_de_vie.participants, "sika")


func _twins() -> Battle:
	var c := F.catalog({"kame": F.profile({"armes": ["lance"], "impregnations": ["foudre", "feu"]}),
		"sika": F.profile({"techniques": ["foudre", "soin"]}), "ennemi": F.profile()},
		[{"id": "kame"}, {"id": "sika"}], [{"id": "ennemi"}, {"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	return b


func test_storm_lance_waits_for_sikas_lightning() -> void:
	var b := _twins()
	b.find("kame").imprint = "foudre"
	b.locked = ["voie.foudre"] as Array[String]
	assert_eq(F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])[0]["raison"],
		"Il manque l'imprégnation ou la voie.", "la Foudre de Sika est encore fermée")
	b.locked = ["liee.lance_d_orage"] as Array[String]
	assert_eq(F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])[0]["raison"],
		"Pas encore appris.")
	b.locked = [] as Array[String]
	var events := F.act(b, "technique", "kame", "lance_d_orage", ["ennemi#1"])
	assert_eq(F.of_type(events, "liee").size(), 1, "Kamé et Sika frappent ensemble")


func test_ember_of_life_heals_the_whole_team() -> void:
	var b := _twins()
	b.find("kame").imprint = "feu"
	b.find("kame").hp = 50
	b.find("sika").hp = 60
	var events := F.act(b, "technique", "kame", "braise_de_vie", [])
	assert_gt(b.find("kame").hp, 50)
	assert_gt(b.find("sika").hp, 60)
	assert_true(b.find("kame").has_effect("bouclier"))
	assert_eq(F.of_type(events, "liee").size(), 1)


## Le prologue reste tel qu'il a été validé : la petite Alma n'y a que la Lance d'orage.
func test_the_prologue_keeps_only_its_storm_lance() -> void:
	var techniques := BattleCatalog.shared().techniques
	assert_does_not_have(techniques.braise_de_vie.participants, "alma")


## Une attaque liée sans son partenaire dans l'équipe n'apparaît pas dans la liste.
func test_linked_attack_hidden_without_partner() -> void:
	var c := F.catalog({"kame": F.profile({"armes": ["lance"], "impregnations": ["feu"]}),
		"ennemi": F.profile()}, [{"id": "kame"}], [{"id": "ennemi"}])
	var b := Battle.create(c, "test", 1)
	b.start()
	var ids := []
	for row in BattleMenu.new(b).entries(b.find("kame"), "techniques"):
		ids.append(row.id)
	assert_does_not_have(ids, "braise_de_vie")
	assert_does_not_have(ids, "lance_d_orage")
	var twins := _twins()
	ids.clear()
	for row in BattleMenu.new(twins).entries(twins.find("kame"), "techniques"):
		ids.append(row.id)
	assert_has(ids, "braise_de_vie")
	assert_has(ids, "lance_d_orage")
