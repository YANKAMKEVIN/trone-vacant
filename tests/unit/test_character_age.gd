extends GutTest
## Deux Kamé et deux Alma : enfants de 12 ans au prologue, au chapitre 1 (Kamé) et au chapitre 3
## (Sika) ; adultes de 19 ans après le saut de sept ans de chacun ([CharacterAge],
## `data/personnages/ages.json`). Sika et Alma sont la même jeune femme : une seule figure adulte.
## Tant que le modèle adulte manque, le jeu garde l'enfant (jamais de faux modèle).

const KAME_JUMP := {"prologue.fini": true, "chapitre1.fini": true}
const BOTH_JUMPS := {"chapitre1.fini": true, "chapitre3.fini": true}


func test_children_until_their_own_jump() -> void:
	assert_eq(CharacterAge.figure_of("kame", {}), "kame", "prologue : Kamé enfant")
	assert_eq(CharacterAge.figure_of("alma", {}), "alma", "prologue : Alma enfant")
	assert_eq(CharacterAge.figure_of("kame", KAME_JUMP), "kame_adulte", "chapitre 2 : Kamé à 19 ans")
	assert_eq(CharacterAge.figure_of("alma", KAME_JUMP), "alma",
		"le saut de Kamé ne fait pas grandir Sika (chapitre 3 : sept ans plus tôt)")
	assert_eq(CharacterAge.figure_of("alma", BOTH_JUMPS), "alma_adulte", "chapitre 4 : Sika à 19 ans")


func test_other_characters_do_not_age() -> void:
	for id in ["nale", "essomba", "sekou", "inconnu"]:
		assert_eq(CharacterAge.figure_of(id, BOTH_JUMPS), id)
		assert_false(CharacterAge.is_adult(id, BOTH_JUMPS))
	assert_eq(CharacterAge.height_of("nale", 1.7, BOTH_JUMPS), 1.7)


func test_heroes_and_heights() -> void:
	assert_eq(CharacterAge.figure_of_hero("kame"), "kame")
	assert_eq(CharacterAge.figure_of_hero("sika"), "alma", "Sika porte la figure d'Alma")
	assert_eq(CharacterAge.figure_of_hero("ndeye"), "")
	assert_false(CharacterAge.hero_is_adult("sika", KAME_JUMP))
	assert_true(CharacterAge.hero_is_adult("sika", BOTH_JUMPS))
	assert_eq(CharacterAge.height_of("kame", 1.35, {}), 1.35)
	assert_gt(CharacterAge.height_of("kame", 1.35, KAME_JUMP), 1.6, "un homme de 19 ans")
	assert_gt(CharacterAge.height_of("alma", 1.3, BOTH_JUMPS), 1.55, "une femme de 19 ans")


func test_default_flags_are_the_current_game() -> void:
	var saved := HeroNames.flags
	HeroNames.flags = {"chapitre1.fini": true}
	assert_true(CharacterAge.is_adult("kame"))
	assert_false(CharacterAge.is_adult("alma"))
	HeroNames.flags = saved


## Les données tiennent : figures d'enfant connues, héros jouables, drapeaux posés par l'histoire.
func test_age_data_is_consistent() -> void:
	var models := DataFile.load_dict(CharacterModel.PATH)
	var figures: Dictionary = CharacterAge.data().get("figures", {})
	assert_eq(figures.size(), 4, "les deux jumeaux, Tidiane et Mariam")
	for figure: String in figures:
		var e: Dictionary = figures[figure]
		assert_true(models.has(figure), "%s : modèle d'enfant déclaré" % figure)
		assert_ne(String(e.adulte), figure)
		if e.has("heros"):
			assert_true(HeroSwitch.heroes().has(String(e.heros)), "%s : héros jouable" % figure)
		else:
			assert_true(bool(e.get("pnj", false)), "%s : compagnon explicitement non jouable" % figure)
			assert_true(DataFile.load_dict("res://data/recit/personnages.json").personnages.has(figure), "identité narrative connue")
		var adult := String(e.adulte)
		if models.has(adult):
			assert_eq(float(models[adult].taille), float(e.taille_adulte), "%s : même taille" % adult)
	assert_true(_scene_sets("chapitre1.fini"), "le saut de Kamé pose chapitre1.fini")
	assert_true(_scene_sets("chapitre3.fini"), "le saut de Sika pose chapitre3.fini")


