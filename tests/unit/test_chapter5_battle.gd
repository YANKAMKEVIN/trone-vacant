extends GutTest
## Les combats du chapitre 5 (dossier 05, « Combats ») : les déserteurs se rendent à 25 % de
## leurs PV, la Borgne et Massamba appellent un renfort à la moitié des leurs (une fois, jamais
## plus de quatre ennemis), le Tambour de guerre fait avancer un allié et lui donne de l'Énergie,
## l'Ordre de la Lance pousse ses gardes, le toit souffle l'harmattan, la technique de province
## de Nafi gagne +25 % quand les Savanes sont Favorables ou Jurées.


func _battle(id: String) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, 5)
	b.start()
	return b


func _first(b: Battle, base_id: String) -> Combatant:
	for c in b.fighters:
		if c.base_id == base_id:
			return c
	return null


func test_deserters_surrender_at_a_quarter() -> void:
	var b := _battle("ch5_camp")
	var d := _first(b, "deserteur")
	var events: Array[Dictionary] = []
	b.resolver.hurt(d, d.max_hp - int(d.max_hp * 0.3), null, events)
	assert_true(d.is_up(), "à 30 % il se bat encore")
	b.resolver.hurt(d, int(d.max_hp * 0.1), null, events)
	assert_false(d.is_up())
	assert_true(d.surrendered)
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "reddition" and e.uid == d.uid))
	assert_has(b.surrendered(), "deserteur")
	assert_does_not_have(b.surrendered(), "chef_deserteurs")


func test_beasts_and_lance_soldiers_never_surrender() -> void:
	var catalog := BattleCatalog.shared()
	for id in ["hyene", "la_borgne", "lancier_lance", "garde_bouclier", "massamba"]:
		assert_eq(float((catalog.fighters[id] as Dictionary).get("reddition", 0.0)), 0.0, id)


func test_massamba_blows_his_horn_once_at_half() -> void:
	var b := _battle("ch5_massamba")
	var drum := _first(b, "tambour_guerre")
	assert_false(drum.active, "le tambour attend en bas de l'escalier")
	assert_eq(b.side_of(Combatant.ENEMY).size(), 3)
	var m := _first(b, "massamba")
	var events: Array[Dictionary] = []
	b.resolver.hurt(m, int(m.max_hp * 0.3), null, events)
	assert_false(drum.active, "pas avant la moitié")
	b.resolver.hurt(m, int(m.max_hp * 0.25), null, events)
	assert_true(drum.active)
	assert_true(events.any(func(e: Dictionary) -> bool: return e.type == "renfort" and e.uid == drum.uid))
	assert_eq(b.side_of(Combatant.ENEMY).size(), 4, "jamais plus de quatre")
	events.clear()
	b.resolver.hurt(m, 10, null, events)
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "renfort"), "une seule fois")


func test_an_uncalled_reinforcement_gives_no_experience() -> void:
	var b := _battle("ch5_la_borgne")
	var xp_called := 0
	for c in b.side_of(Combatant.ENEMY):
		xp_called += int(b.catalog.fighters[c.base_id].xp)
	b.outcome = "victoire"
	assert_eq(b.experience(), xp_called)


func test_no_reinforcement_when_four_stand() -> void:
	var b := _battle("ch5_massamba")
	var drum := _first(b, "tambour_guerre")
	var extra := Combatant.from_profile("garde_bouclier", b.catalog.fighters["garde_bouclier"], Combatant.ENEMY, 9)
	extra.uid = "garde_bouclier#9"
	b.fighters.append(extra)
	var events: Array[Dictionary] = []
	b.call_reinforcement(_first(b, "massamba"), events)
	assert_false(drum.active)
	assert_true(events.is_empty())


