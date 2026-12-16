extends GutTest
## Le récit du chapitre 11 (dossier 11, section 3) : huit étapes jouées dans l'ordre (le message,
## la rumeur, le gué, les deux moitiés du combat, la clé, les retrouvailles, Kouassi, la nuit) ;
## aucun texte ne dit « Alma » avant que la clé s'emboîte ; la clé ouvre le nom, la Foudre et la
## Lance d'orage, les retrouvailles l'équipe commune, la nuit la Braise de vie et la fin du chapitre.

const ORDER: Array[String] = ["ch11_01_message", "ch11_02_bascule",
	"ch11_02_rumeur", "ch11_03_gue_porte", "ch11_03_gue", "ch11_04_kame", "ch11_04_sika",
	"ch11_07_kouassi", "ch11_08_nuit"]


func _steps(id: String) -> Array:
	return DataFile.load_dict("res://data/recit/scenes/%s.json" % id).etapes


func _poses(id: String) -> Dictionary:
	var out := {}
	for step: Dictionary in _steps(id):
		out.merge(step.get("pose", {}), true)
	return out


## Index de la première étape de [param id] qui pose [param flag], -1 sinon.
func _pose_index(id: String, flag: String) -> int:
	var steps := _steps(id)
	for i in steps.size():
		if (steps[i] as Dictionary).get("pose", {}).has(flag):
			return i
	return -1


func test_every_scene_exists_and_speakers_are_known() -> void:
	var people: Dictionary = DataFile.load_dict("res://data/recit/personnages.json").personnages
	for id in ORDER:
		assert_true(StoryCatalog.shared().has_scene(id), id)
		for step: Dictionary in _steps(id):
			if step.has("dit"):
				assert_true(people.has(step.dit), "%s : %s" % [id, step.dit])


func test_nobody_says_alma_before_the_key() -> void:
	var key := _pose_index("ch11_04_sika", "alma.nommee")
	assert_gt(key, 0)
	for id in ORDER:
		var steps := _steps(id)
		var last := key if id == "ch11_04_sika" else steps.size()
		if ORDER.find(id) > ORDER.find("ch11_04_sika"):
			continue
		for i in last:
			var text := JSON.stringify(steps[i])
			assert_false(text.contains("Alma"), "%s, étape %d : « Alma » avant la clé" % [id, i])


func test_the_key_opens_name_lightning_and_storm_lance() -> void:
	var poses := _poses("ch11_04_sika")
	for flag in ["alma.nommee", "deblocage.voie.foudre", "deblocage.liee.lance_d_orage", "equipe.commune"]:
		assert_true(bool(poses.get(flag, false)), flag)
	assert_lt(_pose_index("ch11_04_sika", "alma.nommee"), _pose_index("ch11_04_sika", "equipe.commune"),
		"les retrouvailles après la clé")
	assert_eq(str(poses.heros), "kame", "Kamé mène l'équipe commune")


func test_the_twins_fight_both_halves_then_kouassi() -> void:
	var groups := []
	for id in ["ch11_04_kame", "ch11_04_sika", "ch11_07_kouassi"]:
		for step: Dictionary in _steps(id):
			if step.get("evenement", "") == "combat":
				groups.append(step.groupe)
	assert_eq(groups, ["jumeaux_kame", "jumeaux_sika", "kouassi"])
	assert_eq(str(_poses("ch11_04_kame").heros), "sika", "la caméra bascule vers Sika")
	var placements := DataFile.load_dict("res://data/battle/placements/gue_deux_rives.json")
	for r: Dictionary in placements.rencontres:
		assert_true(bool(r.get("sur_demande", false)), "%s : lancé par la scène" % r.id)


func test_a_rest_before_each_hard_fight() -> void:
	for id in ["ch11_04_kame", "ch11_04_sika", "ch11_07_kouassi"]:
		var kinds := []
		for step: Dictionary in _steps(id):
			kinds.append(step.get("evenement", ""))
		assert_lt(kinds.find("foyer"), kinds.find("combat"), "%s : un foyer avant le combat" % id)


func test_the_night_ends_the_chapter() -> void:
	var poses := _poses("ch11_08_nuit")
	assert_true(bool(poses.get("chapitre11.fini", false)))
	assert_true(bool(poses.get("deblocage.liee.braise_de_vie", false)))
	var texts := JSON.stringify(_steps("ch11_08_nuit"))
	assert_true(texts.contains("Partie III. La guerre."), "le carton du dossier")
	var chapters: Array = DataFile.load_dict("res://data/recit/chapitres.json").chapitres
	var ids := chapters.map(func(c: Dictionary) -> String: return c.id)
	assert_has(ids, "chapitre11")


func test_the_link_waits_for_chapter_ten() -> void:
	var steps := _steps("ch10_12_serment")
	var end := 0
	for i in steps.size():
		if (steps[i] as Dictionary).get("pose", {}).has("chapitre10.fini"):
			end = i
	assert_gt(end, 0, "le chapitre 10 finit dans la scène du serment")
	var poses := {}
	for step: Dictionary in steps.slice(end + 1):
		poses.merge(step.get("pose", {}), true)
	assert_eq(str(steps.back().get("lieu", "")), "rive_est", "puis l'histoire passe à Kamé")
	assert_eq(str(poses.heros), "kame")
	assert_eq(str(poses["ch11.etape"]), "rive_est")
	var triggers: Array = DataFile.load_dict("res://data/recit/declencheurs/rive_est.json").declencheurs
	assert_eq(str(triggers[0].si), "ch11.etape=rive_est")


func test_the_ford_remembers_the_twins_separation_at_twelve() -> void:
	var memory := ""
	var confession := ""
	for step: Dictionary in _steps("ch11_04_sika"):
		if step.get("evenement", "") == "reve":
			memory = " ".join(step.get("lignes", []))
		var text := String(step.get("texte", ""))
		if text.begins_with("Je t'ai lâché la main."):
			confession = text
	assert_string_contains(memory, "garçon de douze ans", "âge du prologue confirmé par Kevin")
	assert_string_contains(confession, "J'avais douze ans", "même âge dans la confidence")
	var english := FileAccess.get_file_as_string(
		"res://data/i18n/en/recit/scenes/ch11_04_sika.json")
	assert_string_contains(english, "A boy of twelve")
	assert_string_contains(english, "I was twelve and")


func test_reunion_finishes_before_reward_notifications() -> void:
	var steps := _steps("ch11_04_sika")
	var first := -1
	var last := -1
	var notifications: Array[String] = []
	for i in steps.size():
		var step: Dictionary = steps[i]
		if step.get("texte", "") == "… Alma.":
			first = i
		if step.get("dit", "") == "tidiane":
			last = i
	assert_gt(first, 0)
	assert_gt(last, first)
	for step: Dictionary in steps.slice(first, last + 1):
		assert_false(step.has("notification"), "aucun bandeau dans les retrouvailles")
	for step: Dictionary in steps.slice(last + 1):
		if step.has("notification"):
			notifications.append(str(step.notification))
	assert_has(notifications, "Voie : Foudre")
	assert_has(notifications, "Attaque liée : Lance d'orage")
	assert_lt(_pose_index("ch11_04_sika", "deblocage.voie.foudre"), first)