## Chaque départ direct montre les jumeaux à l'âge de son chapitre.
func test_every_chapter_start_has_the_right_age() -> void:
	for file in DirAccess.get_files_at("res://data/debug_start"):
		var number := _chapter(file)
		if number < 0:
			continue
		var flags: Dictionary = DataFile.load_dict("res://data/debug_start/" + file).get("flags", {})
		assert_eq(CharacterAge.is_adult("kame", flags), number >= 2, "%s : âge de Kamé" % file)
		assert_eq(CharacterAge.is_adult("alma", flags), number >= 4, "%s : âge de Sika" % file)


## Tant que le modèle adulte n'est pas livré, le jeu montre l'enfant ; ensuite, l'adulte.
func test_game_keeps_the_child_until_the_adult_model_exists() -> void:
	for figure in ["kame", "alma"]:
		var adult := CharacterAge.figure_of(figure, BOTH_JUMPS)
		var expected: String = adult if CharacterModel.has_model(adult) else figure
		assert_eq(CharacterModel.figure_for(figure, BOTH_JUMPS), expected)
		assert_eq(CharacterModel.figure_for(figure, {}), figure)
	assert_eq(Locomotion.hero_path("kame", {}), Locomotion.PATH)
	assert_eq(Locomotion.hero_path("sika", KAME_JUMP), String(HeroSwitch.hero("sika").locomotion))
	for hero in ["kame", "sika"]:
		var path := Locomotion.hero_path(hero, BOTH_JUMPS)
		var model := String(DataFile.load_dict(path).get("model", ""))
		assert_true(ResourceLoader.exists(model), "%s : modèle de locomotion présent" % hero)


func _chapter(file: String) -> int:
	if not file.begins_with("chapitre"):
		return -1
	var digits := ""
	for ch in file.trim_prefix("chapitre"):
		if ch < "0" or ch > "9":
			break
		digits += ch
	return int(digits) if not digits.is_empty() else -1


func _scene_sets(flag: String) -> bool:
	for file in DirAccess.get_files_at("res://data/recit/scenes"):
		if FileAccess.get_file_as_string("res://data/recit/scenes/" + file).contains('"%s": true' % flag):
			return true
	return false

func test_tidiane_grows_at_kames_ellipse_without_becoming_a_playable_hero() -> void:
	assert_eq(CharacterAge.figure_of("tidiane", {}), "tidiane")
	assert_eq(CharacterAge.figure_of("tidiane", KAME_JUMP), "tidiane_adulte")
	assert_eq(CharacterModel.figure_for("tidiane", KAME_JUMP), "tidiane_adulte")
	assert_almost_eq(CharacterAge.height_of("tidiane", 1.45, KAME_JUMP), 1.75, .001)
	assert_eq(CharacterAge.figure_of_hero("tidiane"), "")
	assert_eq(CharacterAge.figure_of_hero(""), "")
	assert_eq(PortraitData2D.figure_of("tidiane", KAME_JUMP), CharacterAge.figure_of("tidiane", KAME_JUMP))


func test_mariam_grows_after_the_ellipse_without_a_written_age() -> void:
	assert_eq(CharacterAge.figure_of("mariam", {}), "mariam", "au prologue, la petite Mariam")
	assert_eq(CharacterAge.figure_of("mariam", KAME_JUMP), "mariam_grande")
	assert_almost_eq(float(CharacterModel.entry_of("mariam_grande").get("taille", 0.0)), 1.4, .001)
	assert_false(CharacterAge.entry("mariam").has("age"), "aucun âge n'est écrit pour Mariam")