func test_war_drum_pushes_an_ally_and_feeds_it() -> void:
	var b := _battle("ch5_abords")
	var drum := _first(b, "tambour_guerre")
	var spear := _first(b, "lancier_lance")
	spear.energy = 0
	var before := spear.ready_at
	var events: Array[Dictionary] = []
	b.resolver.use(drum, "battement_de_guerre", [spear.uid] as Array[String], events)
	assert_lt(spear.ready_at, before + 0.0001)
	assert_eq(spear.energy, 20)
	assert_false(events.any(func(e: Dictionary) -> bool: return e.type == "degats"), "il ne frappe pas")


func test_order_of_the_lance_pulls_the_guards() -> void:
	var b := _battle("ch5_massamba")
	var m := _first(b, "massamba")
	var guards := b.side_of(Combatant.ENEMY).filter(func(c: Combatant) -> bool: return c.base_id == "garde_bouclier")
	b.queue.now = 0.0
	for g: Combatant in guards:
		g.ready_at = 50.0
	var events: Array[Dictionary] = []
	b.resolver.use(m, "ordre_de_la_lance", [] as Array[String], events)
	for g: Combatant in guards:
		assert_lt(g.ready_at, 50.0)


func test_the_roof_blows_harmattan() -> void:
	var b := _battle("ch5_massamba")
	assert_true(b.terrain.is_active())
	assert_eq(b.terrain.id, "harmattan")
	assert_gt(b.terrain.turns_to_pulse(), 0)
	assert_false(_battle("ch5_caves").terrain.is_active())


func test_province_technique_grows_with_the_oath() -> void:
	var b := _battle("ch5_massamba")
	var nafi := _first(b, "nafi")
	var base := int(b.resolver.technique_for(nafi, "poussiere_harmattan").puissance)
	var flags := {"allegeance.hautes_savanes.anciens": 30, "allegeance.hautes_savanes.jeunes": 30}
	b.technique_mults = ProvinceAllegiance.technique_mults(flags)
	assert_eq(int(b.resolver.technique_for(nafi, "poussiere_harmattan").puissance), roundi(base * 1.25))
	assert_eq(ProvinceAllegiance.technique_mults({}), {})


func test_harmattan_dust_slows_every_enemy_two_turns() -> void:
	var b := _battle("ch5_caves")
	var nafi := _first(b, "nafi")
	var events: Array[Dictionary] = []
	b.resolver.use(nafi, "poussiere_harmattan", [] as Array[String], events)
	for e in b.side_of(Combatant.ENEMY):
		if e.is_up():
			assert_true(e.has_effect("ralenti"), e.uid)
			assert_eq(int(e.effects["ralenti"].turns), 2)


func test_nafi_and_the_wind() -> void:
	var catalog := BattleCatalog.shared()
	var nafi: Dictionary = catalog.fighters["nafi"]
	assert_eq(nafi.armes, ["fronde"])
	for t in ["pierre_aveuglante", "double_jet", "poussiere_harmattan"]:
		assert_has(nafi.techniques, t)
	assert_has(catalog.fighters["kame"].impregnations, "vent")
	var unlocks := DataFile.load_dict("res://data/recit/deblocages.json")
	assert_true(unlocks.systemes.has("impregnation.vent"))
	assert_eq(str(catalog.encounters["ch5_massamba"].equipe[0].impregnation), "vent")


## Bug vu à la capture : la plaque du Tambour, encore en bas de l'escalier, s'affichait.
func test_hidden_reinforcement_has_no_plate() -> void:
	var b := _battle("ch5_massamba")
	var stage := BattleStage.new()
	add_child_autofree(stage)
	stage.build(b, true)
	var hud := BattleHud.new()
	add_child_autofree(hud)
	hud.setup(b, stage)
	var drum := _first(b, "tambour_guerre")
	assert_false((hud._plates[drum.uid] as Control).visible)
	var events: Array[Dictionary] = []
	b.call_reinforcement(_first(b, "massamba"), events)
	hud.refresh()
	assert_true((hud._plates[drum.uid] as Control).visible)
