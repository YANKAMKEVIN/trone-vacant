extends GutTest
## Le retour du chapitre 12 ne doit pas réattribuer au héros la corde tranchée par Abena au 7.


func after_each() -> void:
	I18n.set_language("fr")


func test_second_chance_remembers_the_new_oath_without_repeating_the_gallows_action() -> void:
	for language: String in ["fr", "en"]:
		I18n.set_language(language)
		var flags := {"ch7.gibet": "decroche", "serment.collines_de_fer": "refuse"}
		assert_true(ProvinceEvents.apply(flags, "seconde_chance", {"province": "collines_de_fer"}))
		var province := ProvinceAllegiance.load_province("collines_de_fer")
		var lines := province.mattered(flags)
		assert_eq(lines.size(), 1)
		assert_false(lines[0].to_lower().contains("gib"),
			"pas de second décrochage du gibet dans le souvenir du retour")
		assert_eq(flags["ch7.gibet"], "decroche", "le geste déjà accompli reste acquis")
		assert_eq(flags["serment.collines_de_fer"], "jure")
		var chapter := " ".join(ChroniclesModel.paragraphs(flags, "chapitre7"))
		assert_string_contains(chapter, "Abena", "les Chroniques du chapitre 7 conservent son geste")
