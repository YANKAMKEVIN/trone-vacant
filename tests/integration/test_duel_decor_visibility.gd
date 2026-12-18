extends GutTest
## Régression native : le poteau de frappe sans collision cachait tout le garde à 65°.
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}

func after_each() -> void:
	HeroNames.flags = _flags

func test_legacy_post_is_detected_and_both_fighters_get_a_clear_angle() -> void:
	var helper = load("res://tools/capture/capture_mouvements_impl.gd").new()
	var court: Place = helper.make_court(get_tree())
	autofree(court)
	# La cour jouable n'a plus ces poteaux. Garder le vrai modèle et son implantation
	# comme témoin explicite, sans obliger le décor livré à conserver l'ancien défaut.
	var legacy := DataFile.load_dict("res://tests/fixtures/decor/cour_poteaux_anciens.json")
	for prop: Dictionary in legacy.props:
		court.get_node("Salle/Objets").add_child(PropPlacer.place(prop))
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	stage.process_mode = Node.PROCESS_MODE_ALWAYS
	var encounters := Node.new()
	var screen := Node.new()
	court.add_child(encounters)
	encounters.add_child(screen)
	screen.add_child(stage)  # même profondeur que Place → Rencontres → Combat → Terrain
	stage.build(battle, false)
	await wait_process_frames(3)  # laisser les arrivées différées du lieu finir avant son nettoyage
	var lead := stage._body("kame")
	var enemy := stage._body("garde_essomba#1")
	var spec := AuthoredDuel3D.framing(stage, battle, stage.camera_spec())
	var decor := BattleDecorSight.meshes(stage)
	assert_false(decor.is_empty(), "les vrais accessoires du lieu participent au contrôle")
	var blocked := spec.duplicate(true)
	blocked.biais_deg = 65.0
	var old := BattleFraming.base(lead, [], [enemy], blocked, stage.aspect())
	assert_gt(BattleDecorSight.blocked(stage, old, [lead, enemy], decor), 0,
		"reproduit le poteau visible dans la première capture native")
	assert_eq(BattleDecorSight.blocked(stage, stage.camera.transform, [lead, enemy], decor), 0)
	assert_eq(spec.tour.biais_deg, spec.biais_deg, "le plan de tour garde l'angle dégagé")
	assert_true(BattleFraming.fits(stage.camera.transform, float(spec.champ), stage.aspect(),
		lead, [], [enemy], spec), "le cadre reste entier après le choix de l'angle")
