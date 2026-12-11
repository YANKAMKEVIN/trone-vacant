extends GutTest
## Le chapitre 12, lot 4 (premier volet) : les quatre quêtes communes des jumeaux ouvrent les liées
## 4, 6, 8 et 9 (dossier des systèmes). Contenu des quêtes [D] provisoire ; règles testées ici.

const F := preload("res://tests/helpers/battle_fixture.gd")
const LINKED := ["muraille_d_ekondo", "oeil_de_l_orage", "fauve_de_braise", "pas_du_buffle"]


func _twins(foe: Dictionary = {}) -> Battle:
	var c := F.catalog({"kame": F.profile({"armes": ["lance"],
		"impregnations": ["feu", "foudre", "terre"]}),
		"sika": F.profile({"techniques": ["rempart", "vision", "aile_de_brume"]}),
		"ennemi": F.profile(foe)},
		[{"id": "kame"}, {"id": "sika"}], [{"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 3)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	return b


func test_the_wall_shields_and_breaks_who_strikes_it() -> void:
	var b := _twins()
	b.find("kame").imprint = "terre"
	var foe := b.find("ennemi#1")
	var tech: Dictionary = b.catalog.techniques.frapper_garde
	var before := BattleFormula.damage(b.catalog, foe, b.find("sika"), tech, b.rng, true)
	F.act(b, "technique", "kame", "muraille_d_ekondo", [])
	assert_true(b.find("sika").has_effect("muraille"))
	var after := BattleFormula.damage(b.catalog, foe, b.find("sika"), tech, b.rng, true)
	assert_almost_eq(float(after.amount), before.amount * 0.4, 1.0, "−60 % de dégâts")
	var events: Array[Dictionary] = []
	b.resolver.hurt(b.find("sika"), 10, foe, events)
	assert_true(foe.has_effect("armure_brisee"), "qui frappe la Muraille se brise")


func test_the_storm_eye_always_crits_a_weakness() -> void:
	var b := _twins({"faiblesses": ["foudre"], "stats": {"pv": 9000}})
	b.find("kame").imprint = "foudre"
	var events := F.act(b, "technique", "kame", "oeil_de_l_orage", ["ennemi#1"])
	var hits := F.of_type(events, "degats").filter(func(e: Dictionary) -> bool:
		return e.uid == "ennemi#1")
	assert_eq(hits.size(), 1)
	assert_true(bool(hits[0].get("critique", false)), "critique assuré sur la faiblesse")


func test_ember_beast_burns_every_foe() -> void:
	var b := _twins({"stats": {"pv": 9000}})
	b.find("kame").imprint = "feu"
	F.act(b, "technique", "kame", "fauve_de_braise", [])
	assert_true(b.find("ennemi#1").has_effect("brulure"))
	assert_true(b.find("ennemi#2").has_effect("brulure"))


func test_buffalo_step_breaks_every_armour() -> void:
	var b := _twins({"stats": {"pv": 9000}})
	b.find("kame").imprint = "terre"
	var events := F.act(b, "technique", "kame", "pas_du_buffle", [])
	assert_true(b.find("ennemi#1").has_effect("armure_brisee"))
	assert_true(b.find("ennemi#2").has_effect("armure_brisee"))
	assert_eq(F.of_type(events, "recul").size(), 2)


func test_each_quest_opens_its_linked_attack() -> void:
	var flags := {"prologue.fini": true}
	var before := Unlocks.locked(flags)
	assert_has(before, "impregnation.terre")
	for id in LINKED:
		assert_has(before, "liee." + id)
		var data: Dictionary = BattleCatalog.shared().techniques[id]
		assert_eq(BattleRules.voie_key(data), "liee." + id)
	var tomb: Dictionary = DataFile.load_dict("res://data/recit/scenes/ch12_q_pierre_02.json")
	assert_true(JSON.stringify(tomb).contains("deblocage.terre"), "la pierre donne la Terre")


func test_optional_quests_never_hold_the_chapter() -> void:
	var flags := {"ch12.etape": "rallier", "ch12.aya": "faite", "ch12.awa": "faite",
		"ch12.mariam": "faite"}
	assert_true(Journey.all_settled(flags))
	var optional := Journey.quests(flags).filter(func(q: Dictionary) -> bool:
		return bool(q.facultative) and q.id in ["pierre", "orage", "fauve", "buffle"])
	assert_eq(optional.size(), 4)
	var ids: Array = Journey.destinations(flags).map(func(d: Dictionary) -> String: return d.id)
	for id in ["cercle", "paratonnerres", "lisiere", "termitieres"]:
		assert_has(ids, id)
