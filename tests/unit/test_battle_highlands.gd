extends GutTest
## Règles des Hautes Terres (dossier 10) : la meute des lycaons plus forte à trois, la rafale du
## col qui repousse un allié tous les trois tours de table, les aigles noirs qui visent l'allié le
## plus fragile, le Piqué du Grand Aigle sur le rang arrière, le Lien vital qui soigne le plus
## blessé, le Feu de berger qui suspend la Nuit glacée pour l'équipe.

const F := preload("res://tests/helpers/battle_fixture.gd")


func _battle(id: String, seed_: int = 1) -> Battle:
	var b := Battle.create(BattleCatalog.shared(), id, seed_)
	b.start()
	return b


func _ally(b: Battle, id: String) -> Combatant:
	return b.find(id)


func _foes(b: Battle, base_id: String) -> Array[Combatant]:
	var out: Array[Combatant] = []
	for c in b.side_of(Combatant.ENEMY):
		if c.base_id == base_id:
			out.append(c)
	return out


# --- La meute ----------------------------------------------------------------------------------

func test_the_pack_bites_harder_three_together() -> void:
	var b := _battle("ch10_bergeries_1")
	var pack := _foes(b, "lycaon_neiges")
	assert_eq(pack.size(), 3)
	assert_eq(b.tricks.highland.damage_mult(pack[0]), 1.25, "trois lycaons debout")
	pack[2].hp = 0
	assert_eq(b.tricks.highland.damage_mult(pack[0]), 1.0, "plus que deux : la meute se défait")
	assert_eq(b.tricks.highland.damage_mult(_ally(b, "sika")), 1.0, "l'équipe n'est pas une meute")


# --- La rafale du col --------------------------------------------------------------------------

func test_the_gust_pushes_an_ally_back_every_three_rounds() -> void:
	var b := _battle("ch10_ngambi")
	assert_false(b.tricks.highland.gust.is_empty())
	var gusts: Array[Dictionary] = []
	var ai := BattleAI.new(b, 3)
	var turns := 0
	while b.outcome.is_empty() and gusts.is_empty() and turns < 60:
		var events := b.next_turn()
		gusts.append_array(F.of_type(events, "rafale"))
		if b.current != null and gusts.is_empty():
			b.perform(ai.choose())
		turns += 1
	assert_eq(gusts.size(), 1, "une rafale")
	var fighting := b.fighters.filter(func(c: Combatant) -> bool: return c.is_fighting()).size()
	assert_between(b.turn_count, 3 * fighting - 2, 3 * fighting + 2, "au troisième tour de table")
	assert_true(b.find(String(gusts[0].uid)).is_ally(), "le vent pousse un allié")


func test_no_gust_without_wind() -> void:
	var b := _battle("ch10_cretes_1")
	assert_true(b.tricks.highland.gust.is_empty())


# --- Les aigles noirs --------------------------------------------------------------------------

func test_black_eagles_aim_at_the_most_fragile_ally() -> void:
	var b := _battle("ch10_aigles_sentier")
	var eagle := _foes(b, "aigle_noir")[0]
	assert_eq(eagle.aim, "fragile")
	F.give_turn(b, eagle.uid)
	var weakest: Combatant = null
	for c in b.side_of(Combatant.ALLY):
		if weakest == null or int(c.stats.defense) < int(weakest.stats.defense):
			weakest = c
	for seed_ in 5:
		var ai := BattleAI.new(b, seed_)
		var action := ai.choose()
		assert_eq(action.targets, [weakest.uid] as Array[String], "graine %d" % seed_)


# --- Le Piqué du Grand Aigle --------------------------------------------------------------------

func test_eagle_dive_strikes_the_whole_back_row() -> void:
	var b := _battle("ch10_cretes_1")
	var sika := _ally(b, "sika")
	sika.energy = 100
	var events := F.act(b, "technique", "sika", "pique_aigle")
	var hit := {}
	for e in F.of_type(events, "degats"):
		hit[e.uid] = true
	for c in b.side_of(Combatant.ENEMY):
		assert_eq(hit.has(c.uid), c.row == "arriere", c.uid)
	assert_eq(hit.size(), 2, "les deux archers")
	F.give_turn(b, "sika")
	sika.energy = 100
	assert_ne(b.rules.technique_reason(sika, "pique_aigle"), "", "une fois par combat")


func test_eagle_dive_falls_on_the_front_when_the_back_is_empty() -> void:
	var b := _battle("ch10_beliers")
	_ally(b, "sika").energy = 100
	var events := F.act(b, "technique", "sika", "pique_aigle")
	assert_eq(F.of_type(events, "degats").size(), 2, "les deux béliers")


# --- Le Lien vital -----------------------------------------------------------------------------

func test_vital_link_heals_the_most_hurt_ally() -> void:
	var b := _battle("ch10_cretes_1")
	var sika := _ally(b, "sika")
	sika.energy = 100
	var hurt := _ally(b, "ndeye")
	hurt.hp = roundi(hurt.max_hp * 0.3)
	var before := hurt.hp
	var foe := b.side_of(Combatant.ENEMY)[0]
	var events := F.act(b, "technique", "sika", "lien_vital", [foe.uid] as Array[String])
	var dealt := int(F.of_type(events, "degats")[0].montant)
	assert_gt(dealt, 0)
	assert_eq(F.of_type(events, "lien_vital").size(), 1)
	assert_eq(hurt.hp - before, dealt, "ce que l'ennemi perd, Ndèye le gagne")


# --- Le Feu de berger -------------------------------------------------------------------------

func test_shepherd_fire_lifts_the_freezing_night_for_the_team() -> void:
	var b := _battle("ch10_bergeries_1")
	assert_eq(b.terrain.id, "nuit_glacee")
	var tamo := _ally(b, "tamo")
	var foe := b.side_of(Combatant.ENEMY)[0]
	assert_almost_eq(b.terrain.heal_mult({}, tamo), 0.8, 0.001, "la Nuit glacée gêne les soins")
	tamo.active = true
	tamo.energy = 100
	var events := F.act(b, "technique", "tamo", "feu_de_berger")
	assert_eq(F.of_type(events, "feu_de_berger").size(), 1)
	assert_gt(F.of_type(events, "effet").size(), 0, "Bouclier léger")
	assert_almost_eq(b.terrain.heal_mult({}, tamo), 1.0, 0.001, "le feu réchauffe l'équipe")
	assert_almost_eq(b.terrain.shield_mult(tamo), 1.0, 0.001)
	assert_almost_eq(b.terrain.heal_mult({}, foe), 0.8, 0.001, "pas les lycaons")
	b.terrain.turns = b.terrain.fire_until
	assert_almost_eq(b.terrain.heal_mult({}, tamo), 0.8, 0.001, "trois tours de table, puis le froid")


func test_the_team_ai_lights_the_fire_only_against_the_cold() -> void:
	var b := _battle("ch10_cretes_1")
	var tamo := _ally(b, "tamo")
	tamo.energy = 100
	F.give_turn(b, "tamo")
	for seed_ in 10:
		assert_ne(BattleAI.new(b, seed_).choose().id, "feu_de_berger", "pas de froid aux crêtes, de jour")
