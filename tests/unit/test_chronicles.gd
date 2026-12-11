extends GutTest
## Chroniques et chapitres (logique pure) : le récit qui grandit avec les drapeaux, les secrets
## du roi, les visages rencontrés, et les règles d'écriture (jamais « Sika » avant le chapitre 11).


func _prologue_done() -> Dictionary:
	var f := {"prologue.fini": true}
	for id in ["prologue_01", "prologue_01_lit", "prologue_02", "prologue_03", "prologue_04",
			"prologue_05", "prologue_06", "prologue_07", "prologue_08"]:
		f["recit." + id] = true
	return f


func test_current_chapter_follows_the_story() -> void:
	assert_eq(Chapters.current({}).id, "prologue")
	assert_eq(Chapters.current({"prologue.fini": true}).id, "chapitre1")
	assert_false(Chapters.finished(Chapters.current({"prologue.fini": true}), {"prologue.fini": true}))
	assert_true(Chapters.finished(Chapters.all()[0], {"prologue.fini": true}))


func test_menu_shows_the_current_chapter() -> void:
	var s := GameState.new()
	s.flags = {"prologue.fini": true}
	var m := KingdomMenuModel.build(s, "", {"last_saved_unix": 0, "now_unix": 0, "write_status": OK, "can_write": true})
	assert_eq(m.hero.chapitre, "Chapitre 1", "bug : le menu disait « Prologue » pendant tout le chapitre 1")
	assert_true(m.entry("chroniques").ouverte, "les Chroniques s'ouvrent après la nuit du palais")
	assert_eq(m.entry("chroniques").ecran, "chroniques")


func test_chapters_newest_first_with_their_state() -> void:
	var rows := ChroniclesModel.chapter_rows(_prologue_done())
	assert_eq(rows.map(func(r: Dictionary) -> String: return r.id), ["chapitre1", "prologue"])
	assert_eq(rows[0].etat, "en_cours")
	assert_eq(rows[1].etat, "acheve")


func test_story_grows_with_the_flags() -> void:
	assert_eq(ChroniclesModel.paragraphs({}, "prologue").size(), 0)
	var f := _prologue_done()
	assert_eq(ChroniclesModel.paragraphs(f, "prologue").size(), 8)
	assert_eq(ChroniclesModel.paragraphs(f, "chapitre1").size(), 0)
	f["recit.ch1_01_porte"] = true
	assert_eq(ChroniclesModel.paragraphs(f, "chapitre1").size(), 1)


func test_the_story_remembers_the_players_choices() -> void:
	var truth := ChroniclesModel.paragraphs({"ch1.aveu": true, "ch1.tidiane": "sauve"}, "chapitre1")
	var lie := ChroniclesModel.paragraphs({"ch1.mensonge": true, "ch1.tidiane": "blesse"}, "chapitre1")
	assert_eq(truth.size(), 2)
	assert_eq(lie.size(), 2)
	assert_true(truth[1].contains("vérité"))
	assert_true(lie[1].contains("menti"))
	assert_true(lie[0].contains("blessé"))


func test_page_opens_on_the_objective_only_while_in_progress() -> void:
	var f := _prologue_done()
	f[StoryRunner.OBJECTIVE_FLAG] = "Monter le Sentier des brumes"
	assert_eq(ChroniclesModel.chapter_page(f, "chapitre1").objectif, "Monter le Sentier des brumes")
	assert_eq(ChroniclesModel.chapter_page(f, "prologue").objectif, "")
	assert_eq(ChroniclesModel.chapter_page(f, "chapitre1").paragraphes.size(), 0)
	assert_eq(ChroniclesModel.chapter_page(f, "inconnu"), {})


func test_secrets_of_the_king() -> void:
	assert_eq(ChroniclesModel.found_secrets({}).size(), 0)
	var found := ChroniclesModel.found_secrets({"secret.roi_01": true})
	assert_eq(found.size(), 1)
	assert_eq(found[0].lieu, "Le Cercle des Rois")
	assert_string_contains(found[0].texte, "Ndoumbé")
	assert_eq(ChroniclesModel.secrets_before_technique(1), 2)
	assert_eq(ChroniclesModel.secrets_before_technique(3), 3)
	assert_eq(ChroniclesModel.text("secrets_compte", {"n": 1}), "1 secret du roi trouvé")
	assert_eq(ChroniclesModel.text("secrets_compte", {"n": 2}), "2 secrets du roi trouvés")


func test_faces_appear_when_met_and_grow() -> void:
	assert_eq(ChroniclesModel.faces({}).size(), 0)
	var first := ChroniclesModel.faces({"recit.prologue_01": true})
	assert_eq(first.map(func(v: Dictionary) -> String: return v.id), ["alma"])
	assert_eq(first[0].nom, "Alma")
	assert_ne(first[0].portrait, "", "Alma a son portrait peint")
	var later := ChroniclesModel.faces({"recit.prologue_01": true, "recit.prologue_08": true})
	assert_eq(later[0].paragraphes.size(), 2)
	var ids := ChroniclesModel.faces(_prologue_done()).map(func(v: Dictionary) -> String: return v.id)
	assert_false(ids.has("sekou"), "Sékou n'est pas encore rencontré au prologue")
	assert_true(ids.has("awa") and ids.has("essomba") and ids.has("fatou"))


## Chapitres joués par Sika.
const SIKA_CHAPTERS: Array[String] = ["chapitre3", "chapitre4", "chapitre6", "chapitre8", "chapitre10"]


func test_writing_rules_and_references() -> void:
	var data := ChroniclesModel.data()
	# Le récit suit le héros joué : Kamé ne connaît pas Sika ; Sika ne s'appelle pas encore Alma.
	for chapter: String in data.get("recit", {}):
		var text := JSON.stringify(data.recit[chapter])
		if chapter in SIKA_CHAPTERS:
			assert_false(text.contains("Alma"), "%s : Sika ne devient Alma qu'au chapitre 11" % chapter)
		else:
			assert_false(text.contains("Sika"), "%s : Kamé ne connaît pas Sika" % chapter)
	assert_false(JSON.stringify(data.get("visages")).contains("Sika"), "les visages ne nomment pas Sika")
	var catalog := StoryCatalog.shared()
	for v: Dictionary in data.get("visages", []):
		assert_true(catalog.characters.has(v.id), "visage inconnu : %s" % v.id)
	var conditions: Array[String] = []
	for chapter: String in data.get("recit", {}):
		assert_true(Chapters.all().any(func(c: Dictionary) -> bool: return c.id == chapter), chapter)
		for p: Dictionary in data.recit[chapter]:
			conditions.append(str(p.si))
	for v: Dictionary in data.get("visages", []):
		for l: Dictionary in v.lignes:
			conditions.append(str(l.si))
	for c in conditions:
		var flag := c.get_slice("=", 0)
		if flag.begins_with("recit."):
			var id := flag.substr(6)
			assert_true(catalog.has_scene(id), "scène inconnue : %s" % id)
			assert_true(catalog.scene(id).once, "%s se rejoue : son drapeau recit.* n'est jamais posé" % id)
		elif flag.begins_with("secret."):
			assert_true(ChroniclesModel.secrets_data().has(flag.substr(7)), flag)
