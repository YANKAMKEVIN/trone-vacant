extends GutTest
## Le bestiaire du chapitre 6 (dossier 06, section 6) : chaque rencontre ch6_* nomme des
## combattants connus, monte du niveau 12 au niveau 21, garde le Voile fermé avant son fragment
## (étape 5) et l'Appel avant l'épreuve du Héron (étape 6) ; Coumba est une briseuse à la perche.

const ORDER: Array[String] = ["anguilles_1", "anguilles_2", "sanglier", "terrasse_1", "terrasse_2",
	"coumba", "ilot_archers", "puits_anguilles", "silure", "heron", "camp_torches", "camp_palissade",
	"enclos", "palier_1", "palier_2", "palier_3", "owona_brume", "owona_jour"]
const BEFORE_VEIL: Array[String] = ["anguilles_1", "anguilles_2", "sanglier", "terrasse_1",
	"terrasse_2", "coumba"]
const BEFORE_CALL: Array[String] = ["ilot_archers", "puits_anguilles", "silure", "heron"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func test_every_encounter_exists_and_names_known_fighters() -> void:
	for id in ORDER:
		var e: Dictionary = encounters.get("ch6_" + id, {})
		assert_false(e.is_empty(), id)
		for foe: Dictionary in e.get("ennemis", []):
			assert_true(fighters.has(foe.id), "%s : %s" % [id, foe.id])
		for ally: Dictionary in e.get("equipe", []):
			assert_true(fighters.has(ally.id), "%s : %s" % [id, ally.id])


func test_levels_climb_from_twelve_to_twenty_one() -> void:
	var last := 0
	for id in ORDER:
		var level := int(encounters["ch6_" + id].niveau_equipe)
		assert_true(level >= last, "%s : niveau %d après %d" % [id, level, last])
		last = level
	assert_eq(int(encounters.ch6_anguilles_1.niveau_equipe), 12)
	assert_eq(int(encounters.ch6_owona_brume.niveau_equipe), 21)
	var progression := DataFile.load_dict("res://data/progression/progression.json")
	assert_eq(int(progression.niveaux_vises.get("6", 0)), 21)


func test_veil_and_call_stay_closed_until_their_step() -> void:
	for id in ORDER:
		var locks: Array = encounters["ch6_" + id].verrous
		assert_eq(locks.has("voie.voile"), id in BEFORE_VEIL, "%s : Voile" % id)
		assert_eq(locks.has("voie.appel"), id in BEFORE_VEIL or id in BEFORE_CALL, "%s : Appel" % id)
		assert_true(locks.has("voie.lien") and locks.has("voie.foudre"), "%s : Lien et Foudre fermés" % id)


func test_coumba_joins_at_the_rice_terraces() -> void:
	for id in ORDER:
		var team := []
		for ally: Dictionary in encounters["ch6_" + id].equipe:
			team.append(ally.id)
		assert_eq(team.has("coumba"), ORDER.find(id) >= ORDER.find("coumba"), id)


func test_coumba_breaks_with_her_pole() -> void:
	var coumba: Dictionary = fighters.coumba
	assert_eq(coumba.armes, ["perche"])
	assert_true(techniques.frapper_perche.get("portee", false), "la perche atteint le second rang")
	var remous: Dictionary = techniques[coumba.techniques[0]]
	assert_eq(String(remous.cible), "ennemis")
	assert_eq(String(remous.effets[0].id), "ralenti")
	assert_gt(float(remous.get("recul", 0.0)), 0.0)


func test_owona_fights_in_mist_or_in_sun() -> void:
	assert_eq(String(encounters.ch6_owona_brume.ennemis[0].id), "owona_brume")
	assert_eq(String(encounters.ch6_owona_jour.ennemis[0].id), "owona_lacs")
	assert_gt(int(fighters.owona_brume.get("disparait_tous", 0)), 1, "dans la brume, Owona disparaît")
	assert_true(bool(encounters.ch6_owona_jour.get("eau", false)), "au soleil, on se bat au bord de l'eau")
	for id in ["owona_lacs", "owona_brume"]:
		assert_eq(int(fighters[id].niveau), 21)
		assert_false(bool(fighters[id].ordinaire), "Owona est un chef")
		assert_has(fighters[id].techniques, "crochet_du_traqueur")
