extends GutTest
## Récolte, foyer, fabrication et forge (`core/craft/`), sans écran : les règles de
## `data/artisanat/artisanat.json` et ce qu'elles changent dans la partie.

const CATALOG := {
	"recettes": {
		"baume": {"donne": {"baume": 1}, "demande": {"herbes_altitude": 2}},
		"torche": {"donne": {"torche_resine": 1}, "demande": {"resine_pin": 2}},
	},
	"forge": {"bonus_par_rang": 0.1, "rangs": [
		{"cauris": 50, "demande": {"minerai_fer": 3}},
		{"cauris": 100, "demande": {"minerai_fer": 4}},
	]},
	"textes": {"pris": "+{n} {nom}", "moments": {"soir": "jusqu'au soir"}},
}


func _party(bag: Dictionary = {}, cauris: int = 0) -> PartyState:
	var p := PartyState.from_dict({"actifs": ["kame", "alma"], "membres": {}, "sac": bag,
		"cauris": cauris})
	return p


func _catalog() -> CraftCatalog:
	return CraftCatalog.from_data(CATALOG)


# --- Données ---------------------------------------------------------------------------------

func test_game_data_is_complete() -> void:
	var c := CraftCatalog.shared()
	assert_gt(c.recipes.size(), 0, "des recettes")
	assert_eq(c.max_rank(), PartyState.RANK_MAX, "cinq rangs de forge (dossier des systèmes)")
	for id: String in c.recipes:
		for item: String in (c.recipes[id].donne as Dictionary).keys() + (c.recipes[id].demande as Dictionary).keys():
			assert_true(BagModel.item(item).has("sorte"), "%s : %s est un objet du sac" % [id, item])
	for i in c.max_rank():
		for item: String in c.ranks[i].demande:
			assert_true(BagModel.item(item).has("sorte"), "rang %d : %s" % [i + 1, item])
		if i > 0:
			assert_gt(int(c.ranks[i].cauris), int(c.ranks[i - 1].cauris), "chaque rang coûte plus")


func test_power_grows_with_the_rank() -> void:
	var c := _catalog()
	assert_eq(c.power_mult(0), 1.0)
	assert_almost_eq(c.power_mult(2), 1.2, 0.0001)
	assert_almost_eq(c.power_mult(9), 1.2, 0.0001, "plafonné au dernier rang")


func test_texts_replace_their_values() -> void:
	assert_eq(_catalog().text("pris", {"n": 2, "nom": "Résine"}), "+2 Résine")
	assert_eq(_catalog().moment_text("soir"), "jusqu'au soir")


# --- Fabrication -----------------------------------------------------------------------------

func test_crafting_takes_the_inputs_and_gives_the_result() -> void:
	var p := _party({"herbes_altitude": 3})
	var crafting := Crafting.new(_catalog())
	assert_eq(crafting.reason(p, "baume"), "")
	assert_true(crafting.make(p, "baume"))
	assert_eq(p.count("baume"), 1)
	assert_eq(p.count("herbes_altitude"), 1)
	assert_eq(crafting.missing(p, "baume"), {"herbes_altitude": 1})
	assert_eq(crafting.reason(p, "baume"), "manque")
	assert_false(crafting.make(p, "baume"), "rien ne change faute d'herbes")
	assert_eq(p.count("baume"), 1)


func test_crafting_refuses_when_the_bag_is_full() -> void:
	var p := _party({"resine_pin": 2, "torche_resine": PartyState.bag_max()})
	var crafting := Crafting.new(_catalog())
	assert_eq(crafting.reason(p, "torche"), "sac_plein")
	assert_false(crafting.make(p, "torche"))
	assert_eq(p.count("resine_pin"), 2, "la résine n'est pas perdue")
	assert_eq(crafting.reason(p, "inconnue"), "inconnue")


# --- Forge -----------------------------------------------------------------------------------

func test_forge_spends_ore_and_cauris_and_raises_the_rank() -> void:
	var p := _party({"minerai_fer": 3}, 70)
	var forge := ForgeRules.new(_catalog())
	assert_eq(forge.reason(p, "kame", "lance", 1), "")
	assert_eq(forge.upgrade(p, "kame", "lance", 1), 1)
	assert_eq(forge.rank(p, "kame", "lance"), 1)
	assert_eq(p.count("minerai_fer"), 0)
	assert_eq(p.cauris, 20)
	assert_eq(forge.rank(p, "kame", "sabre"), 0, "chaque arme a son rang")


func test_forge_refusals_change_nothing() -> void:
	var forge := ForgeRules.new(_catalog())
	var poor := _party({"minerai_fer": 3}, 10)
	assert_eq(forge.reason(poor, "kame", "lance", 1), "cauris")
	assert_eq(forge.upgrade(poor, "kame", "lance", 1), 0)
	assert_eq(poor.count("minerai_fer"), 3)
	assert_eq(forge.reason(_party({}, 999), "kame", "lance", 1), "manque")
	assert_eq(forge.missing(_party({"minerai_fer": 1}), "kame", "lance"), {"minerai_fer": 2})
	assert_eq(forge.reason(_party({}, 999), "nalé", "lance", 1), "inconnu")
	var ranked := _party({"minerai_fer": 9}, 999)
	ranked.set_rank("kame", "lance", 1)
	assert_eq(forge.reason(ranked, "kame", "lance", 1), "forge", "la forge des Monts s'arrête au rang 1")
	assert_eq(forge.reason(ranked, "kame", "lance", 2), "")
	ranked.set_rank("kame", "lance", 2)
	assert_eq(forge.reason(ranked, "kame", "lance", 5), "fini", "au-delà du dernier rang")


