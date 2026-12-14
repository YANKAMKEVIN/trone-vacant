extends GutTest
## Lexique d'Ekondo (quatrième onglet des Chroniques, logique pure) : les mots s'ouvrent avec les
## drapeaux du récit, grandissent avec l'histoire, se rangent sans l'article ; règles d'écriture.


func _ids(flags: Dictionary) -> Array:
	return ChroniclesModel.lexicon(flags).map(func(w: Dictionary) -> String: return w.id)


func test_no_word_before_the_story() -> void:
	assert_eq(ChroniclesModel.lexicon({}).size(), 0)
	assert_gt(ChroniclesModel.lexicon_size(), 30, "le lexique a au moins trente mots")


func test_words_open_with_the_story() -> void:
	var f := {"recit.prologue_01_lit": true}
	assert_eq(_ids(f), ["aube", "ekondo"])
	f["recit.prologue_07"] = true
	assert_true(_ids(f).has("cle_aube"))
	var word: Dictionary = ChroniclesModel.lexicon(f).filter(func(w: Dictionary) -> bool:
		return w.id == "cle_aube")[0]
	assert_eq(word.mot, "La clé de l'Aube")
	assert_eq(word.categorie, "Chose", "la catégorie affichée, pas son identifiant")
	assert_eq(word.paragraphes.size(), 1)


func test_a_word_grows_and_never_shows_a_later_line_alone() -> void:
	var f := {"recit.prologue_07": true, "alma.nommee": true}
	var key: Dictionary = ChroniclesModel.lexicon(f).filter(func(w: Dictionary) -> bool:
		return w.id == "cle_aube")[0]
	assert_eq(key.paragraphes.size(), 2, "la ligne de la mine attend son drapeau ; celle du gué s'ajoute")
	assert_false(_ids({"alma.nommee": true}).has("cle_aube"),
		"un mot paraît seulement quand sa première ligne tient")


func test_choices_change_the_text() -> void:
	var base := {"recit.ch7_02_sombe": true}
	var off := base.duplicate()
	off["ch7.choix"] = "fourneau_eteint"
	var cracked := base.duplicate()
	cracked["ch7.choix"] = "lame_felee"
	var a: Array = ChroniclesModel.lexicon(off).filter(func(w: Dictionary) -> bool: return w.id == "grand_fourneau")[0].paragraphes
	var b: Array = ChroniclesModel.lexicon(cracked).filter(func(w: Dictionary) -> bool: return w.id == "grand_fourneau")[0].paragraphes
	assert_true(a[-1].contains("s'éteindrait"))
	assert_true(b[-1].contains("cassent"))


func test_any_secret_opens_the_secrets_word() -> void:
	assert_true(_ids({"secret.roi_09": true}).has("secret_roi"))
	assert_true(_ids({"secret.savanes_lance": true}).has("secret_roi"))


func test_sorted_without_the_article_or_accents() -> void:
	assert_eq(ChroniclesModel.sort_key("L'Allégeance"), "allegeance")
	assert_eq(ChroniclesModel.sort_key("Les Voies"), "voies")
	assert_eq(ChroniclesModel.sort_key("The Spring"), "spring")
	assert_eq(ChroniclesModel.sort_key("École"), "ecole")
	var all := {}
	for e: Dictionary in ChroniclesModel.lexicon_data().entrees:
		for l: Dictionary in e.lignes:
			for part: String in str(l.si).split("|"):
				var p := part.strip_edges()
				if p.contains("="):
					all[p.get_slice("=", 0)] = p.get_slice("=", 1)
				else:
					all[p] = true
	var words := ChroniclesModel.lexicon(all)
	var keys := words.map(func(w: Dictionary) -> String: return ChroniclesModel.sort_key(w.mot))
	var sorted := keys.duplicate()
	sorted.sort()
	assert_eq(keys, sorted)


func test_writing_rules_and_references() -> void:
	var data := ChroniclesModel.lexicon_data()
	var text := JSON.stringify(data.entrees)
	assert_false(text.contains("Sika"), "le lexique ne nomme pas Sika")
	assert_false(text.contains("Alma"), "le lexique se lit avec les deux héros : il ne nomme pas Alma")
	var ids := {}
	var catalog := StoryCatalog.shared()
	for e: Dictionary in data.entrees:
		assert_false(ids.has(e.id), "mot en double : %s" % e.id)
		ids[e.id] = true
		assert_true((data.categories as Dictionary).has(e.categorie), "%s : catégorie" % e.id)
		assert_false((e.lignes as Array).is_empty(), e.id)
		for l: Dictionary in e.lignes:
			for part: String in str(l.si).split("|"):
				var flag := part.strip_edges().get_slice("=", 0)
				if flag.begins_with("recit."):
					var id := flag.substr(6)
					assert_true(catalog.has_scene(id), "scène inconnue : %s" % id)
					assert_true(catalog.scene(id).once, "%s se rejoue" % id)
				elif flag.begins_with("secret."):
					assert_true(ChroniclesModel.secrets_data().has(flag.substr(7)), flag)


func test_count_text() -> void:
	assert_eq(ChroniclesModel.lexicon_text("compte", {"n": 1, "total": 35}), "1 mot sur 35")
	assert_eq(ChroniclesModel.lexicon_text("compte", {"n": 2, "total": 35}), "2 mots sur 35")


func test_four_tabs_fit_their_segments() -> void:
	# Bug : avec le quatrième onglet, « THE STORY » était coupé (« THE STOR »). Huit lettres au plus.
	var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(
		"res://data/i18n/en/chroniques/chroniques.json"))
	for t: Dictionary in ChroniclesModel.data().onglets:
		var fr := str(t.nom)
		assert_true(fr.length() <= 8, "onglet trop long : %s" % fr)
		assert_true(str(en.get(fr, "")).length() <= 8, "onglet trop long en anglais : %s" % en.get(fr, ""))
