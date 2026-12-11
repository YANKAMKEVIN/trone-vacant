extends GutTest
## Le bestiaire du chapitre 11 (dossier 11, sections 3 et 9) : chaque rencontre ch11_* nomme des
## combattants connus, du niveau 38 au niveau 41 (les jumeaux finissent au 42) ; personne ne
## gagne le combat des jumeaux (deux moitiés imperdables, chacune finie quand l'autre tombe à
## genoux) ; Kouassi, blessé, se retire au lieu de tomber ; le premier combat côte à côte met
## Kamé et Sika dans la même équipe, et la Lance d'orage les compte tous les deux.

const ORDER: Array[String] = ["eclaireurs_est", "chacals_est", "eclaireurs_ouest", "chacals_ouest",
	"jumeaux_kame", "jumeaux_sika", "kouassi"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func _team(id: String) -> Array:
	var team := []
	for ally: Dictionary in encounters["ch11_" + id].equipe:
		team.append(ally.id)
	return team


func test_every_encounter_exists_and_names_known_fighters() -> void:
	for id in ORDER:
		var e: Dictionary = encounters.get("ch11_" + id, {})
		assert_false(e.is_empty(), id)
		assert_true(bool(e.get("histoire", false)), id)
		for foe: Dictionary in e.get("ennemis", []):
			assert_true(fighters.has(foe.id), "%s : %s" % [id, foe.id])
			var f: Dictionary = fighters.get(foe.id, {})
			for t in [f.get("frapper", "")] + f.get("techniques", []):
				assert_true(techniques.has(t), "%s : technique %s" % [foe.id, t])
		for ally in _team(id):
			assert_true(fighters.has(ally), "%s : %s" % [id, ally])


func test_levels_climb_from_thirty_eight_to_forty_one() -> void:
	for id in ORDER:
		assert_between(int(encounters["ch11_" + id].niveau_equipe), 38, 41, id)
	assert_eq(int(encounters.ch11_kouassi.niveau_equipe), 41)


func test_each_bank_fights_with_its_own_hero() -> void:
	for id in ["eclaireurs_est", "chacals_est", "jumeaux_kame"]:
		assert_eq(_team(id)[0], "kame", id)
		assert_false("sika" in _team(id), id)
	for id in ["eclaireurs_ouest", "chacals_ouest", "jumeaux_sika"]:
		assert_eq(_team(id)[0], "sika", id)
		assert_false("kame" in _team(id), id)


func test_nobody_wins_the_twins_fight() -> void:
	for pair in [["jumeaux_kame", "sika_adverse"], ["jumeaux_sika", "kame_adverse"]]:
		var e: Dictionary = encounters["ch11_" + pair[0]]
		assert_true(bool(e.get("imperdable", false)), "%s : jamais de défaite" % pair[0])
		assert_true(bool(e.ennemis[0].get("inabattable", false)), pair[1])
		var moment: Dictionary = e.script[0]
		assert_eq(String(moment.a_terre), pair[1])
		assert_eq(String(moment.fin), "victoire")
	assert_eq(String(fighters.sika_adverse.figure), "alma", "Kamé voit sa sœur sans la reconnaître")
	assert_eq(String(fighters.kame_adverse.figure), "kame")
	for id in ["sika_adverse", "kame_adverse"]:
		assert_false(String(fighters[id].nom) in ["Sika", "Alma", "Kamé"], "personne ne sait encore qui il combat")


func test_kouassi_withdraws_wounded() -> void:
	var e: Dictionary = encounters.ch11_kouassi
	assert_eq(String(e.ennemis[0].id), "kouassi")
	assert_true(bool(e.ennemis[0].get("inabattable", false)), "Kouassi ne meurt pas au gué")
	assert_eq(String(e.script[0].a_terre), "kouassi")
	assert_eq(String(e.script[0].fin), "victoire")
	assert_false(bool(fighters.kouassi.ordinaire), "Kouassi est un chef")


func test_first_fight_side_by_side_can_use_the_storm_lance() -> void:
	var team := _team("kouassi")
	assert_eq(team.slice(0, 2), ["kame", "sika"])
	var lance: Dictionary = techniques.lance_d_orage
	assert_eq(String(lance.categorie), "liee")
	assert_has(lance.participants, "kame")
	assert_has(lance.participants, "sika")
	assert_has(fighters.sika.techniques, "foudre", "la voie Foudre de Sika (ouverte au gué)")
