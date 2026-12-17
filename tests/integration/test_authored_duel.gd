extends GutTest
var _flags: Dictionary

func before_each() -> void:
	_flags = HeroNames.flags.duplicate(true)
	HeroNames.flags = {}

func after_each() -> void:
	HeroNames.flags = _flags

func _stage(duel: bool) -> BattleDirector:
	var battle := Battle.create(BattleCatalog.shared(), "essai_gardes", 17)
	if duel:
		battle.fighters.assign([battle.find("kame"), battle.find("garde_essomba#1")])
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(battle)
	return BattleDirector.new(stage, battle)

func test_duel_frames_both_bodies_including_feet_on_landscape_screens() -> void:
	var d := _stage(true)
	var s := AuthoredDuel3D.framing(d.stage, d.battle, d.stage.camera_spec())
	var hero := d.stage._body("kame")
	var enemy := d.stage._body("garde_essomba#1")
	assert_true(s.pieds_dans_cadre)
	for aspect in [16.0 / 9.0, 2340.0 / 1080.0]:
		var frame := BattleFraming.base(hero, [], [enemy], s, aspect)
		assert_true(BattleFraming.fits(frame, s.champ, aspect, hero, [], [enemy], s))
		assert_gt(BattleFraming.screen_height(frame, s.champ, aspect, hero), 0.24)
		for body in [hero, enemy]:
			var feet := BattleFraming.on_screen(frame, s.champ, aspect, body.pieds)
			assert_between(feet.y, float(s.cadre.haut), float(s.cadre.bas))
	d._motion_id = "frapper_garde"
	assert_true(AuthoredDuel3D.guard_basic(d, "garde_essomba#1"))
	var limited := d.stage.camera_spec()
	limited.recul_max = 3.0
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, limited).recul_max, 3.0)
	d.stage.figure("garde_essomba#1").set_meta("taille", 0.8)
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, limited), limited,
		"les cibles basses conservent leur cadrage")

func test_group_keeps_its_camera_and_only_authored_basic_attack_gets_contact_effect() -> void:
	var d := _stage(false)
	var s := d.stage.camera_spec()
	assert_eq(AuthoredDuel3D.framing(d.stage, d.battle, s), s)
	d._motion_id = "frapper_garde"
	assert_false(AuthoredDuel3D.guard_basic(d, "garde_essomba#1"), "les groupes gardent leur effet")
	d._motion_id = "frapper_lance"
	assert_true(AuthoredDuel3D.basic(d, "kame"))
	var plan := d.plan_of({"uid": "kame", "technique": "frapper_lance"})
	assert_eq(AuthoredDuel3D.plan(d, plan, "kame").camera, "duel_lance")
	assert_eq(plan.camera, "epaule", "ne modifie pas le plan partagé")
	assert_false(AuthoredDuel3D.basic(d, "garde_essomba#1"))
	for id in ["percee", "balayage", "lance_d_orage"]:
		d._motion_id = id
		assert_false(AuthoredDuel3D.basic(d, "kame"), "effets propres conservés pour " + id)
	var contact: Dictionary = FxParticles.BURSTS.contact_lance
	assert_lt(int(contact.n), int(FxParticles.BURSTS.eclat.n))
	assert_lt(float(contact.taille), 0.05, "le contact ne masque pas les mains")
