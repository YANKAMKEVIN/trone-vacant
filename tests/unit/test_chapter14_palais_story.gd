extends GutTest
## Le récit de la seconde moitié du chapitre 14 (dossier 11, sections 6.4 à 6.6 et 8) : la cour
## à la jonction des fronts, les portes, l'antichambre (Ebongué, Ngono, Akissi), la grande porte
## (Les Deux Moitiés), le duel, l'aube et les trois épilogues. Les déclencheurs se suivent par
## « ch14.palais » sans jamais en offrir deux à la fois ; chaque fin pose `chapitre14.fini` et
## `jeu.fin` ; seul l'être cher choisi par la partie est nommé par un trou `{nom:…}`.

const SCENES: Array[String] = ["ch14_palais_00_cour", "ch14_palais_01_portes",
	"ch14_palais_02_antichambre", "ch14_palais_03_porte", "ch14_palais_04_duel",
	"ch14_palais_05_aube", "ch14_palais_06_couronnement", "ch14_palais_06_prix_fort",
	"ch14_palais_06_exil", "ch14_palais_porte_cour_vers_salle", "ch14_palais_vers_salle"]
const ENDINGS: Array[String] = ["couronnement", "prix_fort", "exil"]


func _steps(id: String) -> Array:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id).etapes


func _poses(id: String) -> Dictionary:
	var out := {}
	for step: Dictionary in _steps(id):
		out.merge(step.get("pose", {}), true)
	return out


## Scènes qu'offrent les déclencheurs de [param place] avec [param flags] (scènes uniques déjà
## vues écartées, comme le metteur en scène).
func _offered(place: String, flags: Dictionary) -> Array[String]:
	var out: Array[String] = []
	for trigger in StoryCatalog.triggers(place):
		var id := str(trigger.recit)
		if not id.begins_with("ch14_palais"):
			continue
		if StoryCatalog.shared().scene(id).once and flags.get("recit." + id, false):
			continue
		if StoryScene.holds(str(trigger.get("si", "")), flags):
			out.append(id)
	return out


func test_every_scene_exists_validates_and_speakers_are_known() -> void:
	var people: Dictionary = DataFile.load_dict("res://data/recit/personnages.json").personnages
	for id in SCENES:
		assert_true(StoryCatalog.shared().has_scene(id), id)
		for step: Dictionary in _steps(id):
			if step.has("dit"):
				assert_true(people.has(step.dit), "%s : %s" % [id, step.dit])
	assert_eq(StoryCatalog.shared().validate_all(), [] as Array[String])


func test_the_palace_opens_only_after_the_siege_and_once() -> void:
	assert_eq(_offered("grande_cour", {}), [] as Array[String], "rien avant la jonction des fronts")
	assert_eq(_offered("grande_cour", {"ch14.siege": "fini"}), ["ch14_palais_00_cour"] as Array[String])
	var after := {"ch14.siege": "fini", "ch14.palais": "palais", "recit.ch14_palais_00_cour": true}
	assert_eq(_offered("grande_cour", after), ["ch14_palais_01_portes"] as Array[String])


func test_each_stage_offers_one_scene_in_its_place() -> void:
	var stages := {
		"antichambre": ["antichambre_trone", "ch14_palais_02_antichambre"],
		"porte": ["antichambre_trone", "ch14_palais_03_porte"],
		"duel": ["salle_du_trone", "ch14_palais_04_duel"],
		"aube": ["grande_cour", "ch14_palais_05_aube"],
	}
	for stage: String in stages:
		var place: String = stages[stage][0]
		var flags := {"ch14.siege": "fini", "ch14.palais": stage, "recit.ch14_palais_00_cour": true}
		var offered := _offered(place, flags)
		assert_has(offered, stages[stage][1], stage)
		var once := offered.filter(func(id: String) -> bool: return StoryCatalog.shared().scene(id).once)
		assert_eq(once.size(), 1, "%s : une seule scène du récit offerte" % stage)


func test_each_ending_has_its_epilogue_where_the_dawn_sends_the_twins() -> void:
	var places := {"couronnement": "grande_cour", "prix_fort": "salle_du_trone", "exil": "salle_du_trone"}
	for ending in ENDINGS:
		var flags := {"ch14.palais": "epilogue", "fin.issue": ending}
		if ending == "couronnement":
			flags["eclairage"] = "couronnement"
		assert_eq(_offered(places[ending], flags), ["ch14_palais_06_" + ending] as Array[String], ending)


func test_every_ending_closes_the_chapter_and_the_game() -> void:
	for ending in ENDINGS:
		var poses := _poses("ch14_palais_06_" + ending)
		assert_true(bool(poses.get("chapitre14.fini", false)), ending)
		assert_eq(str(poses.get("jeu.fin", "")), ending)
		assert_eq(str(poses.get("ch14.palais", "")), "fin")


func test_the_door_teaches_the_two_halves_before_the_duel() -> void:
	var poses := _poses("ch14_palais_03_porte")
	assert_true(bool(poses.get("deblocage.liee.les_deux_moities", false)))
	assert_eq(str(poses["ch14.palais"]), "duel")
	var deblocages: Dictionary = DataFile.load_dict("res://data/recit/deblocages.json").get("systemes", {})
	assert_true(deblocages.has("liee.les_deux_moities"), "listée dans les déblocages")