func test_team_ranks_and_weapons_opened_by_the_story() -> void:
	var p := _party()
	p.set_rank("kame", "lance", 2)
	assert_eq(ForgeRules.team_ranks(p), {"kame": {"lance": 2}})
	var flags := {"prologue.fini": true, "deblocage.lance": true}
	var weapons := ForgeRules.weapons(p, flags)
	assert_has(weapons, {"membre": "kame", "arme": "lance"})
	assert_does_not_have(weapons, {"membre": "kame", "arme": "sabre"}, "le sabre attend Ramata")
	assert_has(weapons, {"membre": "alma", "arme": "baton"})


func test_party_ranks_survive_a_round_trip_and_bad_values() -> void:
	var p := _party()
	assert_true(p.set_rank("kame", "lance", 3))
	assert_false(p.set_rank("kame", "lance", 9), "au plus cinq")
	assert_false(p.set_rank("inconnu", "lance", 1))
	var back := PartyState.from_dict(p.to_dict())
	assert_eq(back.ranks("kame"), {"lance": 3})
	var raw := PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"rangs": {
		"lance": 8, "sabre": -1, "": 2, "masse": "x"}}}})
	assert_eq(raw.ranks("kame"), {"lance": PartyState.RANK_MAX})
	p.set_rank("kame", "lance", 0)
	assert_eq(p.ranks("kame"), {})


# --- Récolte et foyer ------------------------------------------------------------------------

func _state() -> GameState:
	var s := GameState.new()
	s.party = _party()
	return s


func test_points_are_read_from_the_place_data() -> void:
	var points := Harvest.points({"recolte": [
		{"id": "a", "objet": "resine_pin", "position": [1, 2]},
		{"id": "b", "objet": "herbes_altitude", "quantite": 2, "position": [0, 0]},
		{"id": "", "objet": "x", "position": [0, 0]},
		{"id": "c", "objet": "x", "position": [0]},
	]})
	assert_eq(points.size(), 2)
	assert_eq(points[0].quantite, 1)
	assert_eq(points[1].quantite, 2)


func test_a_point_is_taken_once_until_the_next_rest() -> void:
	var s := _state()
	s.party.set_member_value("kame", "pv", 10)
	var point := {"id": "a", "objet": "resine_pin", "quantite": 2, "position": [0, 0]}
	var result := Harvest.take(s, "foret", point)
	assert_true(result.ok)
	assert_eq(result.ajoute, 2)
	assert_eq(s.party.count("resine_pin"), 2)
	assert_false(Harvest.available(s, "foret", point))
	assert_false(Harvest.take(s, "foret", point).ok, "pas deux fois")
	assert_true(Harvest.available(s, "autre_lieu", point), "un point par lieu")
	Hearth.rest(s)
	assert_true(Harvest.available(s, "foret", point), "le repos au foyer la fait revenir")
	assert_null(s.party.member_value("kame", "pv"), "et soigne l'équipe")


func test_a_full_bag_leaves_the_point_in_place() -> void:
	var s := _state()
	s.party.add_item("resine_pin", PartyState.bag_max())
	var point := {"id": "a", "objet": "resine_pin", "quantite": 1, "position": [0, 0]}
	assert_false(Harvest.take(s, "foret", point).ok)
	assert_true(Harvest.available(s, "foret", point))


func test_a_point_can_wait_for_the_story() -> void:
	var s := _state()
	var point := {"id": "a", "objet": "minerai_fer", "si": "ch2.forge", "position": [0, 0]}
	assert_false(Harvest.available(s, "forge", point))
	s.flags["ch2.forge"] = true
	assert_true(Harvest.available(s, "forge", point))


func test_waiting_passes_to_the_next_moment() -> void:
	var s := _state()
	assert_eq(Hearth.wait(s, "soir"), "nuit")
	assert_eq(s.moment, "nuit")
	assert_eq(Hearth.wait(s, "nuit"), "matin", "la nuit revient au matin")
	assert_eq(Hearth.wait(s, ""), "", "sans climat, rien à attendre")
	assert_eq(s.moment, "matin")


func test_harvest_survives_a_save_round_trip() -> void:
	var s := _state()
	s.harvested = {"foret": ["a", "b"]}
	var back := GameState.from_dict(s.to_dict())
	assert_eq(back.harvested, {"foret": ["a", "b"] as Array[String]})
	var bad := GameState.from_dict({"recolte": {"x": "a", "": ["b"], "y": [1, "c", "c"]}})
	assert_eq(bad.harvested, {"y": ["c"] as Array[String]})


## Bug du 10 décembre : la fiche d'une matière disait « S'utilise en combat. ».
func test_materials_are_not_combat_items() -> void:
	assert_false(BagModel.combat_only("herbes_altitude"))
	assert_eq(BagModel.effect_text("resine_pin"), BagModel.text("effet_materiau"))
	assert_true(BagModel.combat_only("torche_resine"))
	assert_string_contains(BagModel.effect_text("torche_resine"), "Torche lancée")
	assert_false(BagModel.combat_only("baume"))
