extends GutTest
## Le voyage de la partie III (dossier 11, chapitre 12) : la carte devient un choix de
## destinations au camp de l'Aube, et la liste des trois quêtes de l'histoire suit les drapeaux.


func _flags(extra: Dictionary = {}) -> Dictionary:
	var flags := {"ch12.etape": "rallier", "voyage.carte": true}
	flags.merge(extra, true)
	return flags


func test_data_is_consistent() -> void:
	var exists := func(id: String) -> bool: return FileAccess.file_exists("res://data/lieux/%s.json" % id)
	assert_eq(Journey.problems(exists), [] as Array[String])


func test_travel_opens_with_the_camp() -> void:
	assert_false(Journey.travel_open({}), "avant le chapitre 12 : la carte se lit seulement")
	assert_true(Journey.travel_open(_flags()))


func test_no_destination_before_the_chapter() -> void:
	assert_eq(Journey.destinations({"chapitre11.fini": true}), [] as Array[Dictionary])


func test_destinations_mark_here_and_quests() -> void:
	var found := Journey.destinations(_flags(), "camp_aube")
	var by_id := {}
	for d in found:
		by_id[d.id] = d
	assert_true(by_id.has("camp_aube") and by_id.has("source"))
	assert_true(by_id.camp_aube.ici, "le camp : vous êtes ici")
	assert_false(by_id.camp_aube.ouverte, "on ne part pas pour l'endroit où l'on est")
	assert_true(by_id.source.ouverte)
	assert_eq(by_id.source.quete, "aya")
	assert_false(by_id.source.faite)
	assert_true(Journey.destinations(_flags({"ch12.aya": "faite"}), "camp_aube")[1].faite)


func test_map_positions_come_from_the_kingdom_map() -> void:
	assert_eq(Journey.map_position(Journey.raw("camp_aube")), Vector2(588, 268), "repère du camp")
	assert_eq(Journey.map_position(Journey.raw("source")), Vector2(205, 535), "région de la Source")
	assert_eq(Journey.region_of("camp_aube"), "gue_et_camp")
	assert_eq(Journey.region_name("monts_voiles"), "Les Monts Voilés")


func test_cards_name_their_landmarks_never_raw_ids() -> void:
	# Le carton du chapitre 12 affichait « gue_des_deux_rives » et « camp_de_l_aube » (identifiants bruts).
	for card in ChapterCards.data().get("chapitres", {}).values():
		for j in (card as Dictionary).get("voyage", []):
			for key in ["de", "a"]:
				var id := str(j[key])
				assert_ne(Journey.region_name(id), id, "nom lisible pour %s" % id)


func test_quest_list_follows_the_story() -> void:
	assert_eq(Journey.quests({}).size(), 0, "rien avant le camp")
	var list := Journey.quests(_flags())
	var story := list.filter(func(q: Dictionary) -> bool: return not q.facultative)
	assert_eq(story.map(func(q: Dictionary) -> String: return q.id), ["aya", "awa", "mariam"])
	for q in list:
		assert_eq(q.etat, Journey.text("en_cours"))
	assert_eq(Journey.quest_state(_flags({"ch12.awa": "faite"}), "awa"), Journey.QuestState.DONE)
	assert_eq(Journey.quest_state(_flags({"ch12.mariam": "ratee"}), "mariam"), Journey.QuestState.MISSED)


func test_chapter_closes_when_every_quest_is_settled() -> void:
	assert_false(Journey.all_settled(_flags()))
	assert_false(Journey.all_settled(_flags({"ch12.aya": "faite", "ch12.awa": "faite"})))
	assert_true(Journey.all_settled(_flags({"ch12.aya": "faite", "ch12.awa": "faite", "ch12.mariam": "ratee"})),
		"Mariam peut se rater (décision de Kevin du 9 décembre)")
	assert_true(Journey.all_settled(_flags({"ch12.aya": "faite", "ch12.awa": "faite", "ch12.mariam": "faite"})))


func test_travel_step_is_a_scene_travel() -> void:
	var step := Journey.travel_step("source")
	assert_eq(step.lieu, "portes_veilleuses")
	assert_eq(step.moment, "matin")
	assert_true(step.has("position") and step.has("orientation"))
	assert_eq(Journey.travel_step("nulle_part"), {})


## Une étiquette de la carte ne touche jamais le cadre (« La crête des Paratonnerres », défaut des
## captures boutique) : marge minimale JourneyMap.LABEL_MARGIN [D].
func test_label_keeps_its_margin_from_the_frame() -> void:
	var m := JourneyMap.LABEL_MARGIN
	assert_eq(JourneyMap.label_left(500.0, 100.0, 0.0, 1000.0), 450.0, "au milieu : centrée")
	assert_eq(JourneyMap.label_left(990.0, 200.0, 0.0, 1000.0), 1000.0 - m - 200.0, "à droite : ramenée")
	assert_eq(JourneyMap.label_left(5.0, 200.0, 0.0, 1000.0), m, "à gauche : ramenée")
	assert_eq(JourneyMap.label_left(300.0, 2000.0, 0.0, 1000.0), -500.0, "trop large : centrée sur le cadre")
	assert_eq(JourneyMap.label_left(10.0, 50.0, 0.0, 0.0), -15.0, "cadre inconnu : pas de bornes")


func test_every_destination_label_fits_the_frame_in_both_languages() -> void:
	var font := UiStyle.font(UiStyle.TEXT_FONT)
	var size := int(UiTokens.font_size("legende"))
	var k := 0.6  # échelle de la carte à l'écran (Pixel 7 paysage)
	for language: String in ["fr", "en"]:
		I18n.set_language(language)
		for d in Journey.destinations({"ch12.etape": "rallier", "voyage.carte": true}, "camp_aube"):
			var width := font.get_string_size(str(d.nom), HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
			var left := JourneyMap.label_left(float(d.carte.x) * k, width, 0.0, JourneyMap.MAP_SIZE.x * k)
			assert_true(left >= JourneyMap.LABEL_MARGIN - 0.01, "%s (%s) : marge à gauche" % [d.id, language])
			assert_true(left + width <= JourneyMap.MAP_SIZE.x * k - JourneyMap.LABEL_MARGIN + 0.01,
				"%s (%s) : marge à droite" % [d.id, language])
	I18n.set_language("fr")


## Bug de la région du gué : la carte du camp proposait de partir… pour le camp.
func test_a_region_stands_for_its_only_destination() -> void:
	var flags := {"voyage.carte": true, "ch12.etape": "rallier"}
	var camp := Journey.destinations(flags, "gue_region").filter(func(d: Dictionary) -> bool: return d.ici)
	assert_eq(camp.size(), 1)
	assert_false(camp[0].ouverte)
	assert_eq(Journey.destinations(flags, "capitale_region").filter(func(d: Dictionary) -> bool: return d.ici).size(), 0)
