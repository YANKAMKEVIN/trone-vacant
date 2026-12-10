extends GutTest
## Progression (dossier des systèmes v0) : courbe d'expérience, rattrapage, maîtrise, croissance
## des caractéristiques, expérience de combat, et le chapitre 1 qui mène de 3 à 7.

const STORY_CH1: Array[String] = ["ch1_poteau", "ch1_tidiane_2", "ch1_eclaireurs_1",
	"ch1_eclaireurs_2", "ch1_eclaireurs_3", "ch1_loups", "ch1_leopard"]


func _rules() -> Progression:
	return Progression.from_dict({"niveau_max": 10, "courbe": {"a": 10, "b": 2.0},
		"niveaux_vises": {"0": 3, "1": 5}, "rattrapage": 2.0, "maitrise_tous": 2})


func test_curve_and_levels_round_trip() -> void:
	var p := _rules()
	assert_eq(p.xp_for(1), 0)
	assert_eq(p.xp_for(3), 40)
	for level in range(1, 11):
		assert_eq(p.level_of(p.xp_for(level)), level, "niveau %d" % level)
		if level > 1:
			assert_eq(p.level_of(p.xp_for(level) - 1), level - 1)
	assert_eq(p.level_of(999999), 10, "plafonné au niveau max")
	assert_almost_eq(p.progress(p.xp_for(3) + 25), 0.5, 0.001)


func test_catch_up_doubles_below_the_chapter_target() -> void:
	var p := _rules()
	assert_eq(p.target(0), 3)
	assert_eq(p.target(1), 5)
	assert_eq(p.target(7), 5, "au-delà : le dernier niveau visé connu")
	assert_eq(p.gain(p.xp_for(2), 10, 1), 20, "sous le niveau visé : double")
	assert_eq(p.gain(p.xp_for(5), 10, 1), 10, "au niveau visé : simple")
	assert_eq(p.gain(p.xp_for(10) - 3, 10, 1), 3, "jamais au-delà du niveau max")
	assert_eq(p.gain(0, -5, 1), 0)


func test_one_mastery_point_every_two_levels() -> void:
	var p := _rules()
	assert_eq(p.mastery_points(1), 0)
	assert_eq(p.mastery_points(2), 1)
	assert_eq(p.mastery_points(7), 3)


func test_stats_grow_with_the_level() -> void:
	var profile := {"niveau": 3, "stats": {"pv": 100, "force": 10}, "croissance": {"pv": 10, "force": 1.5}}
	assert_eq(Combatant.grown_stats(profile, 3), {"pv": 100, "force": 10})
	assert_eq(Combatant.grown_stats(profile, 5), {"pv": 120, "force": 13})
	assert_eq(Combatant.grown_stats(profile, 1), {"pv": 80, "force": 7}, "en dessous aussi")
	var c := Combatant.from_profile("x", profile, Combatant.ALLY, 0, 5)
	assert_eq(c.level, 5)
	assert_eq(c.max_hp, 120)
	assert_eq(Combatant.from_profile("x", profile, Combatant.ALLY, 0).level, 3)


func test_the_whole_party_gains_the_same_experience() -> void:
	var party := PartyState.from_dict({"actifs": ["kame"], "reserve": ["alma"]})
	var progress := PartyProgress.new()
	var start := progress.xp(party, "kame")
	assert_eq(start, Progression.shared().xp_for(3), "sans expérience : le niveau du profil")
	var lines := progress.award(party, 200, 1)
	assert_eq(lines.size(), 2, "la réserve aussi")
	for line in lines:
		assert_eq(line.gain, 400, "rattrapage au chapitre 1 (niveau 3 < 7)")
	assert_eq(progress.level(party, "kame"), 5)
	assert_eq(progress.level(party, "alma"), 5)
	assert_eq(lines[0].avant, 3)
	assert_eq(lines[0].apres, 5)
	assert_eq(lines[0].stats.get("force"), 6, "Kamé : +3 de Force par niveau")


func test_experience_survives_a_save() -> void:
	var party := PartyState.defaults()
	PartyProgress.new().award(party, 100, 1)
	var copy := PartyState.from_dict(JSON.parse_string(JSON.stringify(party.to_dict())))
	assert_eq(PartyProgress.new().xp(copy, "kame"), PartyProgress.new().xp(party, "kame"))
	var bad := PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"xp": "beaucoup"}}})
	assert_eq(PartyProgress.new().level(bad, "kame"), 3, "valeur fausse : le niveau du profil")


func test_battle_gives_experience_only_on_victory_and_uses_levels() -> void:
	var catalog := BattleCatalog.shared()
	var battle := Battle.create(catalog, "ch1_eclaireurs_1", 1, "normal", {}, {"kame": 6})
	assert_eq(battle.find("kame").level, 6)
	assert_eq(battle.find("kame").max_hp, TeamModel.max_pv("kame",
		PartyState.from_dict({"actifs": ["kame"], "membres": {"kame": {"xp": Progression.shared().xp_for(6)}}})))
	assert_eq(battle.experience(), 0, "pas encore gagné")
	battle.outcome = "victoire"
	assert_eq(battle.experience(), 50, "deux éclaireurs à 25")
	battle.outcome = "defaite"
	assert_eq(battle.results().experience, 0)
	var sim := Battle.create(catalog, "ch1_leopard", 1)
	assert_eq(sim.find("kame").level, 6, "simulation : niveau_equipe de la rencontre")


## Le chapitre 1 joué dans l'ordre (premier duel perdu) mène Kamé du niveau 3 au niveau visé 7,
## et chaque combat se joue au niveau prévu par sa rencontre (niveau_equipe).
func test_chapter_one_leads_from_three_to_seven() -> void:
	var catalog := BattleCatalog.shared()
	var party := PartyState.defaults()
	var progress := PartyProgress.new()
	for id in STORY_CH1:
		var data: Dictionary = catalog.encounters[id]
		assert_eq(progress.level(party, "kame"), int(data.get("niveau_equipe", 0)), id)
		var battle := Battle.create(catalog, id, 1)
		battle.outcome = "victoire"
		progress.award(party, battle.experience(), 1)
	assert_eq(progress.level(party, "kame"), Progression.shared().target(1))
	assert_eq(Progression.shared().target(1), 7)
