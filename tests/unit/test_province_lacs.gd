extends GutTest
## L'Allégeance des Lacs de Brume (dossier 06, section 4) : l'histoire seule (17,5) refusée
## poliment, une quête d'habitant fait jurer (25,5 à 32,5), Ébéné ramené (+25), les deux choix qui
## se valent, Coumba qui suit le choix, la peur cachée (deux indices), le Remous, les phrases.

const QUESTS: Array[String] = ["grenier", "pirogue", "remedes", "cache_cache"]
const CHOICES: Array[String] = ["brume", "jour"]

var p: ProvinceAllegiance


func before_each() -> void:
	p = ProvinceAllegiance.load_province("lacs_de_brume")


func _play(acts: Array[String]) -> Dictionary:
	var flags := {}
	for a in acts:
		assert_true(p.apply_act(flags, a), a)
	return flags


func test_story_alone_is_refused_politely() -> void:
	for choice in CHOICES:
		var flags := _play([choice, "owona_vaincu"] as Array[String])
		assert_almost_eq(p.value(flags), 17.5, 0.01, choice)
		assert_false(p.swear(flags))
		assert_eq(flags["serment.lacs_de_brume.refus"], "poli")
		assert_eq(p.refusal_line(flags), "Tu nous as rendu nos enfants. Pas encore notre parole.")


func test_one_villager_quest_is_enough_to_swear() -> void:
	for choice in CHOICES:
		for quest in QUESTS:
			var flags := _play([choice, "owona_vaincu", quest] as Array[String])
			assert_between(p.value(flags), 25.5, 32.5, "%s, %s" % [choice, quest])
			assert_true(p.swear(flags))
			assert_eq(flags["serment.lacs_de_brume"], "jure")


func test_ebene_brought_home_adds_twenty_five_and_swears() -> void:
	var flags := _play(["jour", "owona_vaincu", "ebene_ramene"] as Array[String])
	assert_almost_eq(p.value(flags), 42.5, 0.01)
	assert_true(p.swear(flags))


func test_the_choices_favour_opposite_camps_by_the_same_amount() -> void:
	var mist := _play(["brume"] as Array[String])
	var day := _play(["jour"] as Array[String])
	assert_eq(p.camp_value(mist, "bateliers"), 20.0)
	assert_eq(p.camp_value(mist, "riziculteurs"), -15.0)
	assert_eq(p.camp_value(day, "riziculteurs"), 20.0)
	assert_eq(p.camp_value(day, "bateliers"), -15.0)
	assert_eq(p.value(mist), p.value(day))


func test_coumba_follows_the_choice() -> void:
	assert_eq(p.close_value({}, "coumba"), 10.0, "+10 au recrutement")
	assert_eq(p.close_value(_play(["brume"] as Array[String]), "coumba"), 15.0)
	assert_eq(p.close_value(_play(["jour"] as Array[String]), "coumba"), 7.0)


func test_a_lost_hostage_makes_it_harder_never_impossible() -> void:
	var flags := _play(["brume", "owona_vaincu", "otage_perdu"] as Array[String])
	assert_false(p.swear(flags))
	assert_true(p.swear(_play(["brume", "owona_vaincu", "otage_perdu", "ebene_ramene"] as Array[String])))


func test_two_clues_reveal_ebene() -> void:
	var flags := {}
	assert_true(p.note_clue(flags, "lampe"))
	assert_false(flags.has("peur.lacs_de_brume.soupcon"))
	assert_true(p.note_clue(flags, "tunique"))
	assert_true(flags.get("peur.lacs_de_brume.soupcon", false))


func test_remous_grows_when_favourable() -> void:
	var flags := _play(["brume", "owona_vaincu"] as Array[String])
	assert_eq(p.technique_factor(flags, "remous"), 1.0)
	p.apply_act(flags, "grenier")
	assert_eq(p.technique_factor(flags, "remous"), 1.25)


func test_every_act_has_its_phrase_and_the_dossier_lines() -> void:
	for row: Dictionary in p.data.actes:
		assert_eq(p.mattered(_play([str(row.id)] as Array[String])), [str(row.phrase)] as Array[String], str(row.id))
	assert_eq(str(p.data.chef), "Nanga Bessala")
	assert_has(ProvinceAllegiance.ids(), "lacs_de_brume")
	assert_false(JSON.stringify(p.data).contains("Alma"), "aucun « Alma » avant le chapitre 11")
