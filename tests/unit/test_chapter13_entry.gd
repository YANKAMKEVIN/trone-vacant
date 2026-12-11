extends GutTest
## Chapitre 13, lot 1 (dossier 11, section 5, étapes 1 à 3) : la preuve (liée 10, Pas d'avance),
## la porte du fleuve à rebours, le couloir des servantes et sa garde (liée 11, Bouclier d'orage).

const F := preload("res://tests/helpers/battle_fixture.gd")


func _twins(foe: Dictionary = {}) -> Battle:
	var c := F.catalog({"kame": F.profile({"armes": ["sabre"], "impregnations": ["vent", "foudre"]}),
		"sika": F.profile({"techniques": ["vision", "rempart"]}), "nafi": F.profile(),
		"ennemi": F.profile(foe)},
		[{"id": "kame"}, {"id": "sika"}, {"id": "nafi"}], [{"id": "ennemi"}, {"id": "ennemi"}])
	var b := Battle.create(c, "test", 5)
	b.start()
	b.find("kame").energy = 100
	b.find("sika").energy = 100
	return b


func test_pas_d_avance_reveals_every_foe_and_hurries_the_team() -> void:
	var b := _twins({"faiblesses": ["feu"]})
	b.find("kame").imprint = "vent"
	var events := F.act(b, "technique", "kame", "pas_d_avance", [])
	assert_eq(F.of_type(events, "liee").size(), 1)
	assert_true(F.of_type(events, "avance").size() >= 1, "l'équipe avance dans la file")
	var shown: Array = F.of_type(events, "revele").map(func(e: Dictionary) -> String: return e.uid)
	assert_has(shown, "ennemi#1")
	assert_has(shown, "ennemi#2")
	assert_true(b.bestiary.has("ennemi"), "le bestiaire retient la faiblesse")


func test_storm_shield_strikes_back_at_attackers() -> void:
	var b := _twins()
	b.find("kame").imprint = "foudre"
	F.act(b, "technique", "kame", "bouclier_d_orage", [])
	var sika := b.find("sika")
	assert_true(sika.has_effect("bouclier"))
	assert_true(sika.has_effect("orage"))
	var foe := b.find("ennemi#1")
	var hp := foe.hp
	var events: Array[Dictionary] = []
	b.resolver.hurt(sika, 10, foe, events)
	assert_lt(foe.hp, hp, "foudroyé en frappant")
	assert_eq(F.of_type(events, "degats").filter(func(e: Dictionary) -> bool:
		return e.get("cause", "") == "orage").size(), 1)


func test_the_chapter_opens_on_the_proof() -> void:
	var trig := {}
	for t: Dictionary in DataFile.load_dict("res://data/recit/declencheurs/camp_aube.json").declencheurs:
		if t.id == "ch13":
			trig = t
	assert_false(trig.is_empty())
	assert_false(StoryScene.holds(str(trig.si), {"ch12.etape": "rallier"}))
	assert_true(StoryScene.holds(str(trig.si), {"chapitre12.fini": true}))
	var ids: Array = Journey.destinations({"ch13.etape": "preuve", "voyage.carte": true}) \
		.map(func(d: Dictionary) -> String: return d.id)
	assert_has(ids, "mbanda")


func test_the_proof_and_the_corridor_open_their_linked_attacks() -> void:
	var before := Unlocks.locked({"prologue.fini": true})
	for key in ["liee.pas_d_avance", "liee.bouclier_d_orage"]:
		assert_has(before, key)
	var proof := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_01_preuve.json"))
	assert_true(proof.contains("deblocage.liee.pas_d_avance"))
	assert_true(proof.contains("preuve.sage_femme"))
	var guard := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_03_garde.json"))
	assert_true(guard.contains("deblocage.liee.bouclier_d_orage"))


func test_stealth_passes_exist_only_in_chapter_13() -> void:
	for place in ["jardins_fleuve", "couloir_sans_lune"]:
		var data := DataFile.load_dict("res://data/recit/discretion/%s.json" % place)
		assert_true(str(data.si).begins_with("ch13.etape="), place)
		assert_false(StoryScene.holds(str(data.si), {"prologue.en_cours": true}))


func test_the_corridor_hides_no_child_anymore() -> void:
	var place := DataFile.load_dict("res://data/lieux/couloir_sans_lune.json")
	for p: Dictionary in place.props:
		if str(p.id).begins_with("jarre"):
			assert_gt(float(p.position[0]), 0.0, "les jarres de l'ouest sont rangées")
