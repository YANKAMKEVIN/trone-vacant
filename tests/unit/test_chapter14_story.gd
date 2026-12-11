extends GutTest
## Le récit du chapitre 14 (dossier 11, sections 6.1 à 6.3) : le conseil, la plaine, la brèche,
## la porte du fleuve et la jonction. Les voix sont connues ; la fin s'écrit avant la brèche ;
## à la jonction, l'être cher tombe dans le prix fort, est blessé et se relève dans les deux
## autres fins ; personne ne tombe s'il n'y a pas d'être cher ; les noms sont remplis.

const ORDER: Array[String] = ["ch14_01_conseil", "ch14_02_plaine", "ch14_03_breche", "ch14_04_porte",
	"ch14_05_jonction"]


func _steps(id: String) -> Array:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id).etapes


## Joue [param id] avec [param flags] (première option à chaque choix) ; rend les étapes montrées.
func _play(id: String, flags: Dictionary) -> Array[Dictionary]:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(id), flags)
	var shown: Array[Dictionary] = []
	var step := runner.start()
	var guard := 0
	while not step.is_empty() and guard < 400:
		guard += 1
		shown.append(step)
		if StoryScene.kind_of(step) == "lieu":
			break
		step = runner.choose(0) if StoryScene.kind_of(step) == "choix" else runner.advance()
	return shown


func _events(shown: Array[Dictionary]) -> Array[String]:
	var out: Array[String] = []
	for s in shown:
		if s.has("evenement"):
			out.append(str(s.evenement))
	return out


func test_every_scene_exists_and_speakers_are_known() -> void:
	var people: Dictionary = DataFile.load_dict("res://data/recit/personnages.json").personnages
	for id in ORDER:
		assert_true(StoryCatalog.shared().has_scene(id), id)
		for step: Dictionary in _steps(id):
			if step.has("dit"):
				assert_true(people.has(step.dit), "%s : %s" % [id, step.dit])


func test_the_ending_is_written_before_the_breach() -> void:
	var plaine := _events(_play("ch14_02_plaine", {"ch14.ouvre": "kame", "bakary.change_de_camp": true}))
	assert_true(plaine.has("fin"), "la plaine finit par la fin")
	assert_lt(plaine.find("rejonction"), plaine.find("fin"), "les fronts se rejoignent avant")
	var breche := _events(_play("ch14_03_breche", {}))
	assert_eq(breche[0], "fin", "un rechargement à la brèche relit la fin")


func test_the_dear_one_falls_only_in_the_high_price() -> void:
	var prix := _play("ch14_05_jonction", {"fin.issue": "prix_fort", "fin.etre_cher": "ndeye",
		"fin.etre_cher_blesse": ""})
	assert_true(_events(prix).has("tombe"))
	for issue in ["couronnement", "exil"]:
		var shown := _play("ch14_05_jonction", {"fin.issue": issue, "fin.etre_cher": "",
			"fin.etre_cher_blesse": "abena"})
		assert_false(_events(shown).has("tombe"), issue)
		assert_true(JSON.stringify(shown).contains("fin.etre_cher_blesse"), "%s : blessé" % issue)
	var nobody := _play("ch14_05_jonction", {"fin.issue": "exil", "fin.etre_cher": "",
		"fin.etre_cher_blesse": ""})
	assert_false(JSON.stringify(nobody).contains("{nom:"), "personne : aucune ligne à nom")


func test_the_junction_hands_over_to_the_palace() -> void:
	var flags := {"fin.issue": "exil", "fin.etre_cher": "", "fin.etre_cher_blesse": "coumba"}
	_play("ch14_05_jonction", flags)
	assert_eq(str(flags.get("ch14.siege", "")), "fini")
	assert_eq(str(flags.get("ch14.etape", "")), "palais")


func test_names_are_filled_and_never_left_raw() -> void:
	var catalog := StoryCatalog.shared()
	var display := func(id: String) -> String: return StoryText.person(id, catalog)
	var text := StoryText.fill("{nom:fin.etre_cher}, reste avec nous.", {"fin.etre_cher": "ndeye"}, display)
	assert_false(text.contains("{"), text)
	assert_true(text.begins_with(catalog.display_name("ndeye")), text)
	assert_eq(StoryText.fill("{nom:fin.etre_cher}", {}, display), "quelqu'un")
	assert_ne(StoryText.person("tidiane_guerrier", catalog), "tidiane_guerrier", "un nom, pas un identifiant")
