extends GutTest
## Chapitre 13, lot 2 (dossier 11, section 5, étapes 4 et 5) : la chambre scellée (testament,
## Souffle du roi, liée 14 Garde du roi), Bûcher jumeau (liée 12) au feu de camp, l'alarme et
## Tourbillon (liée 13) contre la garde d'Akissi dans la salle du trône.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _pair(imprint: String, voie: String, allies: int = 1) -> Battle:
	var team: Array = [{"id": "kame"}, {"id": "sika"}]
	var fighters := {"kame": F.profile({"armes": ["sabre"],
			"impregnations": ["feu", "vent", "souffle_du_roi"]}),
		"sika": F.profile({"techniques": [voie]}), "ennemi": F.profile()}
	for i in allies:
		fighters["allie%d" % i] = F.profile()
		team.append({"id": "allie%d" % i})
	var b := Battle.create(F.catalog(fighters, team, [{"id": "ennemi"}, {"id": "ennemi"}]), "test", 3)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	b.find("kame").imprint = imprint
	return b


func test_twin_pyre_burns_and_binds_every_foe() -> void:
	var b := _pair("feu", "lien")
	var events := F.act(b, "technique", "kame", "bucher_jumeau", [])
	assert_eq(F.of_type(events, "liee").size(), 1)
	for uid in ["ennemi#1", "ennemi#2"]:
		var foe := b.find(uid)
		assert_true(foe.has_effect("brulure"), uid)
		assert_true(foe.has_effect("lie"), uid)


func test_whirlwind_strikes_every_foe_twice() -> void:
	var b := _pair("vent", "lien")
	var events := F.act(b, "technique", "kame", "tourbillon", [])
	assert_eq(F.of_type(events, "liee").size(), 1)
	for uid in ["ennemi#1", "ennemi#2"]:
		var hits := F.of_type(events, "degats").filter(func(e: Dictionary) -> bool:
			return e.get("uid", "") == uid and e.get("cause", "") == "")
		assert_eq(hits.size(), 2, uid)


func test_kings_guard_raises_every_fallen_once_per_battle() -> void:
	var b := _pair("souffle_du_roi", "rempart", 2)
	b.find("allie0").hp = 0
	b.find("allie1").hp = 0
	F.act(b, "technique", "kame", "garde_du_roi", [])
	assert_true(b.find("allie0").is_up(), "le premier tombé se relève")
	assert_true(b.find("allie1").is_up(), "le second aussi")
	assert_true(b.find("sika").has_effect("muraille"), "l'équipe est protégée")
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	assert_ne(b.rules.technique_reason(b.find("kame"), "garde_du_roi"), "", "une fois par combat")


func test_the_sealed_room_opens_the_kings_breath() -> void:
	var before := Unlocks.locked({"prologue.fini": true})
	for key in ["impregnation.souffle_du_roi", "liee.garde_du_roi", "liee.bucher_jumeau", "liee.tourbillon"]:
		assert_has(before, key)
	var room := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_04_chambre.json"))
	for flag in ["objet.testament", "objet.lettre_essomba", "deblocage.souffle_du_roi",
			"deblocage.liee.garde_du_roi", "ch13.etape"]:
		assert_true(room.contains(flag), flag)
	var fire := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_01_serment.json"))
	assert_true(fire.contains("deblocage.liee.bucher_jumeau"))
	var akissi := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_05_akissi.json"))
	assert_true(akissi.contains("deblocage.liee.tourbillon"))
	assert_true(akissi.contains("akissi.a_vu_preuve"))


func test_the_throne_room_forgets_the_prologue_in_chapter_13() -> void:
	var flags := {"prologue.fini": true, "ch13.etape": "alarme", "eclairage": "nuit"}
	for t: Dictionary in DataFile.load_dict("res://data/recit/declencheurs/salle_du_trone.json").declencheurs:
		assert_false(StoryScene.holds(str(t.get("si", "")), flags), "%s se tait" % t.id)
	var akissi := {}
	for t: Dictionary in DataFile.load_dict(
			"res://data/recit/declencheurs/salle_du_trone.ch13.json").declencheurs:
		if t.id == "akissi":
			akissi = t
	assert_false(akissi.is_empty())
	assert_false(StoryScene.holds(str(akissi.si), flags), "pas avant l'alarme")
	flags["recit.ch13_05_alarme"] = true
	assert_true(StoryScene.holds(str(akissi.si), flags))


func test_the_throne_trial_still_runs_before_chapter_13() -> void:
	for t: Dictionary in DataFile.load_dict("res://data/recit/declencheurs/salle_du_trone.json").declencheurs:
		if t.id == "trone":
			assert_true(StoryScene.holds(str(t.si), {}), "l'essai du trône reste ouvert")
