extends GutTest
## Le décor du banc reste visible : aucun carton de chapitre figé devant le combat.

func test_court_capture_hides_every_world_overlay_and_uses_morning() -> void:
	var helper := load("res://tools/capture/capture_mouvements_impl.gd").new() as RefCounted
	var court := helper.call("make_court", get_tree()) as Place
	autofree(court)
	await wait_process_frames(3)  # l'arrivée du récit crée ses calques en différé
	assert_null(court.story.motion, "aucun carton ne démarre derrière le banc figé")
	assert_eq(court.state.moment, "matin")
	assert_eq(court.climate.moment, "matin")
	assert_false(court.player.visible)
	var layers := court.find_children("*", "CanvasLayer", true, false)
	assert_gt(layers.size(), 1, "dialogue et cinématique ont des calques distincts")
	for layer: CanvasLayer in layers:
		assert_false(layer.visible, str(layer.get_path()) + " ne masque pas le banc")


func test_capture_does_not_label_the_guards_contact_support_as_retreat() -> void:
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var old_flags := HeroNames.flags.duplicate(true)
	HeroNames.flags = {}
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	stage.speed = 8.0
	add_child_autofree(stage)
	stage.build(battle)
	var d := BattleDirector.new(stage, battle)
	d._motion_id = "frapper_garde"
	var actor := stage.figure("garde_essomba#1")
	d._gesture("garde_essomba#1", "estoc", "kame")
	await d._wait_contact("garde_essomba#1")
	assert_true(BattleFootwork.of(actor).active, "l'appui du contact est encore actif")
	assert_false(helper._retreat_started(actor), "ne pas capturer cet appui comme un retrait")
	assert_true(BattleMotionTravel.retreat(d, "garde_essomba#1"))
	assert_true(helper._retreat_started(actor), "le vrai retour est maintenant en cours")
	await BattleApproach.wait_return(d, "garde_essomba#1")
	assert_false(helper._retreat_started(actor), "un ancien tween ne valide pas une nouvelle phase")
	HeroNames.flags = old_flags


func test_preview_age_survives_place_initialisation_and_builds_the_actual_adult_model() -> void:
	var old_flags := HeroNames.flags.duplicate(true)
	var helper = load("res://tools/capture/capture_duel_vivant_impl.gd").new()
	for adult in [true, false]:
		HeroNames.flags = {"chapitre1.fini": not adult} # état contraire avant création du décor
		var court: Place = helper.make_court(get_tree(), adult)
		autofree(court)
		await wait_process_frames(3)
		var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
		battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
		var stage := BattleStage.new()
		court.add_child(stage)
		stage.build(battle, false)
		assert_eq(CharacterAge.is_adult("kame"), adult)
		assert_eq("adulte" in AuthoredCombat3D.body(stage.figure("kame")).model_path, adult)
		assert_eq(CharacterAge.is_adult("kame"), "adulte" in AuthoredCombat3D.body(stage.figure("kame")).model_path)
	HeroNames.flags = old_flags
