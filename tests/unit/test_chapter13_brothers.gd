extends GutTest
## Chapitre 13, lot 3 (dossier 11, section 5, étapes 6 et 7) : Koffi et Yao choisissent selon leur
## loyauté (+40 rejoint, 0 à +39 à l'écart, sous zéro Essomba), puis Sékou rapporte la fin de la
## lettre de Ndoumbé ; chapitre13.fini.


## Déroule la scène [param id] sur [param flags] comme la mise en scène (événements d'Allégeance
## appliqués) ; rend les événements vus.
func _play(id: String, flags: Dictionary) -> Array[Dictionary]:
	var runner := StoryRunner.new(StoryCatalog.shared().scene(id), flags)
	var seen: Array[Dictionary] = []
	var step := runner.start()
	for _guard in 400:
		if runner.finished:
			break
		if runner.current_kind() == "evenement":
			seen.append(step)
			var event := str(step["evenement"])
			if ProvinceEvents.handles(event):
				ProvinceEvents.apply(flags, event, step)
		step = runner.advance()
	return seen


func _joined(seen: Array[Dictionary]) -> Array:
	return seen.filter(func(e: Dictionary) -> bool: return e.evenement == "rejoint") \
		.map(func(e: Dictionary) -> String: return str(e.combattant))


func test_a_brother_chooses_by_his_loyalty() -> void:
	var savanes := ProvinceAllegiance.load_province("hautes_savanes")
	assert_eq(savanes.brother_choice({"allegeance.koffi": 40}, "koffi"), "rejoint")
	assert_eq(savanes.brother_choice({"allegeance.koffi": 39}, "koffi"), "ecart")
	assert_eq(savanes.brother_choice({"allegeance.koffi": 0}, "koffi"), "ecart")
	assert_eq(savanes.brother_choice({"allegeance.koffi": -1}, "koffi"), "essomba")
	assert_eq(savanes.brother_choice({}, "koffi"), "essomba", "départ à −20 : jamais approché")


func test_won_brothers_join_the_team() -> void:
	var flags := {"ch13.etape": "freres", "allegeance.koffi": 60, "allegeance.yao": 45}
	var seen := _play("ch13_06_freres", flags)
	assert_eq(flags["ch13.koffi"], "rejoint")
	assert_eq(flags["ch13.yao"], "rejoint")
	assert_eq(_joined(seen), ["koffi", "yao"])


func test_a_brother_apart_or_lost_never_joins() -> void:
	var flags := {"ch13.etape": "freres", "allegeance.koffi": 20}
	var seen := _play("ch13_06_freres", flags)
	assert_eq(flags["ch13.koffi"], "ecart")
	assert_eq(flags["ch13.yao"], "essomba")
	assert_eq(_joined(seen), [])


func test_sekou_brings_the_end_of_the_letter_and_ends_the_chapter() -> void:
	var flags := {"ch13.etape": "freres"}
	_play("ch13_06_freres", flags)
	assert_eq(flags["ch13.sekou"], "revenu")
	assert_true(flags.get("objet.lettre_ndoumbe", false))
	assert_true(flags.get("chapitre13.fini", false))
	assert_eq(flags["ch13.etape"], "fin")
	var text := JSON.stringify(DataFile.load_dict("res://data/recit/scenes/ch13_06_freres.json"))
	assert_true(text.contains("pas la haine"), "le texte de la lettre (dossier 11)")


func test_the_brothers_can_fight() -> void:
	var catalog := BattleCatalog.shared()
	for id in ["koffi", "yao"]:
		assert_true(catalog.fighters.has(id), id)
		for tech in catalog.fighters[id].techniques:
			assert_true(catalog.techniques.has(tech), "%s : %s" % [id, tech])


func test_the_camp_waits_for_the_palace() -> void:
	var trig: Dictionary = DataFile.load_dict("res://data/recit/declencheurs/camp_aube.ch13.json").declencheurs[0]
	assert_false(StoryScene.holds(str(trig.si), {"ch13.etape": "alarme"}))
	assert_true(StoryScene.holds(str(trig.si), {"ch13.etape": "freres"}))
	assert_false(StoryScene.holds(str(trig.si), {"ch13.etape": "fin"}), "une seule fois")
