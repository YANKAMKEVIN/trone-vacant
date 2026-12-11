extends GutTest
## Le bestiaire du chapitre 9 (dossier 09, section 6) : chaque rencontre ch9_* nomme des
## combattants connus, monte du niveau 25 au niveau 33 (Kamé finit au 34) ; l'Eau reste fermée
## avant le gué des Hippopotames (étape 6) ; la crue tient le bord de l'eau, pas la salle du péage
## ni l'embuscade (combat imperdable) ; Modou ne peut pas tomber à l'embuscade ; Ekwalla est un
## protecteur à la pagaie ferrée.

const ORDER: Array[String] = ["crocos_berge", "moustiques", "mangrove_1", "mangrove_2", "racines",
	"iles_berge", "grand_crocodile", "hippos", "gue_epreuve", "akwa", "sel_ndjock", "silure",
	"embuscade", "vannes_1", "vannes_2", "vannes", "ponton_1", "ponton_2", "cour_yao",
	"salle_gardes", "modou_tour", "modou_salle"]
const BEFORE_WATER: Array[String] = ["crocos_berge", "moustiques", "mangrove_1", "mangrove_2",
	"racines", "iles_berge", "grand_crocodile", "hippos", "gue_epreuve"]
## Sans état de climat : les salines (rive sèche), la cour et la salle (péage, voie du rachat),
## et l'embuscade (règle de la référence climat : pas d'état dans un combat imperdable).
const DRY: Array[String] = ["crocos_berge", "moustiques", "sel_ndjock", "embuscade", "cour_yao",
	"salle_gardes", "modou_salle"]

var fighters: Dictionary
var encounters: Dictionary
var techniques: Dictionary


func before_all() -> void:
	fighters = DataFile.load_dict("res://data/battle/combattants.json")
	encounters = DataFile.load_dict("res://data/battle/rencontres.json")
	techniques = DataFile.load_dict("res://data/battle/techniques.json")


func test_every_encounter_exists_and_names_known_fighters() -> void:
	for id in ORDER:
		var e: Dictionary = encounters.get("ch9_" + id, {})
		assert_false(e.is_empty(), id)
		assert_true(bool(e.get("histoire", false)), id)
		for foe: Dictionary in e.get("ennemis", []):
			assert_true(fighters.has(foe.id), "%s : %s" % [id, foe.id])
			var f: Dictionary = fighters.get(foe.id, {})
			for t in [f.get("frapper", "")] + f.get("techniques", []):
				assert_true(techniques.has(t), "%s : technique %s" % [foe.id, t])
		for ally: Dictionary in e.get("equipe", []):
			assert_true(fighters.has(ally.id), "%s : %s" % [id, ally.id])


func test_levels_climb_from_twenty_five_to_thirty_three() -> void:
	for id in ORDER:
		var level := int(encounters["ch9_" + id].niveau_equipe)
		assert_between(level, 25, 33, id)
	assert_eq(int(encounters.ch9_crocos_berge.niveau_equipe), 25)
	assert_eq(int(encounters.ch9_modou_tour.niveau_equipe), 33)
	var progression := DataFile.load_dict("res://data/progression/progression.json")
	assert_eq(int(progression.niveaux_vises.get("9", 0)), 34)


func test_water_stays_closed_until_the_ford() -> void:
	assert_has(fighters.kame.impregnations, "eau")
	for id in ORDER:
		var locks: Array = encounters["ch9_" + id].get("verrous", [])
		assert_eq(locks.has("impregnation.eau"), id in BEFORE_WATER, id)
		for ally: Dictionary in encounters["ch9_" + id].equipe:
			if ally.id == "kame" and id in BEFORE_WATER:
				assert_ne(String(ally.get("impregnation", "")), "eau", id)


func test_the_flood_holds_the_water_edge() -> void:
	for id in ORDER:
		var terrain := String(encounters["ch9_" + id].get("terrain", ""))
		assert_eq(terrain, "" if id in DRY else "crue", id)


func test_modou_cannot_fall_at_the_ambush() -> void:
	var e: Dictionary = encounters.ch9_embuscade
	assert_true(bool(e.get("imperdable", false)), "jamais de défaite à l'embuscade")
	assert_eq(String(e.ennemis[0].id), "modou_embuscade")
	assert_true(bool(fighters.modou_embuscade.get("inabattable", false)))
	assert_eq(int(fighters.modou_embuscade.xp), 0)
	var team := []
	for ally: Dictionary in e.equipe:
		team.append(ally.id)
	assert_has(team, "pa_eboa", "Pa Eboa est à l'embuscade")
	for id in ["ch9_modou_tour", "ch9_modou_salle"]:
		assert_eq(String(encounters[id].ennemis[0].id), "modou")
	assert_false(bool(fighters.modou.ordinaire), "Modou est un chef")


func test_ekwalla_protects_with_his_paddle() -> void:
	var ekwalla: Dictionary = fighters.ekwalla
	assert_eq(ekwalla.armes, ["pagaie"])
	assert_true(techniques.has("frapper_pagaie"))
	var remous: Dictionary = techniques[ekwalla.techniques[0]]
	assert_eq(String(remous.nom), "Remous")
	assert_eq(String(remous.cible), "allies")
	assert_has(remous.get("retire", []), "ralenti")
	assert_gt(int(remous.get("bouclier", 0)), 0)
	var labels := DataFile.load_dict("res://data/ui/equipe.json")
	assert_true(labels.armes.has("pagaie"), "la pagaie a un nom à l'écran")