func test_the_duel_plays_its_three_fights_and_one_last_phase_per_ending() -> void:
	var groups: Array[String] = []
	for step: Dictionary in _steps("ch14_palais_04_duel"):
		if str(step.get("evenement", "")) == "combat":
			groups.append(str(step.groupe))
	for id: String in ["ch14_essomba_1", "ch14_essomba_2", "ch14_essomba_prix_fort",
			"ch14_essomba_couronnement", "ch14_essomba_exil"]:
		assert_has(groups, id)
	var poses := _poses("ch14_palais_04_duel")
	assert_eq(str(poses["ch14.palais"]), "aube")


func test_only_the_dear_one_is_named_by_a_hole() -> void:
	var holes := RegEx.create_from_string("\\{([^}]*)\\}")
	for id in SCENES:
		for step: Dictionary in _steps(id):
			for m in holes.search_all(str(step.get("texte", ""))):
				assert_has(["nom:fin.etre_cher", "nom:fin.etre_cher_blesse"], m.get_string(1), id)


func test_variable_dear_one_is_not_assumed_to_be_a_man_in_either_language() -> void:
	var english := DataFile.load_dict("res://data/i18n/en/recit/scenes/ch14_palais_05_aube.json")
	var texts: Array[String] = []
	for step: Dictionary in _steps("ch14_palais_05_aube"):
		var text := str(step.get("texte", ""))
		if text.contains("{nom:") or text.begins_with("On n'a pas su"):
			texts.append(text)
	assert_eq(texts.size(), 3)
	for text in texts:
		assert_true(english.has(text), "les deux langues corrigées ensemble")
		for masculine in ["Il ne", "le protéger", "relevé."]:
			assert_false(text.contains(masculine), "Ndèye ou Nafi peuvent être choisies")
		for masculine in ["He ", " him", " his"]:
			assert_false(str(english.get(text, "")).contains(masculine), "anglais sans masculin imposé")


## Indices des répliques de [param who] dans la scène [param id].
func _lines_of(id: String, who: String) -> Array[int]:
	var out: Array[int] = []
	var steps := _steps(id)
	for i in steps.size():
		if str((steps[i] as Dictionary).get("dit", "")) == who:
			out.append(i)
	return out


func test_only_the_brothers_who_joined_speak_at_the_coronation() -> void:
	var steps := _steps("ch14_palais_06_couronnement")
	for who: String in ["koffi", "yao"]:
		var lines := _lines_of("ch14_palais_06_couronnement", who)
		assert_eq(lines.size(), 1, who)
		var guard: Dictionary = steps[lines[0] - 1]
		assert_eq(str(guard.get("si", "")), "!ch13.%s=rejoint" % who, "%s : sauté s'il n'a pas rejoint" % who)
	var actors := StoryCatalog.actors("grande_cour").filter(
		func(a: Dictionary) -> bool: return str(a.id).ends_with("_couronnement"))
	for a: Dictionary in actors:
		if str(a.personnage) in ["koffi", "yao"]:
			assert_true(str(a.si).contains("ch13.%s=rejoint" % a.personnage), str(a.id))


func test_sekou_speaks_only_if_he_came_back() -> void:
	for ending: String in ["couronnement", "prix_fort"]:
		var id := "ch14_palais_06_" + ending
		assert_eq(_lines_of(id,"sekou").size(),1,id)
		for returned: bool in [false,true]:
			var runner := StoryRunner.new(StoryCatalog.shared().scene(id),{"ch13.sekou":"revenu" if returned else "absent"})
			var step := runner.start()
			var spoken := false
			var touched := false
			for guard in 160:
				if runner.finished:break
				if step.get("dit","")=="sekou":spoken=true
				if step.get("id","")=="couronnement_sekou_approche":touched=true
				if runner.current_kind()=="choix":
					fail_test("un choix nouveau demande un conducteur explicite")
					break
				step=runner.advance()
			assert_true(runner.finished,id+" se termine")
			assert_eq(spoken,returned,id+" : sa parole suit son retour")
			if ending=="couronnement":assert_eq(touched,returned,"son geste suit la même branche")


func test_chronicles_tell_the_palace_and_only_the_ending_played() -> void:
	for ending in ENDINGS:
		var flags := {"ch14.etape": "palais", "recit.ch14_palais_00_cour": true,
			"recit.ch14_palais_02_antichambre": true, "jeu.fin": ending, "chapitre14.fini": true}
		var text := "\n".join(ChroniclesModel.paragraphs(flags, "chapitre14"))
		assert_true(text.contains("antichambre"), ending)
		for other in ENDINGS:
			var says := text.contains({"couronnement": "couronné", "prix_fort": "place reste vide",
				"exil": "deux silhouettes"}[other])
			assert_eq(says, other == ending, "%s : fin %s" % [ending, other])


func test_new_faces_of_the_palace_appear_in_the_chronicles() -> void:
	var faces := ChroniclesModel.faces({"recit.ch14_palais_02_antichambre": true})
	var ids := faces.map(func(f: Dictionary) -> String: return str(f.get("id", "")))
	for who: String in ["akissi", "ngono", "ebongue"]:
		assert_has(ids, who)
