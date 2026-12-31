extends GutTest
## Profils du récit : réutiliser le vrai personnage, sans capsule/silhouette malgré son art livré.

func test_ndeye_in_the_twins_duel_uses_her_painted_figure() -> void:
	var battle := Battle.create(BattleCatalog.shared(), "ch11_jumeaux_kame", 17)
	var stage := BattleStage2D.new()
	add_child_autofree(stage)
	stage.build(battle)
	var body := stage.figure("ndeye_adverse").find_child("Peint", true, false) as Sprite3D
	assert_eq(str(body.get_meta("figure", "")), "ndeye", "le duel montre Ndèye, pas une silhouette")
	assert_true(Figure2D.has_art("ndeye"))


func test_named_fighters_with_delivered_models_have_real_3d_bodies() -> void:
	var catalog := BattleCatalog.shared()
	for id: String in ["ndeye", "tano", "coumba", "ndeye_eleve", "tano_eleve", "ndeye_adverse"]:
		var profile: Dictionary = catalog.fighters[id]
		var actor := Combatant.from_profile(id, profile, Combatant.ENEMY, 0)
		var body := BattleFigure.make(actor, profile)
		add_child_autofree(body)
		var model: CharacterModel = null
		for child in body.get_children():
			if child is CharacterModel:
				model = child
		assert_not_null(model, id + " : modèle livré, pas une capsule")
		if model != null:
			assert_not_null(model.skeleton, id + " : squelette réellement importé")


func test_training_and_scout_aliases_use_the_existing_2d_identity() -> void:
	var stage := BattleStage2D.new()
	autofree(stage)
	var aliases := {"ndeye_eleve": "ndeye", "tano_eleve": "tano", "yande_eclaireuse": "yande"}
	for id: String in aliases:
		var profile: Dictionary = BattleCatalog.shared().fighters[id]
		var actor := Combatant.from_profile(id, profile, Combatant.ENEMY, 0)
		var body := stage._make_figure(actor, profile)
		autofree(body)
		var sprite := body.find_child("Peint", true, false) as Sprite3D
		assert_eq(str(sprite.get_meta("figure", "")), str(aliases[id]), id)


func test_scout_alias_uses_yandes_delivered_model_and_keeps_her_painting() -> void:
	var profile: Dictionary = BattleCatalog.shared().fighters.yande_eclaireuse
	assert_eq(str(profile.get("figure_2d", "")), "yande")
	assert_eq(str(profile.get("figure", "")), "yande")
	assert_true(CharacterModel.has_model(str(profile.figure)), "le modèle de Yandé est livré")


func test_allied_bakary_keeps_bakarys_identity_in_both_dimensions() -> void:
	var profile: Dictionary = BattleCatalog.shared().fighters.bakary_allie
	var actor := Combatant.from_profile("bakary_allie", profile, Combatant.ALLY, 0)
	var body := BattleFigure.make(actor, profile)
	add_child_autofree(body)
	var model: CharacterModel = null
	for child in body.get_children():
		if child is CharacterModel:
			model = child
	assert_not_null(model)
	if model != null:
		assert_eq(model.id, "bakary", "son modèle livré, pas le capitaine générique")
	var stage := BattleStage2D.new()
	autofree(stage)
	var painted := stage._make_figure(actor, profile)
	autofree(painted)
	var sprite := painted.find_child("Peint", true, false) as Sprite3D
	assert_eq(str(sprite.get_meta("figure", "")), "bakary", "même identité qu'en adversaire")


func test_owona_keeps_his_story_body_and_painting_in_all_three_fight_profiles() -> void:
	var stage := BattleStage2D.new()
	autofree(stage)
	for id: String in ["owona", "owona_lacs", "owona_brume"]:
		var profile: Dictionary = BattleCatalog.shared().fighters[id]
		var actor := Combatant.from_profile(id, profile, Combatant.ENEMY, 0)
		var body := BattleFigure.make(actor, profile)
		add_child_autofree(body)
		var model := body.get_child(0) as CharacterModel
		assert_not_null(model, id + " : corps du Traqueur, pas une capsule")
		if model != null:
			assert_eq(model.id, "owona", id + " : même homme avant / pendant / après le combat")
			assert_eq(model.model_path, CharacterModel.resolve(str(CharacterModel.entry_of("owona").model)))
		var painted := stage._make_figure(actor, profile)
		autofree(painted)
		var sprite := painted.find_child("Peint", true, false) as Sprite3D
		assert_eq(str(sprite.get_meta("figure", "")), "owona", id + " : sa peinture livrée")
