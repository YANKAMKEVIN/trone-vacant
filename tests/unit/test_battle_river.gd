extends GutTest
## Règles du Grand Fleuve (dossier 09) : le combat « Fuir » (avancer vers les pirogues, jamais de
## défaite, sans expérience), Modou qui ne descend pas sous la moitié à l'embuscade, frappe le
## premier et change de garde, la chaîne qui tombe avec ses deux treuils, le Remous d'Ekwalla
## contre la crue, la fumée du sel, les gardes du péage qui se rendent.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _battle(id: String, seed_: int = 1) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, seed_)
	b.start()
	return b


func _ally(b: Battle) -> Combatant:
	return b.side_of(Combatant.ALLY)[0]


# --- Fuir -----------------------------------------------------------------------------------

func test_ambush_opens_with_the_enemy_and_offers_to_advance() -> void:
	var b := _battle("ch9_embuscade")
	assert_eq(b.opening, "embuscade")
	assert_true(b.objective.is_escape())
	assert_true(b.moments.unlosable)
	b.next_turn()
	assert_eq(b.current.side, Combatant.ENEMY, "ses hommes jouent les premiers")
	var hero := _ally(b)
	var ids := []
	for cmd in BattleMenu.new(b).commands(hero):
		ids.append(cmd.id)
	assert_has(ids, "avancer")


func test_the_team_advances_one_case_per_team_turn() -> void:
	var b := _battle("ch9_embuscade")
	var team := b.side_of(Combatant.ALLY)
	var first := F.act(b, "avancer", team[0].uid)
	assert_eq(F.of_type(first, "avancee").size(), 1)
	assert_eq(b.objective.progress, 1)
	F.give_turn(b, team[0].uid)
	assert_ne(b.rules.check(BattleAction.make("avancer", team[0].uid)), "", "pas deux fois de suite")
	for i in range(1, team.size()):
		F.act(b, "defendre", team[i].uid)
	F.give_turn(b, team[0].uid)
	assert_eq(b.rules.check(BattleAction.make("avancer", team[0].uid)), "", "chacun a joué : on repart")


func test_reaching_the_canoes_wins_without_experience() -> void:
	var b := _battle("ch9_embuscade")
	var team := b.side_of(Combatant.ALLY)
	for step in b.objective.cases:
		F.act(b, "avancer", team[0].uid)
		if b.outcome.is_empty():
			for i in range(1, team.size()):
				F.act(b, "defendre", team[i].uid)
	assert_eq(b.outcome, "victoire")
	assert_true(b.objective.escaped)
	assert_eq(b.experience(), 0, "on a fui : personne n'a été vaincu")


func test_the_ambush_never_ends_in_defeat() -> void:
	for seed_ in 5:
		var b := _battle("ch9_embuscade", seed_)
		for c in b.side_of(Combatant.ALLY):
			c.hp = 0
			c.fell = true
		var events: Array[Dictionary] = []
		b._check_end(events)
		assert_ne(b.outcome, "defaite", "jamais de game over à l'embuscade")


func test_modou_cannot_fall_below_half_at_the_ambush() -> void:
	var b := _battle("ch9_embuscade")
	var modou := b.find("modou_embuscade")
	var events: Array[Dictionary] = []
	b.resolver.hurt(modou, 999999, _ally(b), events)
	assert_eq(modou.hp, roundi(modou.max_hp * 0.5))
	assert_true(modou.is_up())


func test_whole_escape_simulation_always_reaches_the_canoes() -> void:
	for seed_ in 20:
		var b := BattleSim.play(BattleCatalog.shared(), "ch9_embuscade", seed_)
		assert_eq(b.outcome, "victoire", "graine %d" % seed_)


# --- Modou ----------------------------------------------------------------------------------

func test_modou_strikes_first() -> void:
	for id in ["ch9_modou_tour", "ch9_modou_salle", "ch9_embuscade"]:
		var b := _battle(id)
		b.next_turn()
		assert_eq(b.current.base_id, "modou" if id != "ch9_embuscade" else "modou_embuscade", id)


