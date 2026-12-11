extends GutTest
## Maîtrise (dossier des systèmes v0, section Progression ; chapitre 2) : branches ouvertes par
## l'histoire, crans dans l'ordre, points libres, répartir au foyer, effets en combat, sauvegarde v7.

const KAME_OPEN := {"deblocage.lance": true, "deblocage.sabre": true}


func _party(xp: int = 1080) -> PartyState:
	return PartyState.from_dict({"actifs": ["kame", "tidiane_guerrier"],
		"membres": {"kame": {"xp": xp}, "tidiane_guerrier": {"xp": 1080}}})


func test_data_is_valid() -> void:
	assert_eq(Mastery.shared().validate(BattleCatalog.shared()), [] as Array[String])


func test_branches_open_with_the_story() -> void:
	var m := Mastery.shared()
	assert_eq(m.open_branches("kame", {}), [] as Array[String], "rien avant l'histoire")
	assert_eq(m.open_branches("kame", KAME_OPEN), ["kame_lance", "kame_sabre"] as Array[String])
	assert_eq(m.open_branches("tidiane_guerrier", {}), ["tidiane"] as Array[String],
		"la branche d'un compagnon est ouverte dès qu'il est là")


func test_points_come_every_two_levels() -> void:
	var m := Mastery.shared()
	var party := _party()  # 1080 xp = niveau 7
	assert_eq(PartyProgress.new().level(party, "kame"), 7)
	assert_eq(m.earned(party, "kame"), 3)
	assert_eq(m.free_points(party, "kame"), 3)


func test_crans_are_taken_in_order_with_points() -> void:
	var m := Mastery.shared()
	var party := _party()
	assert_eq(m.refusal(party, "kame", "lance_2", KAME_OPEN), "ordre")
	assert_eq(m.refusal(party, "kame", "masse_1", KAME_OPEN), "fermee", "masse pas encore ouverte")
	assert_eq(m.refusal(party, "kame", "tidiane_1", KAME_OPEN), "inconnu", "pas sa branche")
	assert_true(m.take(party, "kame", "lance_1", KAME_OPEN))
	assert_eq(m.refusal(party, "kame", "lance_1", KAME_OPEN), "pris")
	assert_true(m.take(party, "kame", "lance_2", KAME_OPEN))
	assert_eq(m.free_points(party, "kame"), 0)
	assert_eq(m.refusal(party, "kame", "sabre_1", KAME_OPEN), "points")
	assert_false(m.take(party, "kame", "sabre_1", KAME_OPEN))
	assert_eq(party.mastery("kame"), ["lance_1", "lance_2"] as Array[String])


func test_reset_gives_every_point_back() -> void:
	var m := Mastery.shared()
	var party := _party()
	m.take(party, "kame", "lance_1", KAME_OPEN)
	m.take(party, "tidiane_guerrier", "tidiane_1", {})
	assert_eq(m.reset(party), 2)
	assert_eq(party.mastery("kame"), [] as Array[String])
	assert_eq(m.free_points(party, "kame"), 3)


func test_effects_add_up() -> void:
	var m := Mastery.shared()
	var party := PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"xp": 30000,
		"maitrise": ["lance_1", "lance_2", "lance_3", "feu_1", "feu_2", "lance_4", "lance_5"]}}})
	var e := m.effects(party, "kame")
	assert_almost_eq(float(e.armes.lance), 0.2, 0.0001)
	assert_eq(e.techniques, ["trait_du_pere", "cercle_de_lance"])
	assert_almost_eq(float(e.stats.defense), 0.08, 0.0001)
	assert_almost_eq(float(e.impregnations.feu.chance), 0.1, 0.0001)
	assert_almost_eq(float(e.impregnations.feu.degats), 0.1, 0.0001)
	assert_eq(m.team_effects(_party()), {}, "sans cran, rien en combat")


func test_party_keeps_crans_and_drops_garbage() -> void:
	var party := PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {
		"maitrise": ["lance_1", "", 4, "lance_1", "lance_2"]}}})
	assert_eq(party.mastery("kame"), ["lance_1", "lance_2"] as Array[String])
	var again := PartyState.from_dict(party.to_dict())
	assert_eq(again.mastery("kame"), ["lance_1", "lance_2"] as Array[String])
	assert_false(party.set_mastery("inconnu", ["x"] as Array[String]))


func test_battle_applies_mastery() -> void:
	var party := PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"xp": 30000,
		"impregnation": "feu", "maitrise": ["lance_1", "lance_2", "lance_3", "lance_4",
		"lance_5", "feu_1", "feu_2"]}}})
	var b := Battle.create(BattleCatalog.shared(), "ch1_poteau", 1, "normal", {},
		PartyProgress.new().levels(party))
	var kame: Combatant = b.fighters[0]
	var before_def := float(kame.stats.defense)
	var before_power := int(b.resolver.technique_for(kame, "frapper_lance").puissance)
	kame.imprint = "feu"
	b.apply_mastery(Mastery.shared().team_effects(party))
	assert_has(kame.techniques, "trait_du_pere")
	assert_has(kame.techniques, "cercle_de_lance")
	assert_eq(float(kame.stats.defense), float(roundi(before_def * 1.08)))
	assert_eq(int(b.resolver.technique_for(kame, "frapper_lance").puissance),
		roundi(before_power * 1.2))
	assert_almost_eq(kame.imprint_mastery("chance"), 0.1, 0.0001)
	var bonus := kame.damage_bonus(b.catalog)
	kame.mastery = {}
	assert_almost_eq(bonus - kame.damage_bonus(b.catalog), 0.1, 0.0001, "+10 % de dégâts au feu")


func test_view_rows_and_texts() -> void:
	var view := MasteryView.new()
	var party := _party()
	Mastery.shared().take(party, "kame", "lance_1", KAME_OPEN)
	var rows := view.rows(party, "kame", KAME_OPEN)
	assert_eq(rows.size(), 2)
	var states: Array = rows[0].crans.map(func(c: Dictionary) -> String: return c.etat)
	assert_eq(states, ["pris", "prochain", "verrouille", "verrouille", "verrouille"])
	assert_eq(view.closed_count("kame", KAME_OPEN), 3, "masse, feu, foudre")
	for cran: String in Mastery.shared().owner_of:
		assert_ne(view.describe(cran), "", "texte de " + cran)
	assert_eq(view.points_line(party, "kame"), "2 points libres")
	assert_string_contains(view.touch_message(party, "kame", "lance_2", KAME_OPEN, false),
		"Touchez encore")


func test_v6_to_v7_keeps_the_game() -> void:
	var payload := {"party": {"actifs": ["kame"], "membres": {"kame": {"xp": 520}}}, "place": "x"}
	var migrated := SaveMigrations.new().step(6, payload)
	assert_eq(migrated, payload)
	var state := GameState.from_dict(migrated)
	assert_eq(state.party.mastery("kame"), [] as Array[String], "aucun cran : les points attendent")
