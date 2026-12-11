extends GutTest
## Le bestiaire du chapitre 10 (dossier 10, section 6) : chaque rencontre ch10_* nomme des
## combattants connus, monte du niveau 29 au niveau 35 (Sika finit au 38) ; le Piqué du Grand
## Aigle et le Lien vital restent fermés avant la Pierre du serment (étape 6), la Foudre tout le
## chapitre ; la Nuit glacée tient les combats de nuit en plein air (bergeries, veuves) ; le Grand
## Aigle éprouve sans tomber ; les collecteurs se rendent ; Tamo est un protecteur au bâton ferré.

const ORDER: Array[String] = ["beliers", "aigles_sentier", "bergeries_1", "bergeries_2",
	"falaises", "grand_lycaon", "collecteurs", "frere_tamo", "aigle_epreuve", "cretes_1",
	"cretes_2", "fort_cour", "falaise_1", "falaise_2", "ngambi", "veuves_1", "veuves_2",
	"feux_eteints", "chant_pierre"]
const BEFORE_STONE: Array[String] = ["beliers", "aigles_sentier", "bergeries_1", "bergeries_2",
	"falaises", "grand_lycaon", "collecteurs", "aigle_epreuve"]
const NIGHT: Array[String] = ["bergeries_1", "bergeries_2", "veuves_1", "veuves_2"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func test_every_encounter_exists_and_names_known_fighters() -> void:
	for id in ORDER:
		var e: Dictionary = encounters.get("ch10_" + id, {})
		assert_false(e.is_empty(), id)
		assert_true(bool(e.get("histoire", false)), id)
		for foe: Dictionary in e.get("ennemis", []):
			assert_true(fighters.has(foe.id), "%s : %s" % [id, foe.id])
			var f: Dictionary = fighters.get(foe.id, {})
			for t in [f.get("frapper", "")] + f.get("techniques", []):
				assert_true(techniques.has(t), "%s : technique %s" % [foe.id, t])
		for ally: Dictionary in e.get("equipe", []):
			assert_true(fighters.has(ally.id), "%s : %s" % [id, ally.id])


func test_levels_climb_from_twenty_nine_to_thirty_five() -> void:
	for id in ORDER:
		assert_between(int(encounters["ch10_" + id].niveau_equipe), 29, 35, id)
	assert_eq(int(encounters.ch10_beliers.niveau_equipe), 29)
	assert_eq(int(encounters.ch10_ngambi.niveau_equipe), 35)
	var progression := DataFile.load_dict("res://data/progression/progression.json")
	assert_eq(int(progression.niveaux_vises.get("10", 0)), 38)


func test_eagle_and_vital_link_stay_closed_until_the_stone() -> void:
	assert_has(fighters.sika.techniques, "pique_aigle")
	assert_has(fighters.sika.techniques, "lien_vital")
	var unlocks := DataFile.load_dict("res://data/recit/deblocages.json")
	for key in ["technique.pique_aigle", "technique.lien_vital"]:
		assert_true(unlocks.systemes.has(key), key)
	for id in ORDER:
		var locks: Array = encounters["ch10_" + id].get("verrous", [])
		if id == "frere_tamo":
			continue
		assert_eq(locks.has("technique.pique_aigle"), id in BEFORE_STONE, id)
		assert_eq(locks.has("technique.lien_vital"), id in BEFORE_STONE, id)
		assert_has(locks, "voie.foudre", "%s : la Foudre est gardée pour le chapitre 11" % id)


func test_freezing_night_holds_the_night_fights() -> void:
	for id in ORDER:
		var terrain := String(encounters["ch10_" + id].get("terrain", ""))
		assert_eq(terrain, "nuit_glacee" if id in NIGHT else "", id)


func test_the_great_eagle_tests_without_falling() -> void:
	var e: Dictionary = encounters.ch10_aigle_epreuve
	assert_eq(int(e.get("tenir", 0)), 8)
	var eagle: Dictionary = fighters[e.ennemis[0].id]
	assert_true(bool(eagle.get("inabattable", false)))
	assert_eq(int(eagle.xp), 0)


func test_collectors_surrender_and_tamo_duels_his_brother() -> void:
	assert_eq(float(fighters.collecteur_clan.get("reddition", 0.0)), 0.25)
	var duel: Dictionary = encounters.ch10_frere_tamo
	assert_eq(duel.equipe.size(), 1)
	assert_eq(String(duel.equipe[0].id), "tamo")
	assert_gt(float(fighters.frere_tamo.get("reddition", 0.0)), 0.0, "le frère cède, il ne meurt pas")


func test_bosses_are_chiefs() -> void:
	for id in ["grand_lycaon", "ngambi"]:
		assert_false(bool(fighters[id].ordinaire), id)
	assert_eq(String(encounters.ch10_ngambi.ennemis[0].id), "ngambi")
	assert_eq(String(encounters.ch10_grand_lycaon.ennemis[0].id), "grand_lycaon")


func test_tamo_protects_with_his_iron_staff() -> void:
	var tamo: Dictionary = fighters.tamo
	assert_eq(tamo.armes, ["baton_ferre"])
	assert_true(techniques.has("frapper_baton_ferre"))
	var fire: Dictionary = techniques[tamo.techniques[0]]
	assert_eq(String(fire.nom), "Feu de berger")
	assert_gt(int(fire.get("bouclier", 0)), 0)
	var labels := DataFile.load_dict("res://data/ui/equipe.json")
	assert_true(labels.armes.has("baton_ferre"), "le bâton ferré a un nom à l'écran")