func test_modou_changes_guard_at_half_and_hunts_the_weakest() -> void:
	var b := _battle("ch9_modou_salle")
	var modou := b.find("modou")
	var events: Array[Dictionary] = []
	b.resolver.hurt(modou, modou.max_hp / 2 + 10, _ally(b), events)
	b._check_end(events)
	assert_eq(F.of_type(events, "phase").size(), 1)
	assert_true(modou.has_effect("bouclier"), "Garde de fer")
	assert_true(modou.focus_weakest)
	var allies := b.side_of(Combatant.ALLY)
	allies[2].hp = 5
	F.give_turn(b, modou.uid)
	var ai := BattleAI.new(b, 1)
	for i in 5:
		var a := ai.choose()
		if not a.targets.is_empty() and a.id != "garde_de_fer":
			assert_eq(a.targets[0], allies[2].uid, "il vise le plus faible")
	b._check_end(events)
	assert_eq(F.of_type(events, "phase").size(), 1, "une seule fois")


# --- La chaîne ------------------------------------------------------------------------------

func test_breaking_both_winches_drops_the_chain() -> void:
	var b := _battle("ch9_modou_tour")
	var events: Array[Dictionary] = []
	var winches := b.side_of(Combatant.ENEMY).filter(func(c: Combatant) -> bool: return c.base_id == "treuil")
	assert_eq(winches.size(), 2)
	b.resolver.hurt(winches[0], 99999, _ally(b), events)
	b._check_end(events)
	assert_eq(b.outcome, "", "un treuil ne suffit pas")
	b.resolver.hurt(winches[1], 99999, _ally(b), events)
	b._check_end(events)
	assert_eq(b.outcome, "victoire", "la chaîne tombe, Modou debout")
	assert_true(b.find("modou").is_up())


func test_winches_never_act() -> void:
	var b := _battle("ch9_modou_tour")
	var ai := BattleAI.new(b, 3)
	for i in 40:
		b.next_turn()
		if not b.outcome.is_empty():
			break
		assert_ne(b.current.base_id, "treuil")
		b.perform(ai.choose())


# --- Crue, fumée, reddition -------------------------------------------------------------------

func test_remous_spares_the_team_from_the_next_flood() -> void:
	var b := _battle("ch9_vannes")
	var ekwalla := b.find("ekwalla")
	var played := F.act(b, "technique", ekwalla.uid, "remous_ekwalla")
	assert_eq(F.of_type(played, "refus").size(), 0)
	var front := b.side_of(Combatant.ALLY).filter(func(c: Combatant) -> bool:
		return c.row == "avant" and c.imprint != "eau")
	assert_false(front.is_empty())
	for c in front:
		assert_true(c.flood_guard)
	var events: Array[Dictionary] = []
	for i in 30:
		b.terrain.on_turn(b, front[0], events)
	assert_false(F.of_type(events, "protege_crue").is_empty(), "la montée les épargne une fois")
	assert_false(front[0].flood_guard)


func test_salt_smoke_scrambles_everyone() -> void:
	var b := _battle("ch9_modou_salle")
	var events: Array[Dictionary] = []
	b.moments.on_turn(16, events)
	for c in b.fighters:
		if c.is_fighting():
			assert_true(c.has_effect("brouille"), c.uid)


func test_toll_guards_surrender_and_can_be_spared() -> void:
	var b := _battle("ch9_cour_yao")
	var guard := b.find("garde_peage#1")
	var events: Array[Dictionary] = []
	b.resolver.hurt(guard, roundi(guard.max_hp * 0.8), _ally(b), events)
	assert_eq(F.of_type(events, "reddition").size(), 1)
	assert_has(b.surrendered(), "garde_peage")


func test_water_unlocks_at_the_ford() -> void:
	var unlocks := DataFile.load_dict("res://data/recit/deblocages.json")
	assert_eq(String(unlocks.systemes["impregnation.eau"].drapeau), "deblocage.eau")
