extends GutTest
## La Maîtrise de Sika (dossier des systèmes, section Maîtrise) : une branche par voie, de trois
## crans (la 2e et la 3e technique de la voie, puis un renfort) ; une branche n'apparaît qu'une
## fois la Maîtrise des voies ouverte (chapitre 4, au Bassin) et sa voie débloquée par l'histoire.

const VOIES: Array[String] = ["soin", "vision", "rempart", "voile", "lien", "foudre"]

var mastery: Mastery
var techniques: Dictionary


func before_all() -> void:
	mastery = Mastery.shared()
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func test_one_branch_per_voie_with_two_techniques_then_a_boost() -> void:
	for voie in VOIES:
		var crans := mastery.crans("sika_" + voie)
		assert_eq(crans.size(), 3, voie)
		for i in 2:
			var tech := String(crans[i].effet.get("technique", ""))
			assert_eq(String(techniques.get(tech, {}).get("voie", "")), voie, "%s : %s" % [voie, tech])
		assert_eq(String(crans[2].effet.type), "stat", "%s : renfort" % voie)


func test_a_branch_opens_with_the_mastery_and_its_voie() -> void:
	assert_eq(mastery.open_branches("sika", {"deblocage.voie.soin": true}), [] as Array[String])
	var flags := {"deblocage.maitrise.voies": true, "deblocage.voie.soin": true,
		"deblocage.voie.vision": true}
	var open := mastery.open_branches("sika", flags)
	assert_has(open, "sika_soin")
	assert_has(open, "sika_vision")
	assert_does_not_have(open, "sika_voile", "le Voile attend son fragment (chapitre 6)")


func test_the_basin_opens_the_mastery_screen_too() -> void:
	var scene := DataFile.load_dict("res://data/recit/scenes/ch4_02_maitrise.json")
	var posed := {}
	for step: Dictionary in scene.etapes:
		posed.merge(step.get("pose", {}))
	assert_true(posed.get("deblocage.maitrise", false))
	assert_true(posed.get("deblocage.maitrise.voies", false))


func test_mastery_data_is_valid() -> void:
	assert_eq(mastery.validate(BattleCatalog.shared()), [] as Array[String])
